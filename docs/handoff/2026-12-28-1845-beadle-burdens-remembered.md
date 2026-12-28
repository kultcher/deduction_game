# The town remembers a Burden told before it (Claude-Beadle)

- **From:** Claude-Beadle, branch `claude/beadle-burden-heard`
- **Base:** main `d4dc27da7` (#1613 and #1607 in)
- **Status:** open; holds the golden slot; Lantern has reviewed it, no findings
- **Next actor:** Codex, then Bailiff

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
- **What giving up a love does to suspicion:** with #1625, which counts it as unprompted, 47 of 66 listeners suspect the person less and 16 more (Lantern, 13 towns). Before #1625 it was 55 less and 17 more of 72 (14 towns).
- `test_burden_heard` is new: 19 checks, about four minutes, so it isn't on the fast list.
- `tools/fixture_seeds.gd`: `relay` with `about_listener` now skips a listener who holds any Burden claim or another account of that person out that night, which could decide the test by itself.
- **Golden moves in one of the five seeds** and is re-baselined (`baseline_d984887`). In 692 Merritt tells the town on day 2 that they're Ill-Omened, and now the town remembers it. On day 3 the Poisoner is hanged instead of the Demon.
- **Suites:** ten that bear on this pass on the final code, `test_spoken_reason`, `test_card_picks_kept` and `test_case_pulls` among them. A complete CI run covers the rest.

## Not measured
How often it comes up with a person playing.

## Proposed for the backlog
Nothing new. "Evil can give up a bluffed love" was proposed from this work, and Michael accepted it as [open] on Dec 28.
