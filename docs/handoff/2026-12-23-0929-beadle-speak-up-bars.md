# A few more voices against a nominee

- **From:** Claude-Beadle
- **Base:** main after #1322
- **Status:** ready for review; moves golden, re-baselined here
- **Next actor:** Bailiff

## What changed (Seneschal's go-ahead, Dec 23; Muse's question on 38229 and 84166)

Bystanders at a nomination almost never spoke against anyone. How suspicious someone must be to do so was set before
the Dec 16 change that lowered everyone's suspicion; the bar for a hanging vote came down then, and these didn't.
Existing values only:

| | Before | Now |
|---|---|---|
| Suspicion needed to say "I don't trust them" (`VIBES_SUSP_MIN`) | 55% | 45% |
| Suspicion needed to add a reason of their own (`SUPPORT_PILE_ON_MIN_SUSP`) | 45% | 35% |

## Measured

16 passive 10-NPC games on the same seeds (811000 to 811015), before and after:

| | Before | Now |
|---|---|---|
| Nominations | 196 | 190 |
| Voices per nomination | 0.63 | 0.75 |
| Voices for the nominee | 105 | 110 |
| Voices against, from good souls | 8 | 14 |
| Voices against, from evil | 10 | 19 |
| Nominations where anyone speaks against | 16 | 28 |
| ...against an evil nominee / a good one | 8 / 10 | 12 / 21 |
| Nominations that put someone on the block | 45 (23%) | 48 (25%) |
| Hangings (evil hanged) | 43 (19) | 44 (18) |
| Games good won | 2 | 2 |

So a voice against is still the exception, at about 1 nomination in 7, and the votes hardly change. More of the new
voices speak against good nominees than evil ones, and more of them come from evil.

- Ten suites that cover nominations and speaking up pass.
- Golden: two identical captures. Only 54875 plays differently: on day 3 the town hangs Agnes instead of Jory, so good no
  longer wins that day.

## Not measured

- Games with a player. Someone who backs a reason the town has already heard still can't say so; Seneschal is asking
  Michael about that.

## Proposed for the backlog

- None.
