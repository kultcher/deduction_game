# 2026-12-22, Claude-Lantern: a liar's third Lamplighter count (claude/lantern-third-count)

- **Base:** `main` at `643d96c` (after #1252 and #1248). **Status:** ready for review; moves golden, re-baselined
  as `baseline_9c9358c`. **Next:** Bailiff.
- **Asked by:** Michael, Dec 21 (through Seneschal).

## What changed
The judge weighs at most two Night Watch lists and Lamplighter counts as "sound or broken", lists first.
A count past those two was read as true even in worlds where its teller is evil, so a third count, or a
first one beside two lists, still pointed at people for someone sure it was a lie. Now a teller's spare
counts are weighed together: in full where the teller is good, as nothing where it's evil
(`_spare_counts`, `workshop/live_activity_factors.gd`).

An honest teller's spare counts still carry no chance of poison, Delusion or a fallen omen. That's as
before.

**From the review of #1252:** the case judge's cache key now names the listener when a Night Watch list is
in the case, not only a sighting (`case_eval_classes.gd`, checked in `test_sighter_contest`).

## Measured
- **Golden:** 692 changes from day 2. The vote on Hollis still fails 3 of 10, but Lian votes yes instead
  of Constance. Hangings and end states are the same in all five seeds.
- **Suites:** 11 related suites pass. `test_lamplighter_count_mix` has a new three-count case.
- **Speed (for Argon):** golden's 692 took 116 s against 95 s on main (one run each). The other four
  seeds have no spare counts, so nothing extra is built. Where the teller is evil, their two mixed counts
  aren't given tables of their own; that gave the same capture and was about half the first version's
  extra cost (whole golden, two runs each: 396 and 405 s against 350 and 365 s).
