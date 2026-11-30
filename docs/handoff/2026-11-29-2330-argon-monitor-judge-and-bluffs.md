# Monitor judge likelihood (A1) and smarter evil Monitor bluffs (A2)

- **From:** Argon
- **Branch:** `argon/monitor-judge-and-bluffs`
- **Base:** `origin/main` (`50a7abc1`, after #659, #654, #657, #660)
- **Status:** Ready for review — Lantern for the judge side (A1), Beadle for evil bluffs (A2). No new tuning constants.
- **Note on #658:** #658 was still open when this branch was cut (CI running on `ba43cf02`); #658 touches zero Monitor files, so merging `main` once #658 lands will be a clean fast-forward/merge.

## A1. Monitor judge likelihood (`LiveActivity.cs`, `SolverBridge.cs`, `CaseEvalKernel.cs`, `live_activity_profiles.gd`, `live_activity_factors.gd`, `live_activity.gd`)

1. **Exact random-crosser likelihood (`LiveActivityKernel.MonitorWalkedProb` + `LiveActivityProfiles.monitor_walked_prob_gd`):**
   - For each active, unquoted Monitor report with `walked == true` and named role `R` on `(night, block)`, computes:
     `sum_{p != src} c[p] * E[1 / (1 + K_{-p})] * match(p, R | world)`
     using exact Poisson-binomial DP for `E[1 / (1 + K_{-p})]` over the other crossers' probabilities `c[j]` (computed once per `(night, block)` via `LiveMonitorCrossings`, reusing `ComputeCrossingCore` for good/minion/demon/converted).
   - **Sum-to-1 invariant verified to `0.0` error:** summing `MonitorWalkedProb` over all script roles `R` plus `prod_{p != src} (1 - c[p])` (`"nobody walked"`) equals `1.0` identically in both C# and GDScript.
2. **Baseline `q` per role (`MonitorScoreWorld`):**
   - Normalised against `q = 0.6 / scriptRoles` (`P(broken says "walked")` = `0.6` from `sim/roles/monitor.gd:87`, divided by script role count), mixed with `broken_chance` (`max(card.broken_chance, report_error)`) and `hearing_weight`.
   - Evil, Delusional, or omen-poisoned tellers score `1.0` (baseline `q / q`).
3. **Matching (`match(p, R | world)`):**
   - Demon: `1 / D` on demon script roles; case-start Minion: `1 / M` on minion script roles.
   - Good (including Revenant-converted, who keep their good role): `1.0` on their claimed good role if claimed, else `1 / unclaimedGoodCount` on unclaimed good script roles (`0` on good roles claimed by other good people in the world).
   - Marked good (not turned): `MARKED_EVIL_CHANCE / (D + M)` on any evil script role, `(1 - MARKED_EVIL_CHANCE) * goodProb` on good roles. Each crosser counted once.
   - `CaseEvalKernel.Compile` augments `markedMask` via `LiveActivityKernel.MonitorMarkedMask(factor)` so world classes split on `w.Marked` for any potential crosser.
4. **Script roles plumbed into views (`game/workshop_bridge.gd`, `workshop/live_assessment.gd`):** added `script_town` alongside existing `script_minions`/`script_demons`.
5. **Unchanged:** `ContentMonitor`'s `hasAnsPos` player-answer check is untouched.

## A2. Smarter evil Monitor bluffs (`sim/roles/monitor.gd`)

- **No knowledge leak:** removed `sg.role` reads in both `generate_bluff_reading` and `fake_medium_reading`. Uses only public claims, `n.known_claims`, and `n.intel` records passing `Evil.plausibly_heard`.
- **Forbidden roles:** never names `"monitor"`, a teammate's bluff role, or a role whose public holder died before tonight.
- **Walking discipline:** never names a non-walking good role unless evil knows its living holder walked at night (via `n.beliefs` non-window sighting or `Evil.plausibly_heard` `"walker"` intel).
- **Seen walker on block tonight:** if `n` itself saw a living non-teammate on `n.home_block` tonight (non-window), never says `"nobody walked"` and prefers their claimed role. Otherwise keeps `"nobody walked"` as a reasonable option on quiet nights (per Michael's note) and prefers prior valid Monitor bluff roles for consistency.

## Verification

- `dotnet build Demonologist.csproj -c Debug --nologo -v q`: 0 errors.
- `tools/test_monitor_rework.gd`: **12/12 checks passed** (sum-to-1 `max err=0.0`, C#-vs-GDScript parity `max err=0.0`, crowded-night dilution `1.0 -> 0.5`, Marked rates, `CaseEval` evil/Marked posteriors, honest Monitor fairness `0.179 -> 0.094`, liar detection `post=1.000`, `hasAnsPos`, and all evil bluff invariants).
- Regression suites passed: `test_workshop_live_activity`, `test_roles_official`, `test_roles_registry`, `test_confessor_rework`, `test_workshop_regressions`.
- Golden: CI `Golden diff (Linux)` will confirm whether any default-script golden seed deals Monitor (if it moves, we will re-baseline after #658 merges).
