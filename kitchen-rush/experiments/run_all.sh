#!/usr/bin/env bash
# Runs every Kitchen Rush problem with several Fast Downward configurations.
# Usage: FD=/path/to/fast-downward.py ./run_all.sh   (needs: pip install up-fast-downward)
# Limits per run: 300 s search time, 3 GB memory. Logs go to logs/<problem>_<config>.log
set -u
DIR="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${OUT:-$(cd "$(dirname "$0")" && pwd)/logs}"
FD="${FD:-fast-downward.py}"
PY="${PY:-python3}"
mkdir -p "$OUT"
declare -A CONF=(
  [astar-blind]="--search astar(blind())"
  [astar-hmax]="--search astar(hmax())"
  [gbfs-ff]="--evaluator h=ff() --search lazy_greedy([h],preferred=[h])"
  [gbfs-add]="--evaluator h=add() --search eager_greedy([h],preferred=[h])"
)
for p in p01 p02 p03 p04; do
  for c in "${!CONF[@]}"; do
    echo "$p $c"
    # shellcheck disable=SC2086
    "$PY" "$FD" --search-time-limit 300s --search-memory-limit 3G \
      --plan-file "$OUT/${p}_${c}.plan" --sas-file "$OUT/${p}_${c}.sas" \
      "$DIR/domain.pddl" "$DIR/$p.pddl" ${CONF[$c]} > "$OUT/${p}_${c}.log" 2>&1 &
  done
  wait
done
rm -f "$OUT"/*.sas
