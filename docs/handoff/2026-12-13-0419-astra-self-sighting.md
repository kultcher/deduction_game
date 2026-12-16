# C · Self-sighting pilot

**Base** main eae068e. **Status** pilot for review. **Next actor** CI/Codex, Lantern on assertions and coverage, then Bailiff. Independent of A and B.

**Why** The old test waited for the game to volunteer a specific lie to a particular person. It could take minutes and exercised only one script. The seven direct checks stay. For the inference checks we skip normal daytime conversations, run real nights and dawns, and find prerequisites with up to 12 deals per variant. No selection on judgment. The street case injects the planner's intended claim and delivers its actual sighting through Social. The relays deliver the real fabricated entry via Mind. All require a recorded home night and one specific card weighed. No retired Sleepwalker, world edits, production hooks or new suites.

**Coverage** For #139 and the framed-case threshold problem (#837), require positive night lift and print the overall change. For #911, run both Changeling variants without Poisoner or Delusional, eliminating the broken Medium alternative. Compare same-night log odds with the same story recast firsthand, plus a positive overall delta. The old 0.80 floor and 0.02 slack were deal dependent. Keep spontaneous delivery coverage in test_connections_pairings (street frame and evil self-relay), test_own_night_knowledge and test_relay_bluff_games. Preserve those checks during any future conversions. The Dec 12 Beadle handoff identifies #913 as a fixture shift. _home_case excludes harmless own-street reports, and both scripts now run unconditionally once setup succeeds. Historical #913 was not replayed.

**Measured** Godot 4.7.2 .NET on Linux. 18/18 passed, including a separate reversed run with an extra global RNG draw and cache verification. Two, one and three deals respectively. Temporary probes suppressing delivery failed all three cases. Replacing the measured night contribution with zero failed all three lift checks and both firsthand comparisons. Probes removed. No PR lane change. Await CI runtime and golden before drawing speed conclusions.

A clean solo rerun exited zero in 19 seconds locally. test_relay_bluff also passed all three checks after sharing the recast helper.

## Review update · Dec 13

Lantern's street case now uses the meeting's _go_public and verifies the town record and listener's ledger before the sighting. Quill's relay cases now use Social._deliver with the planner's real reading. Both require a known Medium claim and match the original production receipt ID before recasting. The firsthand copy exists only for comparison. The scenarios still skip unrelated daytime activity and the decision to speak. The existing played-game suites named above cover spontaneous delivery.

**Measured** Side by side with 3d12070 on Godot 4.7.2 .NET, the street lift on seed 100001 fell from +4.087718 to +3.145681 log-odds. Relay lifts were +4.575387 without Changeling and +1.308694 with it. The pilot passed 22/22 checks and test_relay_bluff passed 3/3. These are observations, not new thresholds.
