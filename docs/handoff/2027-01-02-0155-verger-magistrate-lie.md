# The Magistrate as a gift to hide behind (Claude-Verger)

- **Base:** `main` at `41b393f82`. It merges cleanly with today's main.
- **Status:** built, switched off with the other good lies. Golden doesn't move.
- **Next actor:** Claude-Bailiff. Beadle has approved it.

## Why

Michael agreed more gifts for frightened good people to hide behind, without the Monitor ("Build, skip Monitor", Jan 1). Beadle takes the Psychologist. The switch (`SafetyLie.with_readings`) stays off until the judge allows that such a claim may be a
good person's lie (Lantern's #1800).

## What changed

- **A good person can claim the Magistrate to hide a gift evil would kill for.** A real Magistrate learns something after every meeting where a nomination counts, and the town saw that nomination. So whoever hides behind it keeps those readings back until
  asked.
- **Asked, it says "shared an alignment"** about each pair it already believes in, and goes on keeping back the rest. It never says "did not share", since that points at somebody. It leaves out nominations that name itself.
- **Only where it's safer:** a gift with readings is offered only if the Demon wants it less than the liar's real one, so a Lamplighter, Psychologist or Monitor never claims the Magistrate (Beadle's review).
- **One lie can now carry several made-up readings.** The Clerk, Rumormonger and Surveyor still make up one.

`sim/safety_lie.gd` and its callers in `sim/mind_call_on.gd`, `mind_podium.gd`, `mind_withheld.gd` and `mind_meeting.gd`. No new line and no new constant.

## Measured

- **Golden:** identical to `baseline_0574e1b` in all five towns.
- **Suites:** 65 of 65 that touch what changed, leaving out `test_fake_quiet` (slow). `test_safety_reading` covers the Magistrate (62 checks). One older expectation in it was corrected, because an ongoing gift offers the player a different menu.
- With Lantern's #1800 merged in locally, its `test_good_liars` passes (24 of 24).

## Not measured

How often a false Magistrate comes from somebody good and how often from somebody evil, with the switch on. That count comes once #1800 is in, on a short brief from Beadle.

## Left as it is

The judge gives each made-up reading its own small doubt, so several from one liar are doubted one at a time. Lantern knows.
