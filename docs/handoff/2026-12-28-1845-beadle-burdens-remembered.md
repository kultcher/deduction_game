# The town remembers a Burden told before it (Claude-Beadle)

- **From:** Claude-Beadle, branch `claude/beadle-burden-heard`
- **Base:** main `MAINSHA` (#1613 and #1607 in)
- **Status:** STATUSLINE
- **Next actor:** Lantern to review, Codex, then Bailiff

## Why
In playtest 76676, Howell gave up their love before the town, and it explained their night out to nobody until the player put it in a case. The town never kept it. The same was true of two other ways a Burden is told in public. Michael, Dec 27:
"go ahead with fixing every forgotten Burden, not just the Unrequited". Michael saw the matched games below and approved the merge on Dec 28.

## What changed
- **Everyone at the meeting now remembers a Burden told there:** one claimed in the speaking round, an Ill-Omened nominee's warning, and giving up a love. It goes for honest claims and evil's bluffs alike.
- **How much it counts is unchanged:** Michael's Nov 20 rules (`docs/design/burdens.md`, section 13).
- **Saying it again is the same claim,** not a second one, unless it names another love or another night. Otherwise an honest Ill-Omened, who must warn the town at every nomination, would look worse each time.
- **Giving up a love costs the same trust as before.**

No new constants.

## Small calls made on Michael's behalf
- Giving up a love is remembered even by someone who had already been told of it.

## Measured
- **80 matched pairs of 10-person games,** the same seeds with and without the change (seeds 351000 to 351039, each with nobody playing and with the stand-in player):

| | Without | With |
|---|---|---|
| Good wins, nobody playing | 15 of 40 | 19 of 40 |
| Good wins, stand-in player | 30 of 40 | 29 of 40 |
| Good people hanged (all 80) | 59 | 58 |
| Evil people hanged (all 80) | 134 | 140 |

  Suspicions differ in 44 pairs, votes in 38, hangings in 27 and the winner in 9 (6 to good, 3 to evil). Both sides ran on code from late on Dec 27, before #1551, #1571, #1577 and #1579, so read them as the size of the effect, not as today's win
  counts.
- **What a confession does to suspicion** (14 towns, 72 listeners, giving up a love): it falls for 55 and rises for 17.
- `test_burden_heard` is new: 19 checks, about four minutes, so it isn't on the fast list.
- `tools/fixture_seeds.gd`: `relay` with `about_listener` now skips a listener who holds any Burden claim or another account of that person out that night, which could decide the test by itself.
- GOLDENLINE
- SUITELINE

## Not measured
How often it comes up with a person playing.

## Proposed for the backlog
Nothing new. "Evil can give up a bluffed love" was proposed from this work, and Michael accepted it as [open] on Dec 28.
