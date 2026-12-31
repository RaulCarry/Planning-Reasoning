# Beat the planner

Can an LLM write the plan itself, instead of the problem file? Each LLM gets `domain.pddl` plus our own problem file and must answer with a plan. `check_plan.py` then walks through the plan and stops at the first illegal step.

- `prompts/`: the exact text to paste, one new chat per prompt (made by `make_prompts.sh`)
- `outputs/<who>/p01.txt`: answers as returned, mistakes included
- `results.md`: results table; `lama/`: the extra planner run on p04
- `play_by_hand.md`: p01 in plain words, for the three of us

```bash
python3 check_plan.py p01 outputs/chatgpt/p01.txt      # add -v to see every step
```

Shortest plans (A*, see `results.md`): p01 21, p02 33, p03 47 steps. p04 has no proven optimum; the best plan we found has 96 (ForbidIterative, see `results_diverse.md`).
