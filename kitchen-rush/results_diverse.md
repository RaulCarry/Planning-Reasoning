# Kitchen Nightmares: Planning Edition (diverse planning variant)

Variant 1 of the project: instead of one plan, ask for **many plans** and look at how different they are.
Planners from the course (deck 20, Diverse Planning): ForbidIterative (FI), K* and SymK, run on 20 Dec 2026
in the same 4-core / 15 GB Linux container as `results.md`.
Packages: `forbiditerative` 1.1.4, `kstar-planner` 1.6.0, `up-symk` 1.7.0 (pip).
Limits per run: **300 s, 3 GB memory**. Unit costs, so cost = plan length.

## Configurations

| Name | Problem solved | Planner | Notes |
|---|---|---|---|
| fi-topk | top-k, k = 10 | ForbidIterative | optimal plan, then forbid it and re-plan |
| kstar-topk | top-k, k = 10 | K* (A* + Eppstein), blind heuristic | uses structural symmetry pruning |
| symk-topk | top-k, k = 10 | SymK (bidirectional symbolic search) | loopless (simple) plans |
| symk-topq | top-quality, q = 1.0 | SymK | counts **all** optimal loopless plans |
| kstar-utopq | unordered top-quality, q = 1.0 | K* | optimal plans, counting reorderings of the same actions once |
| fi-diverse | diverse, k = 5 | ForbidIterative (satisficing, "agl") | 5 plans picked to differ, not optimal |

How different the plans are is measured with the **stability similarity** from the slides,
sim(π, π') = |A(π) ∩ A(π')| / |A(π) ∪ A(π')|, where A(π) is the set of actions of π
(1 = same actions, 0 = nothing in common). "Distinct action sets" counts plans that are not just reorderings
of each other; "chef-dish assignments" counts different ways of choosing which chef cooks which dish.

## Results

| Problem | Config | Solved | Plans | Costs | Distinct action sets | Chef-dish assignments | Avg stability sim. | Min stability sim. | Wall time (s) |
|---|---|---|---|---|---|---|---|---|---|
| p01 | fi-topk | yes | 10 | 21-21 | 1 | 1 | 1.00 | 1.00 | 0.2 |
| p01 | kstar-topk | yes | 10 | 21-21 | 2 | 1 | 0.86 | 0.62 | 0.1 |
| p01 | symk-topk | yes | 10 | 21-21 | 1 | 1 | 1.00 | 1.00 | 0.4 |
| p01 | symk-topq | yes | 62652 | 21-21 | - | - | - | - | 17.3 |
| p01 | kstar-utopq | yes | 2 | 21-21 | 2 | 1 | 0.62 | 0.62 | 0.5 |
| p01 | fi-diverse | yes | 5 | 21-23 | 5 | 1 | 0.70 | 0.52 | 0.3 |
| p02 | fi-topk | yes | 10 | 33-33 | 1 | 1 | 1.00 | 1.00 | 2.2 |
| p02 | kstar-topk | yes | 10 | 33-33 | 5 | 2 | 0.64 | 0.38 | 1.9 |
| p02 | symk-topk | yes | 10 | 33-33 | 2 | 1 | 0.92 | 0.86 | 2.7 |
| p02 | symk-topq | no (timeout) | 0 | - | - | - | - | - | 300.9 |
| p02 | kstar-utopq | no (timeout) | 0 | - | - | - | - | - | 300.0 |
| p02 | fi-diverse | yes | 5 | 34-34 | 5 | 1 | 0.57 | 0.43 | 0.2 |
| p03 | fi-topk | yes | 10 | 47-47 | 1 | 1 | 1.00 | 1.00 | 7.5 |
| p03 | kstar-topk | yes | 10 | 47-47 | 7 | 2 | 0.53 | 0.14 | 4.5 |
| p03 | symk-topk | yes | 10 | 47-47 | 2 | 1 | 0.94 | 0.89 | 25.3 |
| p03 | symk-topq | no (timeout) | 0 | - | - | - | - | - | 300.9 |
| p03 | kstar-utopq | no (timeout) | 0 | - | - | - | - | - | 299.8 |
| p03 | fi-diverse | yes | 5 | 48-48 | 5 | 1 | 0.67 | 0.55 | 0.3 |
| p04 | fi-topk | no (timeout, killed at 360 s) | - | - | - | - | - | - | >= 300 |
| p04 | kstar-topk | no (memory) | 0 | - | - | - | - | - | 59.6 |
| p04 | symk-topk | no (timeout) | 0 | - | - | - | - | - | 300.8 |
| p04 | symk-topq | no (timeout) | 0 | - | - | - | - | - | 300.9 |
| p04 | kstar-utopq | no (memory) | 0 | - | - | - | - | - | 57.6 |
| p04 | fi-diverse | yes | 5 | 96-96 | 5 | 1 | 0.79 | 0.73 | 0.6 |

For symk-topq the "Plans" column is the number of optimal plans SymK counted (it stores only one of them),
so the similarity columns are empty.

## Observations

- **Top-k plans are mostly the same plan.** On every problem FI's 10 optimal plans have only 1 distinct action
  set (avg similarity 1.00): they are the same actions in a different order (chef A moves before chef B, etc.).
  SymK top-k is almost the same (1-2 action sets). Top-k answers "give me the k best", not "give me k different".
- **The number of optimal plans explodes.** SymK counted **62,652 optimal plans for p01** (21 steps) in 17 s.
  For p02 and p03 it reaches the optimal bound in a few seconds (33 and 47) but cannot finish listing them
  within 300 s. Almost all of them are interleavings of the two (or three) chefs' independent actions.
- **Unordered top-quality removes the reorderings.** K* unordered top-q leaves only **2 genuinely different
  optimal plans for p01**, and they differ only in which plate goes with which dish (plate1/plate2 are
  identical objects). So in p01 there is essentially one optimal way to run the kitchen. On p02/p03 even this
  does not finish: the unordered check still has to go through the huge set of ordered plans.
- **Symmetry pruning matters a lot.** K* top-k uses structural symmetries (chefs, plates, burners that are
  interchangeable). It finds 10 optimal p03 plans in 4.5 s after expanding 0.2M states, while plain A* with
  blind needed 30M expansions and 67 s for a single plan (`results.md`). Its plans are also the most varied
  top-k plans (p03: 7 action sets, 2 different workload splits, min similarity 0.14), because swapping two
  chefs' roles changes almost every action name.
- **Diverse planning gives different plans cheaply, but some differences are cosmetic.** FI diverse returns
  5 plans on every problem in under 1 s, including **p04 (cost 96, the best p04 plan we have; GBFS gave 99-105)**.
  Plans cost 0-2 steps more than optimal (p02 34 vs 33, p03 48 vs 47). The price: some of the "diversity" is
  useless, e.g. in p01 two of the plans just add `move simone pass stove` / `move simone stove pass`
  (walk there and back), and another swaps the identical plates. Stability similarity sees these as
  different plans, a cook would not.
- **All diverse plans keep the same chef-dish assignment** (1 per problem): FI diverse varies small details,
  not who cooks what. Only K* found a second split (p02, p03), among optimal plans.

## Where the planners stop scaling (p04: 3 chefs, 5 dishes, 105-step satisficing plans)

| Config | What happened on p04 |
|---|---|
| fi-topk | no plan: its first step is an optimal search, which never finishes (killed at 360 s) |
| kstar-topk / kstar-utopq | out of memory (3 GB) after 58 s, A* phase still at f = 22 |
| symk-topk / symk-topq | timeout at 300 s, symbolic search had only proven that no plan is shorter than 29 steps |
| fi-diverse | **solved**, 5 plans of cost 96 in 0.6 s |

Everything that needs **optimal** plans (top-k, top-quality) inherits the limit of optimal search seen in
`results.md`: fine up to p03 (47 steps) for top-k, only p01 for top-quality, nothing on p04.
Only the satisficing diverse planner scales to p04.

## Reproduce

```bash
python3 -m venv dpenv && dpenv/bin/pip install forbiditerative kstar-planner up-symk
PY=dpenv/bin/python3 bash experiments/diverse/run_diverse.sh    # ~20 min, 3 runs in parallel
python3 experiments/diverse/analyse.py experiments/diverse/logs > table.md
```

Plans (JSON) and planner logs: `experiments/diverse/logs/`.
