#!/usr/bin/env python3
"""Run one diverse-planning configuration on one Kitchen Rush problem.

Usage: run_diverse.py CONFIG PROBLEM OUTDIR [TIMEOUT_S]
Needs (pip): forbiditerative kstar-planner up-symk
Writes OUTDIR/<problem>_<config>.json (plans + metadata) and .log (planner output).
"""
import json, re, subprocess, sys, tempfile, time
from pathlib import Path

import forbiditerative.planners as fi
import kstar_planner.planners as ks
import importlib.util

CONFIGS = {
    # top-k: the k cheapest plans (k = 10)
    "fi-topk":      "ForbidIterative top-k, k=10",
    "kstar-topk":   "K* top-k, k=10, blind heuristic",
    "symk-topk":    "SymK top-k, k=10 (bidirectional symbolic search)",
    # top-quality: all plans with cost <= q * optimal
    "symk-topq":    "SymK top-quality, q=1.0 (count all optimal loopless plans)",
    "kstar-utopq":  "K* unordered top-quality, q=1.0 (optimal plans up to reordering)",
    # diverse: k plans that differ from each other (satisficing)
    "fi-diverse":   "ForbidIterative diverse (agl), k=5",
}
K = 10
# locate the SymK build shipped with up-symk without importing unified-planning
SYMK_FD = Path(importlib.util.find_spec("up_symk").submodule_search_locations[0]) / "symk" / "fast-downward.py"


def run_symk(domain, problem, search, timeout):
    with tempfile.TemporaryDirectory() as tmp:
        t = time.time()
        out = subprocess.run([sys.executable, str(SYMK_FD), "--search-time-limit", f"{timeout}s",
                              "--plan-file", "plan", str(domain), str(problem), "--search", search],
                             cwd=tmp, capture_output=True, text=True)
        elapsed = time.time() - t
        plans = []
        files = sorted(Path(tmp).glob("plan*"), key=lambda f: int(f.suffix[1:]) if f.suffix[1:].isdigit() else 0)
        for f in files:
            acts = [l.strip()[1:-1] for l in f.read_text().splitlines() if l.startswith("(")]
            m = re.search(r"cost = (\d+)", f.read_text())
            plans.append({"cost": int(m.group(1)) if m else len(acts), "actions": acts})
        return {"planner_output": out.stdout, "planner_error": out.stderr, "plans": plans,
                "elapsed": elapsed, "returncode": out.returncode}


def main():
    config, problem, outdir = sys.argv[1], Path(sys.argv[2]), Path(sys.argv[3])
    timeout = int(sys.argv[4]) if len(sys.argv) > 4 else 300
    domain = problem.parent / "domain.pddl"
    t = time.time()
    if config == "fi-topk":
        r = fi.plan_topk(domain, problem, K, timeout=timeout, suppress_planner_output=False)
    elif config == "kstar-topk":
        r = ks.plan_topk(domain, problem, K, timeout=timeout, search_heuristic="blind()")
    elif config == "kstar-utopq":
        r = ks.plan_unordered_topq(domain, problem, 1.0, timeout=timeout, search_heuristic="blind()")
    elif config == "fi-diverse":
        r = fi.plan_diverse_agl(domain, problem, 5, timeout=timeout, suppress_planner_output=False)
    elif config == "symk-topk":
        r = run_symk(domain, problem, f"symk_bd(simple=true,plan_selection=top_k(num_plans={K}))", timeout)
    elif config == "symk-topq":
        r = run_symk(domain, problem,
                     "symq_bd(simple=true,plan_selection=top_k(num_plans=infinity,write_plans=false),quality=1.0)", timeout)
    else:
        sys.exit(f"unknown config {config}; choose from {list(CONFIGS)}")
    elapsed = time.time() - t
    log = r.get("planner_output", "") + "\n--- stderr ---\n" + r.get("planner_error", "")
    n_found = None
    m = re.findall(r"Number of plans: (\d+)", log) or re.findall(r"\[(\d+)/\d+ plans\]", log)
    if m:
        n_found = int(m[-1])
    stem = f"{problem.stem}_{config}"
    (outdir / f"{stem}.log").write_text(log)
    (outdir / f"{stem}.json").write_text(json.dumps({
        "problem": problem.stem, "config": config, "description": CONFIGS[config],
        "time_limit_s": timeout, "wall_time_s": round(elapsed, 2),
        "reported_plan_count": n_found, "plans": r.get("plans", [])}, indent=1))


if __name__ == "__main__":
    main()
