"""Compare an LLM-written PDDL problem with the hand-written one.

usage: python compare.py hand.pddl llm.pddl [llm_name=hand_name ...]

The renames handle names that differ but mean the same thing,
for example pass-area=pass.
"""
import re
import sys


def facts(path, renames):
    """Return the facts in :init and in :goal as two sets of tuples."""
    text = re.sub(r";[^\n]*", "", open(path).read().lower())  # drop comments
    init, goal = text[text.index("(:init"):].split("(:goal")
    result = []
    for part in (init, goal):
        found = set()
        for inside in re.findall(r"\(([^():]+)\)", part):     # innermost (...)
            predicate, *args = inside.split()
            found.add((predicate, *[renames.get(a, a) for a in args]))
        result.append(found)
    return result


hand_file, llm_file, *pairs = sys.argv[1:]
renames = dict(p.split("=") for p in pairs)
for name, hand, llm in zip(("init", "goal"), facts(hand_file, {}), facts(llm_file, renames)):
    print(f"{name}: {len(hand & llm)} of {len(hand)} facts match")
    for fact in sorted(hand - llm):
        print("  missing:", *fact)
    for fact in sorted(llm - hand):
        print("  extra:  ", *fact)
