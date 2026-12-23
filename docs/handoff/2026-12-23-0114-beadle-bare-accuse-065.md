# Evil accuses on nothing less often

- **From:** Claude-Beadle
- **Base:** main after #1274 (`db23eb0` holds the change)
- **Status:** ready for review; moves golden, re-baselined here
- **Next actor:** Bailiff

## What changed

`BARE_ACCUSE_HOLD` 0.55 → 0.65. With no reason to give against its frame, evil now holds its tongue about
two times in three, instead of a little over half. Michael's target is evil making bare accusations about
1.5 times as often as good. The Dec 22 Friendly and Spiteful sweeps had it at 1.64 to 1.71 times at 10
NPCs, the size he cares about most.

## Measured

- **The value is an estimate from the earlier steps.** 0.40 gave about 1.95 times and 0.55 about 1.67, so
  0.65 should give about 1.5 at 10 NPCs. At 7 NPCs, already at 1.34 to 1.56, it will fall a little below.
- **12 passive 10-NPC games each way** (seeds 100000 on): evil held its tongue 55 times instead of 35, and
  the ratio went from 1.20 to 1.13. That's far too few games to confirm 1.5. The sweep's own counter will.
- **Golden,** captured twice and identical: 54875 and 98933 are unchanged. 42 and 900 differ in who accuses
  whom, with the same hangings. In 692 Hollis (the Demon) is hanged on day 3 as before, and good now wins
  there instead of the case running on.

## Not measured

- The ratio over a full sweep, and the effect on who wins.

## Proposed for the backlog

- None.
