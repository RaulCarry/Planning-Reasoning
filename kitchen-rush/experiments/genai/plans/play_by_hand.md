# Beat the planner by hand (p01)

Christian starts at the pass and Simone in the pantry, both with empty hands. Serve the pasta and the soup in as few steps as you can. The planner needs 21.

**Kitchen:** pantry – prep-counter – stove – pass (you walk one area at a time)

**At the start**
- The pasta and soup ingredients are in the pantry. The soup needs prep, the pasta does not.
- There is one burner (`burner1`, at the stove), and it is free.
- Two clean plates, `plate1` and `plate2`, are at the pass.

**Rules**
- Every action is one step. Only one chef acts at a time.
- A chef holds one thing at a time: ingredients or a plate.
- A dish keeps the burner until somebody puts it on a plate.
- You don't have to wait for a dish to cook.

**What you can write** (swap in your own names; these lines only show the format)

| Action | Where the chef must be |
|---|---|
| `(move simone stove pass)` | in the first area; goes to the second |
| `(fetch-ingredients simone soup pantry)` | pantry |
| `(prep simone soup prep-counter)` | prep-counter, carrying the ingredients |
| `(start-cooking simone soup burner1 stove)` | stove, carrying the prepped ingredients |
| `(take-plate simone plate1 pass)` | pass, with empty hands |
| `(plate-dish simone soup plate1 burner1 stove)` | stove, carrying a clean plate |
| `(serve simone soup plate1 pass)` | pass, carrying the plated dish |

Write one action per line and don't look at the planner's plan first.
