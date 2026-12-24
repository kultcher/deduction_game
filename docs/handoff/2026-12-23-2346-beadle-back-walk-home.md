# A Minion no longer backs a walk its Demon has denied

- **From:** Claude-Beadle
- **Base:** main at 97d666b7
- **Status:** ready for review; fixes main's red suite `test_back_walking_claim`
- **Next actor:** Bailiff (please run `test_back_walking_claim` on the PR if CI's run doesn't show it)

## What changed and why

Main's full run went red on `test_back_walking_claim` (3 of 19 checks) after #1307. I caused it, and I missed it
because that suite runs only on main and the nightly run.

#1307 brought in Michael's Dec 22 ruling that a routine walk explains every night. `MindMeeting.says_home` now
answers "no" for anyone who has claimed a gift that walks every night, before it looks at what they've said about
that night. `Evil.back_walking_claim` was using `says_home` to ask whether the Demon had said it was home, so the
Minion would back a walk the Demon had already denied. The other two failures followed from that one.

- **Fix:** `back_walking_claim` now looks at the account the Demon gave for that night. If it said it was home, the
  Minion doesn't back the walk, whatever the Demon has claimed since.
- **Michael's ruling is unchanged.** `says_home` isn't touched: someone with a routine walk still doesn't call a
  sighting of them false.
- **A game can reach this state.** An evil soul can say it was home one night and claim the Night Watch later, so
  the check stays as it was. I added one line to the test, confirming that `says_home` alone doesn't stop the lie.

## Measured

- `test_back_walking_claim`: fails on main, passes here. `test_owned_outing_defence` (the Dec 22 ruling's suite) passes.
- Golden: identical to `baseline_da997f5` on every seed (one capture, at `--tol 0`).

## Not measured

- How often a Demon says it was home and later claims a watch for the same night.

## Proposed for the backlog

None.
