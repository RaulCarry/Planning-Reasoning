#!/usr/bin/env python3
"""Parse Fast Downward logs from run_all.sh into a markdown table.
Usage: python3 parse_logs.py [logdir]  (default: ./logs)"""
import re, sys, pathlib

logdir = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else pathlib.Path(__file__).parent / "logs")
CONFIGS = ["astar-blind", "astar-hmax", "gbfs-ff", "gbfs-add"]

def grab(pat, text, last=True):
    m = re.findall(pat, text)
    return (m[-1] if last else m[0]) if m else None

print("| Problem | Config | Solved | Plan length | Cost | Expanded | Search time (s) | Peak memory (KB) | Last f-bound |")
print("|---|---|---|---|---|---|---|---|---|")
for p in ["p01", "p02", "p03", "p04"]:
    for c in CONFIGS:
        f = logdir / f"{p}_{c}.log"
        if not f.exists():
            continue
        t = f.read_text()
        solved = "Solution found!" in t
        why = ""
        if not solved:
            if "Time limit has been reached" in t or "search exit code: 23" in t or "exit code: 23" in t:
                why = " (timeout)"
            elif "memory" in t.lower() and ("exit code: 22" in t or "Memory limit" in t):
                why = " (memory)"
            elif "exit code: 12" in t:
                why = " (unsolvable/incomplete)"
        length = grab(r"Plan length: (\d+) step", t)
        cost = grab(r"Plan cost: (\d+)", t)
        exp = grab(r"Expanded (\d+) state", t)
        st = grab(r"Search time: ([\d.]+)s", t)
        mem = grab(r"Peak memory: (\d+) KB", t)
        fb = grab(r"f = (\d+), \d+ evaluated", t)
        if not solved:  # report progress at the limit
            exp = grab(r"f = \d+, \d+ evaluated, (\d+) expanded", t)
            mem = grab(r"\[t=[\d.]+s, (\d+) KB\]", t)
        print(f"| {p} | {c} | {'yes' if solved else 'no' + why} | {length or '-'} | {cost or '-'} | {exp or '-'} | {st or '-'} | {mem or '-'} | {fb or '-'} |")
