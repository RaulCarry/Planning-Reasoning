# Kitchen Nightmares: Planning Edition (GenAI variant)

Variant 2 of the project: can an LLM write our problem files? We described p01-p04 in English, gave each
description plus `domain.pddl` to Claude, ChatGPT and Gemini, and compared their files with the hand-written ones.
Each problem has a **precise** description (every fact stated) and a **natural** one (how a head chef would say it;
it leaves out positions, rooms and plates). One run per prompt, 22 Dec 2026.
Short report with the discussion: [`genai_report.pdf`](experiments/genai/genai_report.pdf).

## Results

Planner: Fast Downward. p01-p03 use A* with the blind heuristic (optimal), p04 uses lazy greedy search with h^FF.
"Init facts matching" counts how many starting facts of our file are also in the LLM's file.

| Order | LLM | Init facts matching | Extra init facts | Goal | Plan length |
|---|---|---|---|---|---|
| p01 precise | hand-written | 22/22 | 0 | - | 21 |
| p01 precise | Claude Sonnet | 22/22 | 0 | correct | 21 |
| p01 natural | Claude Sonnet | 21/22 | 1 | correct | 20 |
| p01 precise | ChatGPT | 22/22 | 0 | correct | 21 |
| p01 natural | ChatGPT | 18/22 | 9 | correct | 24 |
| p01 precise | Gemini | 22/22 | 0 | correct | 21 |
| p01 natural | Gemini | 20/22 | 7 | correct | 20 |
| p02 precise | hand-written | 37/37 | 0 | - | 33 |
| p02 precise | Claude Sonnet | 37/37 | 0 | correct | 33 |
| p02 natural | Claude Sonnet | 29/37 | 4 | correct | 30 |
| p02 precise | ChatGPT | 36/37 | 0 | correct | UNSOLVABLE |
| p02 natural | ChatGPT | 11/37 | 13 | correct | UNSOLVABLE |
| p02 precise | Gemini | 37/37 | 0 | correct | 33 |
| p02 natural | Gemini | 30/37 | 5 | correct | 32 |
| p03 precise | hand-written | 39/39 | 0 | - | 47 |
| p03 precise | Claude Sonnet | 39/39 | 0 | correct | 47 |
| p03 natural | Claude Sonnet | 12/39 | 17 | correct | 23 |
| p03 precise | ChatGPT | 38/39 | 0 | correct | UNSOLVABLE |
| p03 natural | ChatGPT | 30/39 | 4 | correct | 42 |
| p03 precise | Gemini | 39/39 | 0 | correct | 47 |
| p03 natural | Gemini | 32/39 | 7 | correct | 46 |
| p04 precise | hand-written | 64/64 | 0 | - | 105 (greedy) |
| p04 precise | Claude Sonnet | 64/64 | 0 | correct | 105 (greedy) |
| p04 natural | Claude Sonnet | 35/64 | 13 | correct | 85 (greedy) |
| p04 precise | ChatGPT | 64/64 | 0 | correct | 105 (greedy) |
| p04 natural | ChatGPT | 17/64 | 26 | correct | 40 (greedy) |
| p04 precise | Gemini | 64/64 | 0 | correct | 105 (greedy) |
| p04 natural | Gemini | 35/64 | 16 | correct | UNSOLVABLE |

## Notes

- Names that mean the same place are treated as equal (e.g. storage = pantry).
- ChatGPT's natural p01 adds a "kitchen" room (no counterpart, not matched) and a sink that is never used, since both plates are clean.
- Gemini's natural p01 moves both chefs, adds an unused sink, and adds a direct pantry-stove connection.
- Claude's natural p02 has no dirty plate, starts all chefs in the pantry, and puts the sink next to the pass.
- "Matching" means equal to the hand-written file. Natural orders leave facts out on purpose, so differences there are assumptions, not PDDL errors.
- ChatGPT's precise p02 omits (prepped pasta) although the text states it: a real LLM error. Fast Downward: provably unsolvable.
- ChatGPT's natural p02 uses a single location "kitchen" (not matched to any of the five real ones, hence the low count) and never says where the pasta's ingredients are, so the pasta cannot be fetched.
- Gemini's natural p02 moves all chefs, links the sink to the pass instead of the stove, and has no dirty plate. All three LLMs assumed exactly 3 clean plates in natural p02.
- Claude's natural p03 uses a single location "kitchen" and 4 clean plates, so the plate washing that p03 requires (4 dishes, 3 clean plates) disappears.
- ChatGPT's precise p03 omits (prepped pasta) again: it writes the comment ";; Pasta is already ready to cook" with no fact under it.
- ChatGPT's natural p03 has no sink and 4 clean plates (no washing), and starts all chefs in the pantry.
- Gemini's natural p03 moves all chefs, links the sink to the pass instead of the stove, and has 4 clean plates (no washing). All three LLMs assumed 4 clean plates in natural p03.
- p04 is too large for optimal search, so its plan lengths come from lazy greedy search with h_FF (preferred operators) and are not guaranteed shortest. Claude's natural p04 has 4 areas in a line (matched to pantry, prep1, stove-a, pass), no fridge, second stove or sink, and 7 clean plates, so no washing (3 washes needed in the hand-written p04).
- ChatGPT's natural p04 uses a single location again and 7 clean plates.
- Gemini's natural p04 omits (prepped pasta) and (prepped omelette), leaving only a comment; adding both makes it solvable. It also assumes 7 clean plates.

## Totals over 24 files (one run each)

| LLM | Precise exact | Natural solvable | Natural exact |
|---|---|---|---|
| Claude | 4/4 | 4/4 | 0/4 |
| ChatGPT | 2/4 | 3/4 | 0/4 |
| Gemini | 4/4 | 3/4 | 0/4 |
| Total | 10/12 | 10/12 | 0/12 |

All 24 files parse and have the correct goal. All 4 unsolvable files miss a starting fact for a dish that needs no prep.

## Repair round (prompt: domain, order, failed file, and only "Task is provably unsolvable.")

| Repaired file | What the LLM changed | Init facts matching | Plan |
|---|---|---|---|
| ChatGPT p02 precise | added (prepped pasta) | 37/37 | 33 |
| ChatGPT p02 natural | added (ingredients-at pasta kitchen) | 11/37 | 17 |
| ChatGPT p03 precise | added (prepped pasta) | 39/39 | 47 |
| Gemini p04 natural | added (prepped pasta), (prepped omelette) | 37/64 | 87 (greedy) |

All 4 repairs worked on the first attempt; no other fact was changed. The two natural files still describe a different kitchen.

## Reproduce

Start in the repo root. This needs `fast-downward.py` from `pip install up-fast-downward`.

```bash
cd kitchen-rush
G=experiments/genai

# rebuild a prompt (instruction + domain + order)
sh $G/make_prompt.sh domain.pddl p02_precise

# compare an LLM file with ours; name=name pairs say which names mean the same thing
python3 $G/compare.py p02.pddl $G/outputs/chatgpt/p02_precise.pddl
python3 $G/compare.py p02.pddl $G/outputs/claude/p02_precise.pddl pass-area=pass sink-area=sink

# is there a plan? (p01-p03, then p04)
fast-downward.py domain.pddl $G/outputs/chatgpt/p02_precise.pddl --search "astar(blind())"
fast-downward.py domain.pddl $G/outputs/claude/p04_precise.pddl --evaluator "h=ff()" --search "lazy_greedy([h],preferred=[h])"
```

Files in [`experiments/genai/`](experiments/genai/): `orders/` (the English descriptions), `prompts/` (the exact text
each LLM got), `outputs/` (the LLM files as returned, mistakes included; `repaired/` holds the second tries),
`compare.py`, `make_prompt.sh`, `make_report.py` and `genai_report.pdf`.
