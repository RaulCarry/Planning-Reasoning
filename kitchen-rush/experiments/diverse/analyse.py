#!/usr/bin/env python3
"""Summarise diverse-planning runs: plan counts, costs and how different the plans are.

Usage: analyse.py LOGDIR > table.md
Stability similarity (deck 20): sim(p, q) = |A(p) & A(q)| / |A(p) | A(q)|, with A(p) the SET of
actions in plan p. Diversity of a set of plans = 1 - average pairwise similarity.
"""
import itertools, json, sys
from pathlib import Path

ORDER = ["fi-topk", "kstar-topk", "symk-topk", "symk-topq", "kstar-utopq", "fi-diverse"]


def stability(p, q):
    a, b = set(p), set(q)
    return len(a & b) / len(a | b) if a | b else 1.0


def assignment(plan):
    """Which chef cooks each dish (the one doing start-cooking) -- a readable 'kind' of plan."""
    out = {}
    for act in plan:
        w = act.split()
        if w[0] == "start-cooking":
            out[w[2]] = w[1]
    return ", ".join(f"{d}:{c}" for d, c in sorted(out.items()))


def status(log):
    """Why a run stopped without plans (Fast Downward exit codes 22 = memory, 23 = time)."""
    if "exit code: 22" in log or "Memory limit has been reached" in log:
        return "memory"
    if "exit code: 23" in log or "Time limit has been reached" in log:
        return "timeout"
    return "no plan"


def main():
    d = Path(sys.argv[1])
    rows = []
    problems = sorted({f.stem.split("_")[0] for f in d.glob("*.json")})
    for prob, conf in itertools.product(problems, ORDER):
        f = d / f"{prob}_{conf}.json"
        if not f.exists():  # killed by the outer `timeout` before it could write anything
            rows.append([prob, conf, "no (timeout, killed at 360 s)"] + ["-"] * 6 + [">= 300"])
            continue
        r = json.loads(f.read_text())
        plans = [p["actions"] for p in r["plans"]]
        costs = [p["cost"] for p in r["plans"]]
        n = r["reported_plan_count"] if r["config"] == "symk-topq" else len(plans)
        if plans and len(plans) > 1:
            sims = [stability(a, b) for a, b in itertools.combinations(plans, 2)]
            avg, mn = sum(sims) / len(sims), min(sims)
            uniq_sets = len({frozenset(p) for p in plans})
            kinds = len({assignment(p) for p in plans})
        else:
            avg = mn = uniq_sets = kinds = None
        fmt = lambda x: "-" if x is None else (f"{x:.2f}" if isinstance(x, float) else str(x))
        log = (d / f"{f.stem}.log").read_text() if (d / f"{f.stem}.log").exists() else ""
        solved = "yes" if n else f"no ({status(log)})"
        rows.append([r["problem"], r["config"], solved, fmt(n),
                     f"{min(costs)}-{max(costs)}" if costs and n else "-", fmt(uniq_sets), fmt(kinds),
                     fmt(avg), fmt(mn), f"{r['wall_time_s']:.1f}"])
    head = ["Problem", "Config", "Solved", "Plans", "Costs", "Distinct action sets",
            "Chef-dish assignments", "Avg stability sim.", "Min stability sim.", "Wall time (s)"]
    print("| " + " | ".join(head) + " |")
    print("|" + "---|" * len(head))
    for row in rows:
        print("| " + " | ".join(row) + " |")


if __name__ == "__main__":
    main()
