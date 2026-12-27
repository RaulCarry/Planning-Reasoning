# Kitchen Nightmares: Planning Edition (planner results)

Fast Downward (pip package `up-fast-downward` 1.0.0), run on 19 Dec 2026 in a 4-core / 15 GB Linux container.
Limits per run: **300 s search time, 3 GB memory**. All actions have unit cost, so plan cost = plan length.

Configurations:

| Name | Search | Heuristic | Optimal? |
|---|---|---|---|
| astar-blind | A* | blind | yes |
| astar-hmax | A* | h_max (admissible) | yes |
| gbfs-ff | lazy greedy best-first, preferred operators | FF | no (satisficing) |
| gbfs-add | eager greedy best-first, preferred operators | h_add | no (satisficing) |

## Results

For unsolved runs, "Expanded", "Peak memory" and "Last f-bound" show how far search got when the limit hit.

| Problem | Config | Solved | Plan length | Cost | Expanded | Search time (s) | Peak memory (KB) | Last f-bound |
|---|---|---|---|---|---|---|---|---|
| p01 | astar-blind | yes | 21 | 21 | 2318 | 0.003092 | 11272 | 21 |
| p01 | astar-hmax | yes | 21 | 21 | 1615 | 0.001230 | 11268 | 21 |
| p01 | gbfs-ff | yes | 22 | 22 | 38 | 0.000000 | 11268 | - |
| p01 | gbfs-add | yes | 22 | 22 | 42 | 0.000000 | 11272 | - |
| p02 | astar-blind | yes | 33 | 33 | 4346149 | 8.414640 | 206220 | 33 |
| p02 | astar-hmax | yes | 33 | 33 | 3128036 | 16.102615 | 208524 | 33 |
| p02 | gbfs-ff | yes | 38 | 38 | 103 | 0.000000 | 11400 | - |
| p02 | gbfs-add | yes | 34 | 34 | 56 | 0.000000 | 11400 | - |
| p03 | astar-blind | yes | 47 | 47 | 30139853 | 66.593940 | 1525660 | 47 |
| p03 | astar-hmax | yes | 47 | 47 | 28666970 | 147.114878 | 1524272 | 47 |
| p03 | gbfs-ff | yes | 53 | 53 | 203 | 0.000000 | 11400 | - |
| p03 | gbfs-add | yes | 50 | 50 | 774 | 0.019997 | 11532 | - |
| p04 | astar-blind | no (memory) | - | - | 30317790 | - | 2119964 | 19 |
| p04 | astar-hmax | no (timeout) | - | - | 9337812 | - | 943424 | 23 |
| p04 | gbfs-ff | yes | 105 | 105 | 718 | 0.011895 | 11840 | - |
| p04 | gbfs-add | yes | 99 | 99 | 2455 | 0.203963 | 12508 | - |

## Observations

- **Optimal plans:** p01 = 21, p02 = 33, p03 = 47 steps (blind and h_max agree). p04 has no proven optimum within the limits.
- **h_max prunes very little.** It expands only 5-30% fewer states than blind (p02: 3.1M vs 4.3M, p03: 28.7M vs 30.1M) but each evaluation is costlier, so it is about 2x slower on wall time. This fits the theory: h_max <= h+ takes only the most expensive single subgoal, and here many subgoals (dishes, plates, chefs) are independent and cost roughly the same, so the max greatly underestimates the sum.
- **p04 stays out of reach for optimal search:** blind runs out of memory at f = 19, h_max times out at f = 23.
- The optimal-search blow-up is mostly caused by **chef/burner symmetry**: many interleavings of the same work have equal cost, so A* has to close huge plateaus at each f-layer.
- **Satisficing GBFS solves everything instantly** (< 0.3 s, a few hundred to a few thousand expansions). Plans are 3-15% longer than optimal (p02: ff 38 / add 34 vs 33; p03: 53 / 50 vs 47). h_add gave shorter plans than FF on p02-p04 here, FF usually expanded fewer states (all except p02).

## Reproduce

```bash
python3 -m venv fdenv && fdenv/bin/pip install up-fast-downward
FD=fdenv/lib/python3.*/site-packages/up_fast_downward/downward/fast-downward.py
FD=$(echo $FD) PY=fdenv/bin/python3 experiments/run_all.sh   # ~25 min, runs 4 configs in parallel
python3 experiments/parse_logs.py experiments/logs > table.md
```

Logs and plans: `experiments/logs/`.
