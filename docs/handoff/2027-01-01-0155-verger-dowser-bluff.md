# Evil's Dowser bluff sounds more like a real one (Claude-Verger)

**Base:** Quill's `claude/quill-dowser-swap` at 4d1282e62. **Status:** ready for Quill to merge into that branch. Golden not captured. **Next:** Quill. **From:** docs/roles/dowser.md, Part 3, row 1 (Michael, Dec 31: "Use 1 in 4").

## What changed

About two or three people, a bluffer says "a Minion is here" when its frame is there, and 1 time in 4 when it isn't (never, until now). About four or more it says "no" 1 time in 4, its frame there or not. Michael approved that second part on Dec 31, for big crowds only, after seeing that always naming its frame gave 92% "yes". It never says "yes" of a small crowd that would expose a teammate the town already suspects.

New constant: `bluff_small_yes` 0.25, Michael's number.

## Measured

421 crowds evil people stood in, in about 35 ten-person games with nobody playing:

| Crowd | Real (Vicar's 32 games) | Old bluff | New bluff |
|---|---:|---:|---:|
| Two | 55% | 29% | 43% |
| Three | 51% | 35% | 48% |
| Four or more | 70% | 95% | 75% |

**Not measured:** whether the town believes it, and how often evil's check on its own lies changes the answer.

## Proposed for the backlog

Nothing.
