# Kitchen Rush: classical PDDL model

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
  top-k/top-quality; `:action-costs` could be added later (e.g. moves cheaper
  than cooking steps).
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

**Diverse planning.** Run top-k / top-quality planners (ForbidIterative, K*,
SymK) on p01 and p02, where optimal search is feasible. Many plans of the same
cost differ in who does what (which chef preps, which burner, which plate) or in
the order of dishes. Compute stability / uniqueness similarity between plans and
discuss that much of the diversity is "symmetric" (same schedule, chefs swapped).
An idea worth trying: a domain variant with chef specialisations
(e.g. `(can-prep ?c ?d)`) to break symmetry and get more meaningful diversity.
p03/p04 can be used with satisficing diverse planners (FI with a greedy base
planner) to show the scaling limits.

**GenAI.** Give an LLM the domain plus a natural-language order (e.g. "table 4
wants two risottos and a soup, burner 2 is broken, plate 3 is dirty") and ask it
to write the problem file; then validate it (parse with the planner, check
objects and init facts against the text, solve, check the plan). Compare
LLM-written problems with our hand-written p01–p04: syntax errors, missing facts
(forgetting `burner-free`, one-directional `connected`), wrong goals, and time to
get a valid file. Optionally also ask the LLM to write the domain from the
textual description above and compare it to ours.

## Running

```
fast-downward.py kitchen-rush/domain.pddl kitchen-rush/p02.pddl --search "astar(hmax())"
fast-downward.py kitchen-rush/domain.pddl kitchen-rush/p04.pddl --search "lazy_greedy([ff()], preferred=[ff()])"
```
