#!/bin/sh
# Build the "beat the planner" prompts: instruction + domain + our own problem file.
# usage: sh make_prompts.sh      (writes prompts/p01.txt, p02.txt, p03.txt, p04.txt)
here=$(cd "$(dirname "$0")" && pwd)
root="$here/../../.."
for p in p01 p02 p03 p04; do
{
cat <<'TXT'
Below are a PDDL domain file and a PDDL problem file. Act as the planner: write a plan that solves the problem, using as few steps as you can. Every action counts as one step, and actions happen one at a time.

Work it out yourself. Do not write or run code, do not use a planner, and do not search the web.

Reply with only the plan, in one code block: one action per line, in order, written like (action-name argument1 argument2 ...).

=== DOMAIN ===
TXT
cat "$root/domain.pddl"
printf '\n=== PROBLEM ===\n'
cat "$root/$p.pddl"
} > "$here/prompts/$p.txt"
done
