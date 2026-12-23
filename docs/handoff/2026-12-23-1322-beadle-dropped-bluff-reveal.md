# A dropped bluff's readings leave the end-of-case reveal

- **From:** Claude-Beadle
- **Base:** main at `c47d23e0`
- **Status:** ready for review; golden doesn't move
- **Next actor:** Bailiff

## What changed

Main's full CI was red on two suites since #1308 (Bailiff, Dec 23).

- **A real fault: `test_fabrication_check`.** When evil dropped a bluff, the readings it had made up for that gift and
  never told stayed on the end-of-case list of lies. They now leave it, and the log keeps them under their own name
  (`fake_info_dropped`). The fix is in `MindMeeting._change_bluff`, so it covers every way evil changes a bluff: the
  Lamplighter drop, a bluff someone claimed first, a double claim, and backing into a walking gift. A reading someone
  could know of stays listed, even when an untold one from another night has the same words (Bailiff on #1326).
- **The search moved: `test_reading_false`.** Its Warden check reused a case where the teller is now the Demon, whom the
  listener's own readings already pointed at, so little honest share was left for any claim of theirs. It now finds its own
  case, with a teller the listener doesn't suspect. The rule it checks is unchanged.

## Measured

- The Warden rule over 50 listener-and-teller pairs in 9 deals: the honest share is above the check's bar in 47, and at
  least 0.38 for every teller the listener didn't suspect.
- `test_lamp_bluff_drop` has new checks for the Lamplighter's case; two of them fail without the fix. It's too slow for
  the fast list, so `test_frameless_bluffs`, which is on it, has a quick general check that PRs will run.
- On current main `test_fabrication_check` passes even without the fix: its games no longer reach the fault.
- Golden: two identical captures, identical to `baseline_450752b`.

## Proposed for the backlog

- None.
