# 2026-12-22, Claude-Lantern: a liar's third Lamplighter count (claude/lantern-third-count)

- **Base:** `main` after #1261, with #1262 (`7ec6163`) merged in; lands after it. **Status:** ready,
  waiting on Michael about the slowdown; moves golden, re-baselined as `baseline_fb68b30`. **Next:** Michael,
  then Bailiff.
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
- **Speed (for Argon):** golden's 692 is about 10% slower: 106.9, 106.3 and 111.6 s on main at `643d96c`,
  118.8, 124.9 and 115.2 s here, nothing else running. The judge answers as many movement questions
  (498 and 493), but 184 have spare counts and need more tables (2,070 in all, from 1,437). The other four
  seeds have none and pay nothing. There's no cap on how many tellers can have spare counts.
  **Measure any speed change wholly before this PR (`baseline_1fa8d67`) or wholly after it
  (`baseline_fb68b30`), not across it.** The times above were taken before #1262.

## Review
A Night Watch list under a fallen omen could push a liar's count out of the mix without its being taken as
spare; it's now spare. The kernel no longer scores a spare group's other branch where the teller is good.

## Seen, not fixed
A count a Medium passes on from a dead Lamplighter is judged by the dead soul, not the Medium. Older than
this PR. The sighting contests already use the relayer.
