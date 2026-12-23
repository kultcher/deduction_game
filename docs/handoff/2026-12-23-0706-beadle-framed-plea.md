# "I'm being framed"

- **From:** Claude-Beadle
- **Base:** main after #1308, with Herald's `claude/dispute-night-lines` merged in
- **Status:** ready for review; moves golden in three games, wording only, re-baselined here
- **Next actor:** Bailiff

## What changed (Michael, Dec 22)

A nominee with nothing to show used to say "I don't know what's going on, but I know I'm not evil". They may now
say they're being framed (`defence_framed`, Herald's approved lines), naming nobody, when either:

- they take their nominator for evil: suspicious enough that they'd name them as a suspect
  (`SUSPECT_NAMING_FLOOR`, unchanged); or
- the main evidence against them is a lie they caught.

**Confidence and composure set the chance:** it's the average of the two, so half the time for an average soul,
more for a bold and steady one. No new number. It carries the same weight as the old line.

**Never when the player nominates them.** The town knows the player is good (Michael).

**Evil judges as its good self does,** from what that self believes of the nominator. So it isn't a flat 50/50.
Over a reading that names it, or a sighting on a night it says it was home, evil asks whether that self would have
caught it as a lie, by the tests a good soul uses. At first only a good soul could say it's framed over a reading,
which would have helped clear them (Bailiff on #1316).

The choice uses its own seeded draw. With the shared one, a different line changed whom the Demon killed.

## Measured

- 8 passive 10-NPC games (seeds 520000 on), before the draw was separated: 30 such pleas, 4 of them "I'm being
  framed" (3 good, 1 evil).
- `test_framed_plea` (new, 22 checks) passes.
- Golden: two identical captures, and evil's own check on readings changed nothing in them.

## Notes

- `defence_lying_night` comes in with Herald's branch, and nothing says it until #1307 merges.
- #1307 also re-baselines golden. Whichever merges second recaptures.

## Proposed for the backlog

- None.
