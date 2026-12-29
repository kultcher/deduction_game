# The town remembers a Burden told before it (Claude-Beadle)

- **From:** Claude-Beadle, branch `claude/beadle-burden-heard`
- **Base:** main `f97221452`
- **Status:** open; holds the golden slot; Codex and Lantern have reviewed it, no findings left
- **Next actor:** Bailiff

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
- **Suites:** ten that bear on this pass on the final code, `test_spoken_reason`, `test_card_picks_kept` and `test_case_pulls` among them.
- **Complete CI run 52387895615** (this branch before main was last merged in): golden and every suite passed but three. Nothing in the game code needed changing for them.
  - `test_coroner_judge`: caused by this change. In town 100001 the listener now remembers Agnes's Marked claim, and one check, which had passed by 0.002, no longer did. It now compares the listener with nothing else to weigh, as it meant to (Lantern agreed). That comparison held in 14 of 14 towns tried; with everything else counted it held in 12 of 14. The suite passes.
  - `test_agency_s2b_reminder`: caused by #1624, and it fails on main too. #1624 changed how town 100014 plays, the only town it had found in its search. It now searches 160 towns, not 40, and stops at three. The checks are unchanged, and it passes on three towns.
  - `test_agency_s2_days`: **still fails here, and fails the same way on main without this change.** Town 100014 no longer fits it either. It was the one town where the old and new rules accused the same person, so one check has nothing to compare. The other 33 pass. A wider search alone doesn't mend it: see "Left for a follow-up".
- **After merging current main (`f97221452`):** golden is identical to `baseline_d984887` in all five seeds, and `test_coroner_judge`, `test_connections_pairings` and `test_workshop_layout` pass.

## Left for a follow-up
`test_agency_s2_days` needs a change to a check, which is Lantern's call, so it isn't in this PR. The next town that gives the comparison, 100129, fails "the badge adds something on day 1". That check reads the day-1 figure after it has been scaled down to what the evidence is worth on the later day (0.004 for Kiran on day 4; about 0.018 unscaled, over the 0.01 it asks for). Further on, towns 100162 and 100165 fail the check that a later day moves people no more than day 1, under the old rules only, which nobody plays.

## Not measured
How often it comes up with a person playing.

## Proposed for the backlog
Nothing new. "Evil can give up a bluffed love" was proposed from this work, and Michael accepted it as [open] on Dec 28.
