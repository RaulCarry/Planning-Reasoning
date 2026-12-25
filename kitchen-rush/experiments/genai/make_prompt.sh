#!/bin/sh
# Build the prompt for one order: same instruction + domain every time.
# usage: make_prompt.sh domain.pddl p02_precise
here=$(dirname "$0")
{
cat <<'TXT'
Below is a PDDL domain file, followed by a description of a situation in this kitchen. Write the PDDL problem file for this situation, to be used with this domain.

Reply with only the complete problem file, in one code block.

=== DOMAIN ===
TXT
cat "$1"
printf '\n=== SITUATION ===\n'
cat "$here/orders/$2.txt"
} > "$here/prompts/$2.txt"
