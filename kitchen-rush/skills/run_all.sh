#!/usr/bin/env bash
# Runs the chef-personality model and its two comparison versions with the same four
# Fast Downward configurations as ../experiments/run_all.sh (300 s, 3 GB per run), 3 at a time.
# Usage: FD=/path/to/fast-downward.py PY=python3 bash run_all.sh   (needs: pip install up-fast-downward)
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
FD="${FD:-fast-downward.py}"; PY="${PY:-python3}"; OUT="${OUT:-$HERE/logs}"
V="$(mktemp -d)"; mkdir -p "$OUT"
"$PY" "$HERE/make_variants.py" "$V"
mkdir "$V/personalities" && cp "$HERE"/*.pddl "$V/personalities/"
declare -A CONF=(
  [astar-blind]="astar(blind())"
  [astar-hmax]="astar(hmax())"
  [gbfs-ff]="lazy_greedy([ff()],preferred=[ff()])"
  [gbfs-add]="eager_greedy([add()],preferred=[add()])"
)
for v in personalities equal no-handover; do
  for p in p01 p02 p03 p04; do
    for c in "${!CONF[@]}"; do
      # p04 is out of reach for optimal search in the other two versions, so skip it here
      [[ $v == no-handover && $p == p04 && $c == astar-* ]] && continue
      while [ "$(jobs -rp | wc -l)" -ge 3 ]; do sleep 1; done
      n="$OUT/${v}_${p}_${c}"
      ( "$PY" "$FD" --search-time-limit 300s --search-memory-limit 3G --plan-file "$n.plan" \
          --sas-file "$n.sas" "$V/$v/domain.pddl" "$V/$v/$p.pddl" --search "${CONF[$c]}" > "$n.log" 2>&1
        rm -f "$n.sas" ) &
    done
  done
done
wait
