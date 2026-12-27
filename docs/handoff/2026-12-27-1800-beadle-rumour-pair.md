# The Storyteller chooses whom a rumour names beside the real holder (Claude-Beadle)

- **From:** Claude-Beadle, branch `claude/beadle-rumour-pair`
- **Base:** main `499aeb47`
- **Status:** open, golden re-baselined as `baseline_24c575e` (two captures, identical); one suite still failing (below); waits for Michael's go-ahead
- **Next actor:** Michael, then Claude-Beadle for that suite, then Bailiff

## Why
Michael, Dec 26. A true rumour names a burden's real holder and one other person. That other person was drawn at random, so the Storyteller had no say in who. Michael wanted it to choose, but
wanted the other name to be evil no more often than it already was ("maybe 1/3 or 2/5"), or a rumour would say too much about both people.

## What changed
- **The Storyteller chooses who the other name is,** by its lean. An even draw still decides first whether that's someone evil or someone good, so how often it's evil is unchanged.
  - Leaning evil, and the name is to be evil: whoever could best use a claim of that burden. For Unrequited, one who walks at night with no walking bluff. For Marked, the Demon. For Delusional, one bluffing a
    gift that gives readings. For Ill-Omened, any of them.
  - Leaning evil, and the name is to be good: not whoever evil is framing, because the rumour speaks for them too.
  - Leaning good: the other way round.
- **Evil isn't put off by its own rumour.** Evil claims a burden less often once someone has claimed Rumormonger. That no longer applies to someone the town has heard named by a rumour of that same burden: the rumour
  backs their bluff.

No new constants.

## Small calls made on Michael's behalf
- What counts as "could best use it" for each burden, as listed above.
- A made-up or broken rumour is unchanged: this is only for true ones.

## Measured
- **Who gets named** (121 deals of each size with a Rumormonger): the other name changes in 69 seven-person deals and 92 ten-person deals. It's evil exactly as often as before.
- **Games with nobody playing** (40 pairs of each size, the same deal with and without the change; played on main at `f9019f5f`, before the last merge):

| | Good wins without → with | Winner changed | Good hanged, all games |
|---|---|---|---|
| Seven people | 10 → 9 of 40 | 3 to evil, 2 to good | 39 → 38 |
| Ten people | 21 → 21 of 40 | 6 to evil, 6 to good | 39 → 40 |

  There's no sign it moves the balance, but 40 pairs would miss a shift of several points.
- **A bluff backed by a rumour is very rare.** In the 50 of those games where the pair changed, evil made 35 Burden claims, and none was the burden a rumour had put on that person.
- When the same person is chosen, a later Storyteller choice in that game can still differ, because the new choice comes first in its order of draws. That's true of any choice added to the Storyteller.
- `test_rumour_pair` is new, and on the fast list (about 12 s).
- **Golden moves in two of five seeds,** 54875 and 98933, where the Rumormonger hears a different name. `docs/golden_baseline.md` has each game.
- 78 related suites pass on the merged code. `test_agency_s9_faded` needed a second run with a longer limit: it takes over 10 minutes.
- **`test_gainsayer_judge` needed a different person for its excuses.** In its town the rumour now names the very person it has claim to be Ill-Omened, and a real rumour rightly backs that claim. It now picks
  someone no rumour the listener has heard names. It passes with and without this change.
- **Two more suites needed their setup or check changed (CI on `ac60fb69`).** Both find a town by search, and that town now plays differently. Both pass with and without this change.
  - `test_evil_keeps_word`: the Minion it tests was under heavy suspicion there, so it rightly plays safe. The town's suspicion of it is now cleared first, as another part of the suite already did.
  - `test_sighting_false_share`: the listener already distrusted the liar (5%), so trust couldn't fall by the 5 points asked. It now has to fall by at least a tenth of what there was.
- **The 128 suites main runs and a PR doesn't** were run too. Four needed changing, for the same reason: each finds a town by search, and that town now plays differently. All pass with this change; the first three
  were also checked without it, and pass.
  - `test_back_walking_claim`: the neighbour it picks hasn't already said they were home, and is on even terms with the Minion.
  - `test_dead_invention`: it needs a gift evil isn't bluffing, and one whose reading names people; the listener is on even terms with the teller.
  - `test_relay_contest`: it looks for a dead reading evil has an answer to by its own rules, instead of repeating part of them.
  - `test_agency_s3_insight`: the tolerance goes from 0.01 to 0.02. Suspicion stops at zero, so a sharper listener with more reason to clear the target starts lower than it shows (Lantern).

## Known failing
- **`test_night_sighting_rebuttal` fails on this branch** (2 of 96 checks) and would fail on main. The evil person it picks is now a Demon bluffing the Medium, who has other answers to being seen out: the gift, then a
  Changeling. The rule it checks still works in the ten-person town. Three tries at the setup didn't settle it, so it's reported to Michael through Seneschal, with a fix proposed.
- `test_coroner_judge` and `test_why_lost` already fail on main (Lantern has them).

## Not measured
Games with a person playing. The earlier ones with a stand-in player used a player far better than a person, so they aren't quoted.

## Proposed for the backlog
Nothing.
