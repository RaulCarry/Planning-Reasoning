#!/usr/bin/env python3
"""Check Kitchen Rush plans and show who did what.
Replays each plan against the PDDL (preconditions, effects, goal, cost), then prints, per chef, how
many actions of each kind of work they did.
Usage: python3 replay.py DOMAIN PROBLEM PLAN [PLAN ...]"""
import re, sys
from collections import Counter
from pathlib import Path

KIND = {"fetch-ingredients": "prep", "prep": "prep", "start-cooking": "stove",
        "take-plate": "plating", "plate-dish": "plating", "serve": "plating",
        "hand-over": "hand-over", "wash-plate": "wash", "move": "move"}


def parse(path):
    toks = re.findall(r"[()]|[^\s()]+", re.sub(r";.*", "", Path(path).read_text().lower()))
    def rd(i):
        out = []
        while toks[i] != ")":
            if toks[i] == "(":
                x, i = rd(i + 1)
            else:
                x, i = toks[i], i + 1
            out.append(x)
        return out, i + 1
    return rd(1)[0]


def conj(f):
    return f[1:] if f[0] == "and" else [f]


def replay(domain, problem, plan):
    acts = {a[1]: dict(zip(a[2::2], a[3::2])) for a in domain if a[0] == ":action"}
    sec = {s[0]: s for s in problem[1:]}
    state, val = set(), {}
    for f in sec[":init"][1:]:
        if f[0] == "=":
            val[tuple(f[1])] = int(f[2])
        else:
            state.add(tuple(f))
    cost, work = 0, Counter()
    for n, line in enumerate(plan, 1):
        name, *args = line.strip("()\n ").split()
        a = acts[name]
        s = dict(zip([p for p in a[":parameters"] if p.startswith("?")], args))
        g = lambda f: tuple(s.get(t, t) for t in f)
        for p in conj(a[":precondition"]):
            assert g(p) in state, f"step {n} {line}: {g(p)} does not hold"
        add, dele = set(), set()
        step = 0 if any(e[0] == "increase" for e in conj(a[":effect"])) else 1
        for e in conj(a[":effect"]):
            if e[0] == "increase":
                step = int(e[2]) if isinstance(e[2], str) else val[g(e[2])]
            elif e[0] == "not":
                dele.add(g(e[1]))
            else:
                add.add(g(e))
        state = (state - dele) | add
        cost += step
        work[args[0], KIND[name]] += 1
    missing = [f for f in conj(sec[":goal"][1]) if tuple(f) not in state]
    assert not missing, f"goal not reached: {missing}"
    return cost, work


if __name__ == "__main__":
    dom, prob = parse(sys.argv[1]), parse(sys.argv[2])
    cols = ["prep", "stove", "plating", "hand-over", "wash", "move"]
    for f in sys.argv[3:]:
        plan = [l for l in Path(f).read_text().splitlines() if l.startswith("(")]
        cost, work = replay(dom, prob, plan)
        print(f"\n{Path(f).name}: valid, {len(plan)} steps, cost {cost}")
        print("| Chef | " + " | ".join(cols) + " |\n|" + "---|" * (len(cols) + 1))
        for c in ["christian", "simone", "akshata"]:
            if any(k[0] == c for k in work):
                print(f"| {c} | " + " | ".join(str(work[c, k]) for k in cols) + " |")
