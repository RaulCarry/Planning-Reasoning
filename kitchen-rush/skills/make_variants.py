#!/usr/bin/env python3
"""Write the two comparison versions of the chef-personality model.
Usage: python3 make_variants.py OUTDIR
  OUTDIR/no-handover/  personalities, but without the hand-over action
  OUTDIR/equal/        with hand-over, but every chef pays 2 for skilled work (control)"""
import re, sys
from pathlib import Path

here, out = Path(__file__).parent, Path(sys.argv[1])
domain = (here / "domain.pddl").read_text()
start = domain.index("  ;; give a dish to another chef")
end = domain.index("  ;; put the dish on a free burner")
for name, dom in [("no-handover", domain[:start] + domain[end:]), ("equal", domain)]:
    (out / name).mkdir(parents=True, exist_ok=True)
    (out / name / "domain.pddl").write_text(dom)
    for p in sorted(here.glob("p0*.pddl")):
        t = p.read_text()
        if name == "equal":
            t = re.sub(r"(-cost \w+\)) \d", r"\1 2", t)
        (out / name / p.name).write_text(t)
