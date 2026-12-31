# Kitchen Nightmares: Planning Edition

A classical PDDL model of a restaurant kitchen during a dinner rush. The PDDL domain is called `kitchen-rush`.

Group: Christian, Simone, Akshata. Variants: **Diverse Planning** and **GenAI**.

## The problem in words

A restaurant kitchen receives an order of several dishes. Three chefs share the
kitchen: a pantry/fridge where ingredients are stored, prep counters, one or more
stoves with a limited number of burners, a sink and the pass (where plates go out
to the dining room). For every ordered dish a chef must fetch its ingredients,
prep them if needed (chop, marinate), put the dish on a free burner, and later
take it off onto a clean plate and bring it to the pass. A dish blocks its
burner from the moment it starts cooking until it is plated, so with few burners
the kitchen must decide which dishes go on first. Clean plates are limited too:
dirty plates must be washed at the sink before use. The goal is that every
ordered dish is served.

## Files

All PDDL files are in [`kitchen-rush/`](kitchen-rush/).

| File | Content |
|---|---|
| [`kitchen-rush/domain.pddl`](kitchen-rush/domain.pddl) | Domain, `:strips` + `:typing` only (no negative preconditions, no ADL) |
| [`kitchen-rush/p01.pddl`](kitchen-rush/p01.pddl) | 2 chefs, 2 dishes, 1 burner, 4 locations |
| [`kitchen-rush/p02.pddl`](kitchen-rush/p02.pddl) | 3 chefs, 3 dishes, 2 burners, 1 dirty plate, 5 locations |
| [`kitchen-rush/p03.pddl`](kitchen-rush/p03.pddl) | 3 chefs, 4 dishes, 2 burners, 1 dirty plate, 5 locations |
| [`kitchen-rush/p04.pddl`](kitchen-rush/p04.pddl) | 3 chefs, 7 dishes, 3 burners on 2 stoves, 3 dirty plates, 8 locations |

## Modelling choices

- **Classical, not temporal.** Cooking is split into `start-cooking` and
  `plate-dish`. Between the two, the dish sits on the burner and the chef's hands
  are free, so other actions (by any chef) can happen in between. This gives the
  "parallel dishes on limited burners" flavour without durations, and keeps the
  model usable by the diverse planners (FI, K*, SymK), which only accept classical
  PDDL. A temporal version would be a separate variant; we don't need it.
- **Burners are resources** via `burner-free`: deleted by `start-cooking`,
  re-added by `plate-dish`.
- **One thing in hand per chef** (`hands-free`, `carrying`, `carrying-plate`).
- **Prep is optional per dish**: dishes that need it start with `needs-prep`,
  others start already `prepped` (e.g. dry pasta, omelette).
- **Plates**: plating deletes `clean`, so a plate holds one dish; serving takes
  the plate out of the kitchen. Dirty plates must be washed (`wash-plate`) first.
- **Unit costs.** Every action costs 1, so plan cost = plan length. Fine for
  top-k/top-quality; the chef personalities extra below adds
  `:action-costs`.
- **Dropped on purpose:** an explicit `finish-cooking` / `cooked` step. It roughly
  doubled the optimal search effort (p02: 3.35M → 1.74M expansions with LM-cut
  after removing it) without adding anything to the plans.

Actions: `move`, `fetch-ingredients`, `prep`, `start-cooking`, `take-plate`,
`plate-dish`, `serve`, `wash-plate`.

## Planner results (Fast Downward, 300 s limit, 3 GB)

Full table, observations and how to reproduce: [`kitchen-rush/results.md`](kitchen-rush/results.md).
Scripts and logs: [`kitchen-rush/experiments/`](kitchen-rush/experiments/).

Plan length (expanded states, search time).

| Problem | A* + blind (optimal) | A* + h_max (optimal) | Lazy GBFS + h^FF (pref. ops) | Eager GBFS + h^add (pref. ops) |
|---|---|---|---|---|
| p01 | 21 (2,318, 0.00 s) | 21 (1,615, 0.00 s) | 22 (38) | 22 (42) |
| p02 | 33 (4,346,149, 8.4 s) | 33 (3,128,036, 16 s) | 38 (103) | 34 (56) |
| p03 | 47 (30,139,853, 67 s) | 47 (28,666,970, 147 s) | 53 (203) | 50 (774) |
| p04 | out of memory | timeout | 105 (718, 0.01 s) | 99 (2,455, 0.20 s) |

Observations for the slides:
- Satisficing search with h^FF / h^add solves everything in under a second, with
  plans 3–15% longer than optimal where the optimum is known.
- Optimal search blows up quickly. The main cause is **chef symmetry**: the three
  chefs are interchangeable, so the same schedule appears with chefs permuted,
  and independent moves can be interleaved in many orders.
- h_max expands only 5–30% fewer states than blind but costs more per state, so
  blind is faster in wall-clock time. h_max takes only the most expensive single
  subgoal, and here many dishes are independent with similar costs.
- The domain is pure STRIPS, so no ADL → STRIPS downgrade was needed to use the
  heuristics.

## How the variants plug in

**Diverse planning (done).** ForbidIterative, K* and SymK run on p01-p04
(top-k k=10, top-quality q=1.0, unordered top-quality, diverse k=5; 300 s, 3 GB).
Full table and discussion: [`kitchen-rush/results_diverse.md`](kitchen-rush/results_diverse.md),
scripts and plans: [`kitchen-rush/experiments/diverse/`](kitchen-rush/experiments/diverse/).
- Top-k plans are mostly the same actions reordered (FI: 10 optimal plans, 1 distinct action set).
- p01 has **62,652 optimal plans** (SymK), but only **2** up to reordering (K* unordered top-q),
  and those only swap two identical plates.
- K*'s symmetry pruning finds 10 optimal p03 plans in 4.5 s (A* blind: 67 s for one).
- Limits: top-quality only finishes p01, and every optimal method fails on p04. FI diverse
  (satisficing) still gives 5 plans of cost 96 on p04 in 0.6 s, but some of its "diversity"
  is detours (stability similarity can't tell useful from useless differences).

**GenAI (done, by Akshata).** Can an LLM write our problem files? p01-p04 were described in
English in two ways: **precise** (every fact stated) and **natural** (how a head chef would say it).
Claude, ChatGPT and Gemini each got `domain.pddl` plus one description, one run per prompt, 24 files in all.
Full table and notes: [`kitchen-rush/results_genai.md`](kitchen-rush/results_genai.md), short report:
[`genai_report.pdf`](kitchen-rush/experiments/genai/genai_report.pdf), prompts and LLM files:
[`kitchen-rush/experiments/genai/`](kitchen-rush/experiments/genai/).
- All 24 files parse and have the correct goal.
- Precise descriptions: **10 of 12** files match ours exactly (apart from some names).
- Natural descriptions: 10 of 12 can be solved, but **none** matches our kitchen. The LLMs fill in what
  the text leaves out, e.g. enough clean plates that nobody has to wash any.
- All 4 unsolvable files miss a starting fact for a dish that needs no prep, such as `(prepped pasta)`. Given
  only the planner's message "Task is provably unsolvable", the LLMs repaired all 4 on the first try.
- So the planner catches impossible problems, but not a valid file that describes the wrong kitchen.

## Extra: beat the planner

Can an LLM write the plan itself? ChatGPT, Gemini and Claude got our domain and problem files and had to
answer with a plan, without running code. A small checker then replays each plan and stops at the first illegal step.
Tables and notes: [`results.md`](kitchen-rush/experiments/genai/plans/results.md), prompts, answers and checker:
[`kitchen-rush/experiments/genai/plans/`](kitchen-rush/experiments/genai/plans/).

| Problem | Our planners' best | ChatGPT | Gemini | Claude Sonnet 5.6 |
|---|---|---|---|---|
| p01 | 21 (optimal) | 21 | 21 | 21 |
| p03 | 47 (optimal) | 50 | 47 | 47 |
| p04 | 96 (not proven optimal) | **90** | illegal at step 29 of 92 | **90** |

- Claude Opus 5.6 was tried on p04 only and also gave a valid plan of 90 steps.
- A good plan and a broken one look alike until they are checked, and only optimal search can prove that a plan
  is the shortest. We don't know if 90 is.
- One run per prompt, so this does not rank the LLMs.

## Extra: chef personalities

The same kitchen, but each chef is good at one thing: Christian is the stove master,
Simone the prep expert and Akshata the plating artist. Work in their speciality costs 1,
other skilled work costs 3. A new `hand-over` action lets chefs pass dishes to each other.
Model, plans and full tables: [`kitchen-rush/skills/results_skills.md`](kitchen-rush/skills/results_skills.md).

- The kitchen becomes an assembly line: in the optimal p02 and p03 plans every skilled
  action is done by its specialist.
- The cheapest plan is not the shortest: p03 takes 52 steps instead of 47, because the
  hand-overs pay off.
- Compared with equally skilled chefs, A* expands 9–53% fewer states on p02 and p03, but K*
  expands about 4 times more, because it can no longer prune interchangeable chefs.
- p04 is still not solved optimally (best plan found: cost 119, with GBFS + h^FF).

## Running

```
fast-downward.py kitchen-rush/domain.pddl kitchen-rush/p02.pddl --search "astar(hmax())"
fast-downward.py kitchen-rush/domain.pddl kitchen-rush/p04.pddl --search "lazy_greedy([ff()], preferred=[ff()])"
```
