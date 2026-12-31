#!/usr/bin/env python3
"""Referee for "beat the planner": walk through a plan and stop at the first illegal step.

usage: python3 check_plan.py [-v] p01 answer.txt [answer.txt ...]
       -v prints every step until the first mistake

An answer may be pasted as the LLM gave it: only the (action ...) parts are read.
Checks: action and object names, number and type of arguments, preconditions, goal.
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]          # the kitchen-rush folder
BEST = {"p01": 21, "p02": 33, "p03": 47,            # proven by A* (results.md)
        "p04": 96}                                  # best found so far, not proven (results_diverse.md)

# what a precondition means when it does NOT hold
WHY = {
    "chef-at": "{0} is not at {1}",
    "connected": "you cannot walk straight from {0} to {1}",
    "prep-station": "{0} is not a prep station",
    "sink": "{0} is not a sink",
    "pass": "{0} is not the pass",
    "hands-free": "{0}'s hands are full",
    "carrying": "{0} is not carrying {1}",
    "carrying-plate": "{0} is not carrying {1}",
    "ingredients-at": "the ingredients of {0} are not at {1}",
    "needs-prep": "{0} does not need prep",
    "prepped": "{0} is not prepped",
    "on-burner": "{0} is not on {1}",
    "on-plate": "{0} is not on {1}",
    "burner-at": "{0} is not at {1}",
    "burner-free": "{0} is taken",
    "plate-at": "{0} is not at {1}",
    "clean": "{0} is not clean",
    "dirty": "{0} is not dirty",
}


def parse(path):
    """Read a PDDL file into nested lists."""
    stack = [[]]
    for tok in re.findall(r"[()]|[^\s()]+", re.sub(r";.*", "", path.read_text().lower())):
        if tok == "(":
            stack.append([])
        elif tok == ")":
            done = stack.pop()
            stack[-1].append(done)
        else:
            stack[-1].append(tok)
    return stack[0][0]


def conj(f):
    return f[1:] if f[0] == "and" else [f]


def typed(items):
    """[a b - t c - u] -> [(a, t), (b, t), (c, u)]"""
    out, names, it = [], [], iter(items)
    for x in it:
        if x == "-":
            kind = next(it)
            out += [(n, kind) for n in names]
            names = []
        else:
            names.append(x)
    return out


def read_plan(text):
    """The (action ...) parts of an answer, without comments."""
    text = re.sub(r";.*", "", text.lower())
    return [m.split() for m in re.findall(r"\(([^()]+)\)", text)]


def check(domain, problem, plan, show=False):
    """Return (steps done, None) if the plan works, else (legal steps, reason)."""
    actions = {a[1]: dict(zip(a[2::2], a[3::2])) for a in domain if a[0] == ":action"}
    sec = {s[0]: s[1:] for s in problem[1:]}
    kinds = dict(typed(sec[":objects"]))
    state = {tuple(f) for f in sec[":init"]}
    for done, (name, *args) in enumerate(plan):
        if name not in actions:
            return done, f"there is no action called {name}"
        params = typed(actions[name][":parameters"])
        if len(args) != len(params):
            return done, f"{name} takes {len(params)} arguments, not {len(args)}"
        for arg, (_, kind) in zip(args, params):
            if arg not in kinds:
                return done, f"there is no object called {arg}"
            if kinds[arg] != kind:
                return done, f"{arg} is a {kinds[arg]}, but a {kind} is needed there"
        bind = dict(zip((p for p, _ in params), args))
        ground = lambda f: tuple(bind.get(t, t) for t in f)
        broken = [ground(p) for p in conj(actions[name][":precondition"]) if ground(p) not in state]
        if broken:
            return done, "; ".join(WHY[p].format(*a) for p, *a in broken)
        effects = conj(actions[name][":effect"])
        state -= {ground(e[1]) for e in effects if e[0] == "not"}
        state |= {ground(e) for e in effects if e[0] != "not"}
        if show:
            print(f"  {done + 1:3} ok  ({name} {' '.join(args)})")
    missing = [g[1] for g in conj(sec[":goal"][0]) if tuple(g) not in state]
    return len(plan), f"the plan ends, but not served: {', '.join(missing)}" if missing else None


if __name__ == "__main__":
    args = sys.argv[1:]
    show = "-v" in args
    args = [a for a in args if a != "-v"]
    if len(args) < 2:
        sys.exit(__doc__)
    name = args[0]
    domain, problem = parse(ROOT / "domain.pddl"), parse(ROOT / f"{name}.pddl")
    for file in args[1:]:
        plan = read_plan(Path(file).read_text())
        done, error = check(domain, problem, plan, show)
        if error is None:
            extra = done - BEST[name]
            note = ("as short as the planner's" if extra == 0 else f"{extra} more than the best"
                    if extra > 0 else f"{-extra} fewer than our best plan!")
            print(f"{file}: VALID, {done} steps ({note})")
        elif done < len(plan):
            print(f"{file}: ILLEGAL at step {done + 1} of {len(plan)}: ({' '.join(plan[done])})")
            print(f"    {error}")
        else:
            print(f"{file}: INCOMPLETE after {len(plan)} legal steps: {error}")
