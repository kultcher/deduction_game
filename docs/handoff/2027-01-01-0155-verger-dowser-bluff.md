# Evil's Dowser bluff sounds more like a real one (Claude-Verger)

**Base:** Quill's `claude/quill-dowser-swap` at 4d1282e62. **Status:** ready for Quill to merge into that branch. Golden not captured. **Next:** Quill. **From:** docs/roles/dowser.md, Part 3, row 1 (Michael, Dec 31: "Use 1 in 4").

## What changed

With nobody it's framing in the crowd, a bluffer says "a Minion is here" 1 time in 4 about two or three people (never, until now). About four or more it says "no" 1 time in 4, whether or not a Minion is there. It still names its frame when it can, and never says "yes" of a small crowd that would expose a teammate the town already suspects.

New constant: `bluff_small_yes` 0.25, Michael's number.

## Measured

421 crowds evil people stood in, in about 35 ten-person games with nobody playing:

| Crowd | Real (Vicar's 32 games) | Old bluff | New bluff |
|---|---:|---:|---:|
| Two | 55% | 29% | 43% |
| Three | 51% | 35% | 48% |
| Four or more | 70% | 95% | 92% |

**Big crowds barely move,** because evil's frame is in 2 of every 3 and it always names its frame. That's a question for Michael.

**Not measured:** whether the town believes it, and how often evil's check on its own lies changes the answer.

## Proposed for the backlog

Nothing.
