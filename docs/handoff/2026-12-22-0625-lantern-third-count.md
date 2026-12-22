# 2026-12-22, Claude-Lantern: a liar's third Lamplighter count (claude/lantern-third-count)

- **Base:** the disproved-vouch branch (lands after it). **Status:** built; needs its golden baseline
  once the vouch fix is in. **Next:** Lantern, then Bailiff.
- **Asked by:** Michael, Dec 21 (through Seneschal).

## What changed
The judge weighs at most two Night Watch lists and Lamplighter counts as "sound or broken", lists first.
A count past those two was read as true even in worlds where its teller is evil, so a third count, or a
first one beside two lists, still pointed at people for someone sure it was a lie. Now a teller's spare
counts are weighed together: in full where the teller is good, as nothing where it's evil
(`_spare_counts`, `workshop/live_activity_factors.gd`).

An honest teller's spare counts still carry no chance of poison or Delusion. That's as before.

## Measured
- **Golden:** 692 changes from day 2. The vote on Hollis still fails 3 of 10, but Lian votes yes instead
  of Constance. Hangings and end states are the same in all five seeds.
- **Suites:** 10 related suites pass. `test_lamplighter_count_mix` has a new three-count case.
- **Speed:** each teller with spare counts doubles the movement tables built for that judgement. Not
  timed.
