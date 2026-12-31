# Kitchen Nightmares: Planning Edition (beat the planner)

Each LLM got `domain.pddl` and our problem file and had to write the plan itself, without code. One run per prompt. ChatGPT and Gemini: 30 Dec 2026, web apps, not signed in, automatic model. Claude: Sonnet 5.6, answers pasted 31 Dec 2026. Every plan was checked with `check_plan.py`.

| Problem | Our planners' best | ChatGPT | Gemini | Claude Sonnet 5.6 |
|---|---|---|---|---|
| p01 | 21 (optimal) | 21, valid | 21, valid | 21, valid |
| p03 | 47 (optimal) | 50, valid | 47, valid | 47, valid (*) |
| p04 | 96 (not proven optimal) | **90, valid** | illegal at step 29 of 92 | **90, valid** |

(*) Claude's p03 answer starts with a separate two-line code block, a false start that is not legal, followed by the full plan in a second block. We judged the second block. Read as one plan, the answer would be illegal at its first step.

**Extra run:** Claude Opus 5.6 also got p04 (31 Dec 2026) and gave a valid plan of 90 steps. An earlier Opus answer was incomplete: it stops mid-line at step 70 (all 69 complete steps are legal). We don't know why it stopped, and we did not count it. The valid plan is a separate answer, not the rest of that one.

p04, everyone: ChatGPT 90, Claude Sonnet 5.6 90, Claude Opus 5.6 90, ForbidIterative 96, GBFS h_add 99, LAMA 101, GBFS h_FF 105.
LAMA (`seq-sat-lama-2011`, limits 300 s and 3 GB) ran out of memory; 101 is the best plan it had found.

## Gemini's mistakes on p04

Step 29 is the first illegal step. To find the others, we pretended each illegal step worked and went on.

| Step | Action | What is wrong |
|---|---|---|
| 29 | `(fetch-ingredients simone curry pantry)` | Simone is still at stove-a |
| 77 | `(move simone prep2 stove-a)` | prep2 and stove-a are not connected |
| 85 | `(serve akshata steak plate6 pass)` | Akshata is still at the sink |
| 89 | `(move akshata sink stove-a)` | the sink and stove-a are not connected |

All four are about where a chef is or can walk. None is about burners or plates. Adding the 5 missing moves gives a valid plan of 97 steps.

## What we can say

- LLMs can write good plans, and on p04 three of the four models beat every planner run we did.
- Their answers do not show whether a plan is valid or the shortest: Gemini's p04 looks fine until it is checked, and only A* shows that 47 is optimal for p03.
- One run per prompt is too little to rank the LLMs.
