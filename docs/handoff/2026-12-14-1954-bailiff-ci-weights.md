# 2026-12-14, Claude-Bailiff: CI suite weights refresh, the test overhaul's final audit (claude/nice-mayer-naok85)

**Base:** 38d0696 (main after #1025). **Status:** PR open; changes only `tools/ci_suite_times.txt`.
**Next actor:** Bailiff merges when CI and Codex are green (no game code, golden can't move).

## What changed and why

Michael (Dec 14, via Seneschal, at Astra's request) asked for the overhaul's final CI audit under
RFC §5.3 and review item F11. The weights file still carried the Nov 30 nightly's times, from
before the conversions, so the full run's longest-first deal was working from the wrong numbers.
The picker predicted 36.8 min on every shard, and the Dec 14 nightly's shards took 40, 29, 25 and
22 min.

The refresh follows F11: each suite's median of its newest five samples from successful nightly
runs and manual dispatches (no main push runs, no cancelled runs), counting a run only if the
suite's file is unchanged since that run's commit, so a converted suite takes only its new
times. The file header lists the five runs. All 395 discovered suites now have a weight; 67 had
none and counted as 15 s (test_delayed_demon_credit, for one, takes about 400 s).

## What I measured

Three manual full runs on main at 38d0696 (49350293868, 49360410635, 49368753745), plus the
earlier nightly runs for comparison. All passed.

**The deal on those three runs' actual times, old weights against new:**

| Weights | Predicted per shard | Slowest shard (three runs) | Slowest over the mean |
|---|---|---|---|
| Old (Nov 30) | 36.8 min | 44.5, 35.7, 40.5 min | 24%, 17%, 31% |
| New | 32.3 min | 39.5, 31.5, 31.6 min | 10%, 3%, 2% |

This back-test is in-sample (the medians come from these runs), so the PR also carries a
dispatch of the full run on this branch, out of sample; its result is in the PR thread.

**Runner noise:** the three runs were on the same commit, and their total suite time was 144,
122 and 129 min. One run's numbers move about 15% on runner speed alone, which is why the weights
are medians.

**Rows that moved more than 2×** (F11):

| Suite | Old s | New s | Why |
|---|---|---|---|
| test_own_gift_doubt | 704.9 | 4.3 | Converted (#1025) |
| test_self_sighting | 215.7 | 4.1 | Converted (#1008) |
| test_withheld_asks | 212.2 | 3.8 | Converted (#1020) |
| test_connections_pairings | 228.4 | 17.4 | Converted (#1023) |
| test_seeding | 94.7 | 5.8 | Converted (#1013) |
| test_relay_bluff_games | 321.5 | 84.7 | Not converted. It was 64–138 s in every December run, so the Nov 30 sample was the outlier. |
| test_poison_self_doubt | 284.2 | 105.9 | Not converted. It was 82–141 s in every December run (fixture change after #804). |
| test_own_night_knowledge | 251.8 | 63.0 | Its fixture was rebuilt at a real deal's meeting around Dec 12. It ran 245–383 s before and 48–74 s since. |
| test_guess_tell | 68.3 | 163.7 | Suite and game both changed (#990, #966's seed fix). It was 57–80 s through Dec 11, then 121–222 s from Dec 13. |
| test_meeting_m2b | 31.4 | 144.0 | Same step: 29–47 s through Dec 11, then 107–207 s from Dec 13 (its fixture search was widened after main moved, CI on #928). |
| test_reading_trust | 43.1 | 105.1 | The game got slower under an unchanged fixture: 47–69 s through Dec 11, 79–107 s from Dec 13. |
| test_connections | 36.1 | 88.0 | Spared suspicion's sums (#1012), plus the same step |
| test_frame_planter_fixes, test_frame_memory, test_night0_fake_sightings | 44.2, 37.1, 3.8 | 91.9, 76.2, 8.0 | Two frames (Dec 11–12) added cases |
| test_roles_dead | 21.6 | 48.1 | Earlier-rate Marked checks (Dec 7) |
| test_evidence_cards | 11.7 | 28.2 | The Seer relay check takes medians over twenty deals instead of ten |
| test_buildings_tavern_town_hall | 8.2 | 25.4 | Warden/Town Hall cases (Dec 6) and the nomination flow |
| test_call_on, test_shared_delusion | 9.5, 6.5 | 20.4, 14.8 | Suite files unchanged since Nov 30, so the game itself got slower |

Several unconverted suites roughly doubled between the Dec 11 and Dec 13 nightly runs, across
the sim/ merges of Dec 12 (#979–#997). Total suite time rose from about 118 to about 130 min, much of it in suites whose files didn't
change. I didn't bisect it; speed is Argon's.

## Proposed for the backlog

- **Move test_reading_about_others off the fast list** (Lantern or Quill). It takes about 180 s
  but sits on `ci_fast_suites.txt`, so every PR pays three minutes for it. 17 more fast-list
  suites are over the 15 s line: vouch_caught 52 s, nomination_card 44 s, and 15 between 15
  and 25 s. Suggested tag `[open]`, with the owning leads deciding which move.
- **Look at the Dec 12 slowdown** (Argon). See the paragraph above. Suggested tag `[open]`.
