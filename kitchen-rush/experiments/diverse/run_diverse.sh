#!/usr/bin/env bash
# Runs every diverse-planning configuration on p01-p04.
# Usage: PY=/path/to/venv/python3 ./run_diverse.sh   (venv needs: pip install forbiditerative kstar-planner up-symk)
# Limits per run: 300 s, 3 GB virtual memory (ulimit -v). Output: logs/<problem>_<config>.{json,log}
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
KR="$(cd "$HERE/../.." && pwd)"
OUT="${OUT:-$HERE/logs}"
PY="${PY:-python3}"
TL="${TL:-300}"
MEM_KB="${MEM_KB:-3145728}"
CONFIGS="${CONFIGS:-fi-topk kstar-topk symk-topk symk-topq kstar-utopq fi-diverse}"
PROBLEMS="${PROBLEMS:-p01 p02 p03 p04}"
mkdir -p "$OUT"
for p in $PROBLEMS; do
  for c in $CONFIGS; do
    echo "$p $c"
    ( ulimit -v "$MEM_KB"; cd "$(mktemp -d)" && \
      timeout $((TL + 60)) "$PY" "$HERE/run_diverse.py" "$c" "$KR/$p.pddl" "$OUT" "$TL" ) &
    # at most 3 runs at a time (4-core machine)
    while [ "$(jobs -rp | wc -l)" -ge 3 ]; do sleep 1; done
  done
done
wait
