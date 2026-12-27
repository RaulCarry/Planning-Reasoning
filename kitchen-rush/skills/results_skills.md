# Kitchen Nightmares: Planning Edition (chef personalities)

An extra on top of the base model: each chef is good at one thing, so it matters **who** does each step.
The base model, its problems and its results are unchanged.

| Chef | Personality | Fetch + prep | Start cooking | Take plate, plate, serve |
|---|---|---|---|---|
| Christian | stove master | 3 | **1** | 3 |
| Simone | prep expert | **1** | 3 | 3 |
| Akshata | plating artist | 3 | 3 | **1** |

Moving, washing a plate and handing over a dish cost 1 for everybody. The numbers are our choice and are set
in the problem files, e.g. `(= (stove-cost christian) 1)`, so they are easy to change. p01 has no Akshata.

## What changed in the model

1. **Action costs.** `:action-costs` and `(:metric minimize (total-cost))`. The cost of an action is looked up
   by chef: `(increase (total-cost) (prep-cost ?c))`. Preconditions and the other effects are the same.
2. **New action `hand-over`** (chef to chef, same place, receiver has free hands). In the base model the chef
   who fetches a dish has to prep and cook it too. With costs alone, Christian does **nothing** in the optimal
   p02 plan we found: Simone does all the prep and cooking, because nobody can pass Christian a dish.

We compare three versions, on the same p01-p04:

- **personalities**: the model above (`domain.pddl`, `p01`-`p04`).
- **no-handover**: personalities, but without the new action.
- **equal**: the new action, but every chef pays 2 for all skilled work. This is the control: it has the same
  actions and states as *personalities*, so any difference in search comes from the personalities alone.

## Plans

Best cost per problem (steps in brackets). p01-p03 are optimal (A*). p04 is the best of the two GBFS runs, not proven optimal.
*equal* uses other prices, so its costs should not be compared with the other two.

| Problem | personalities | no-handover | equal |
|---|---|---|---|
| p01 | 37 (21) | 37 (21) | 32 (21) |
| p02 | **38** (38) | 40 (34) | 50 (33) |
| p03 | **52** (52) | 55 (47) | 70 (47) |
| p04 | **119** (105) | 135 (117) | 139 (99) |

Who does what in the optimal p03 plan (number of actions):

| Chef | prep | stove | plating | hand-over | wash | move |
|---|---|---|---|---|---|---|
| Christian | 0 | 4 | 0 | 0 | 0 | 1 |
| Simone | 7 | 0 | 0 | 4 | 0 | 14 |
| Akshata | 0 | 0 | 12 | 0 | 1 | 9 |

- **The kitchen becomes an assembly line.** In p02 and p03 every skilled action is done by its specialist, so
  cost = number of steps. Simone preps and hands over at the stove, Christian cooks, Akshata plates and serves.
- **The cheapest plan is not the shortest.** p03 takes 52 steps instead of 47, because the hand-overs pay off.
- **Hand-over does not help p01**: there is one burner, two chefs and no plating artist.

## Does it make planning easier?

We expected yes: different chefs means fewer equivalent plans. **Mostly no, and p04 is still unsolved optimally.**

Expanded states:

| Problem | Search | personalities | equal | Ratio |
|---|---|---|---|---|
| p02 | A* blind | 3,673,035 | 4,821,890 | 0.76 |
| p02 | A* h_max | 1,765,109 | 3,774,949 | 0.47 |
| p02 | K* top-k (symmetry pruning) | 371,027 | 93,244 | **3.98** |
| p03 | A* blind | 27,725,945 | 30,327,307 | 0.91 |
| p03 | A* h_max | 19,847,182 | 29,662,605 | 0.67 |
| p03 | K* top-k (symmetry pruning) | 918,747 | 207,884 | **4.42** |

- **Plain A* gets a bit easier**: 9-24% fewer states with blind, 33-53% fewer with h_max.
- **K* gets about 4 times harder.** K* recognises interchangeable chefs and explores only one of each set of
  equivalent states. Once the chefs differ it cannot do that. So symmetry is a problem for a planner that
  ignores it, and an advantage for one that uses it. K* with identical chefs is still far ahead of plain A*.
- **p04 fails with every optimal method, in both versions**: A* blind and K* run out of memory (3 GB), A* h_max
  times out (300 s). GBFS solves it in under 10 s.
- **ForbidIterative's diverse planner did not find cheap plans here**: 52 on p02 (optimum 38), 80 on p03
  (optimum 52), 174 on p04 (GBFS with h_FF: 119).

## All Fast Downward runs

Limits per run: 300 s, 3 GB, 3 runs at a time (plus the K*/FI runs) on 4 cores, 27 Dec 2026. Times are rough;
compare expanded states instead.

| Version | Problem | Config | Cost | Steps | Expanded | Search time (s) |
|---|---|---|---|---|---|---|
| personalities | p01 | astar-blind | 37 | 21 | 2,601 | 0.00 |
| personalities | p01 | astar-hmax | 37 | 25 | 1,949 | 0.01 |
| personalities | p01 | gbfs-ff | 37 | 21 | 46 | 0.00 |
| personalities | p01 | gbfs-add | 37 | 21 | 46 | 0.00 |
| personalities | p02 | astar-blind | 38 | 38 | 3,673,035 | 11.57 |
| personalities | p02 | astar-hmax | 38 | 38 | 1,765,109 | 17.69 |
| personalities | p02 | gbfs-ff | 38 | 38 | 162 | 0.00 |
| personalities | p02 | gbfs-add | 53 | 39 | 88 | 0.01 |
| personalities | p03 | astar-blind | 52 | 52 | 27,725,945 | 97.99 |
| personalities | p03 | astar-hmax | 52 | 52 | 19,847,182 | 212.81 |
| personalities | p03 | gbfs-ff | 57 | 55 | 327 | 0.00 |
| personalities | p03 | gbfs-add | 68 | 54 | 2,415 | 0.10 |
| personalities | p04 | astar-blind | none (memory) | - | 23,359,466+ | - |
| personalities | p04 | astar-hmax | none (timeout) | - | 5,226,931+ | - |
| personalities | p04 | gbfs-ff | 119 | 105 | 1,754 | 0.07 |
| personalities | p04 | gbfs-add | 155 | 113 | 78,033 | 7.62 |
| equal | p01 | astar-blind | 32 | 21 | 2,501 | 0.00 |
| equal | p01 | astar-hmax | 32 | 21 | 1,801 | 0.01 |
| equal | p01 | gbfs-ff | 33 | 22 | 38 | 0.00 |
| equal | p01 | gbfs-add | 32 | 21 | 49 | 0.00 |
| equal | p02 | astar-blind | 50 | 33 | 4,821,890 | 15.34 |
| equal | p02 | astar-hmax | 50 | 33 | 3,774,949 | 33.56 |
| equal | p02 | gbfs-ff | 50 | 33 | 65 | 0.00 |
| equal | p02 | gbfs-add | 51 | 34 | 57 | 0.00 |
| equal | p03 | astar-blind | 70 | 47 | 30,327,307 | 112.69 |
| equal | p03 | astar-hmax | 70 | 47 | 29,662,605 | 289.56 |
| equal | p03 | gbfs-ff | 71 | 48 | 140 | 0.00 |
| equal | p03 | gbfs-add | 73 | 50 | 711 | 0.03 |
| equal | p04 | astar-blind | none (memory) | - | 23,844,832+ | - |
| equal | p04 | astar-hmax | none (timeout) | - | 3,978,372+ | - |
| equal | p04 | gbfs-ff | 151 | 111 | 722 | 0.03 |
| equal | p04 | gbfs-add | 139 | 99 | 4,091 | 0.50 |
| no-handover | p01 | astar-blind | 37 | 21 | 2,567 | 0.01 |
| no-handover | p01 | astar-hmax | 37 | 21 | 1,759 | 0.00 |
| no-handover | p01 | gbfs-ff | 37 | 21 | 37 | 0.00 |
| no-handover | p01 | gbfs-add | 37 | 21 | 46 | 0.00 |
| no-handover | p02 | astar-blind | 40 | 34 | 3,659,070 | 11.57 |
| no-handover | p02 | astar-hmax | 40 | 34 | 1,742,556 | 12.27 |
| no-handover | p02 | gbfs-ff | 46 | 34 | 262 | 0.00 |
| no-handover | p02 | gbfs-add | 54 | 36 | 99 | 0.00 |
| no-handover | p03 | astar-blind | 55 | 47 | 27,390,329 | 96.02 |
| no-handover | p03 | astar-hmax | 55 | 47 | 19,494,080 | 145.77 |
| no-handover | p03 | gbfs-ff | 64 | 50 | 561 | 0.02 |
| no-handover | p03 | gbfs-add | 77 | 49 | 1,061 | 0.03 |
| no-handover | p04 | astar-blind | not run | - | - | - |
| no-handover | p04 | astar-hmax | not run | - | - | - |
| no-handover | p04 | gbfs-ff | 135 | 117 | 1,077 | 0.04 |
| no-handover | p04 | gbfs-add | 161 | 111 | 47,895 | 3.38 |

Every plan above, and every FI and K* plan for *personalities*, was replayed step by step against the PDDL
(preconditions, goal and cost) with `replay.py`.

## Reproduce

```bash
python3 -m venv fdenv && fdenv/bin/pip install up-fast-downward
FD=$(echo $PWD/fdenv/lib/python3.*/site-packages/up_fast_downward/downward/fast-downward.py) \
  PY=$PWD/fdenv/bin/python3 bash skills/run_all.sh          # about 15 min
python3 skills/replay.py skills/domain.pddl skills/p03.pddl skills/logs/personalities_p03_astar-blind.plan
```

K* and FI: `../experiments/diverse/run_diverse.py` on these problem files. Output is in `diverse/`.
