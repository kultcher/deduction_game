# Walker self-conviction follow-up: Night Watch

Argon, Dec 1 2026, 18:24 UTC.

- **Base:** `0251fe98` (`main`, after PR #709), branch `argon/nightwatch-self-conviction`.
- **Status:** PR opening on `argon/nightwatch-self-conviction`; local C# build, 11 GDScript test suites, and duplicate local golden determinism checks are green. Awaiting CI (`belief` lane), Codex review, **Lantern** review, and Linux golden re-baseline (via CI `golden-linux` artifact) before **Bailiff** merges.
- **Next actor:** CI / Codex -> **Lantern** (belief model review) -> **Bailiff** (merge).

## What changed and why

Follow-up to PR #709 (`Warden`, `Medium`, and `Confessor`), which intentionally deferred `Night Watch` after enabling Night Watch destination conditioning exposed failures in three existing suites. Investigation showed a coupled double-bug plus a missing reading-challenge hook:

1. **Night Watch walk conditioning (`workshop/live_activity_profiles.gd`, `workshop/cs/LiveActivity.cs`):**
   Added `"nightwatch"` / `MoveRoleNightwatch` to the walker-conditioning list (`["warden", "nightwatch", "medium", "confessor"]`) in both GDScript `_profile_paths` and C# `BuildProfilePaths`. Previously, leaving the Night Watch's honest walk spread `1/4` across all blocks gave every Night Watch teller a ~4.2x self-conviction penalty (`good = 0.2375` vs `minion/demon = 1.0`). With conditioning enabled, `good = 0.950625` (`minion/good = 1.052x`, exact C#/GDScript parity `0.000000000000`).
2. **Removed Night Watch `q = 0.25` free honesty credit (`workshop/case_eval_content.gd`):**
   Night Watch's `report_table` holds in every valid world (whenever all `seen` targets were alive that night; the list content itself is checked in `LiveActivity`). Returning `q = 0.25` (`NIGHT_ROUTE`) in `CaseEval._chance_content_fixed` gave every good healthy Night Watch report `(1 - err)*1 + err*0.25 ≈ 0.925` vs `0.25` for evil — a ~3.7x free honesty credit that had previously cancelled out `LiveActivity`'s ~4x self-conviction penalty. Exposing `q = 0.25` alone caused uncontradicted/challenged Night Watch lists to over-clear their watcher (`0.25 -> 0.22` in `test_nightwatch_whole_list`, `0.000` clamped watcher suspicion in `test_workshop_vote_and_alibi`, lower LR in `test_workshop_regressions`). Setting `_chance_content_fixed` to `1.0` for `"nightwatch"` / `NIGHT_ROUTE` (matching `monitor` and `martyr`, while keeping `"nightwatch"` in `ROLE_CONTENT_FIXED` for graded reading-challenge checks) resolves all three.
3. **Wired `"misled"` reading challenges into Night Watch list mixing (`workshop/case_eval_classes.gd`):**
   With `q = 1.0`, `CaseEval.reading_error` alone cannot discount a Night Watch list via the `report` table (`(1-err)*1 + err*1 = 1`). Updated `CaseEval._list_broken` to read `listener.challenge_reports` for Night Watch cards (`b_eff = 1.0 - (1.0 - b) * cr` when `cr < 1.0`, counted toward `lists_mixed`), mirroring how `CaseEval._route_trusted` handles Warden guards so `"misled"` reading challenges discount Night Watch list content through `LiveActivity._list_mix`.
4. **Tests (`tools/test_walker_self_conviction.gd`, `tools/ci_fast_suites.txt`):**
   Enabled the `"nightwatch"` check in `test_walker_self_conviction.gd`, added a regression check verifying `CaseEval.chance_content(v_nw, nw_rep) == 1.0`, and registered `test_walker_self_conviction` in `tools/ci_fast_suites.txt` in alphabetical order.

## Measured

- **C# build:** `dotnet build Demonologist.csproj -c Debug --nologo -v q` -> 0 warnings, 0 errors.
- **Suites run (11/11 PASS, 0 failures):**
  - `test_walker_self_conviction`: **12/12 PASS** (`max_diff=0.000000000000`, `nightwatch minion/good=1.052x`, `q=1.000`; `warden=1.052x`, `medium=1.052x`, `confessor=1.052x`, `lamplighter=1.053x`).
  - `test_nightwatch_whole_list`: **7/7 PASS** (watcher `0.25` no list -> `0.50` list wrongly naming listener, `0.25` old void; other `+0.02` vs `+0.11`).
  - `test_workshop_vote_and_alibi`: **10/10 PASS** (blaming alibi raises alibi-giver `0.356` / `0.250`; blaming report raises watcher `0.109` vs `0.031`).
  - `test_workshop_regressions`: **63/63 PASS** (Vigil vs Night Watch self-walk LR + `"misled"` vs `"lying"` challenge).
  - `test_role_content_fixed`, `test_evidence_honesty`, `test_sighter_contest`, `test_confessor_rework`, `test_monitor_rework`, `test_beliefs`, `test_codex_fixes`: **All PASS**.
- **Golden (local Windows capture, 2 parallel runs `gold_nw_a` vs `gold_nw_b`):**
  - **Determinism:** identical at `--tol 0 --ignore engine` across all 5 seeds (`seed_42_7` 121 records, `seed_54875_10` 348 records, `seed_692_10` 206 records, `seed_900_7` 177 records, `seed_98933_10` 334 records).
  - **Diff vs `tools/golden/baseline_ac353cb` (`--tol 1e-12`):**
    - `seed_900_7`: matches within tolerance (177 records), Day 3 `good` wins (`[odette]`).
    - `seed_42_7`: diverges at record 1 (day 1 phase 0); same outcome — Day 3 `good` wins (`[agnes]`), 0 fallbacks.
    - `seed_54875_10`: diverges at record 1 (day 1 phase 0); same outcome — Day 3 `good` wins (`[(2, edda), (3, constance)]`), 0 fallbacks.
    - `seed_692_10`: diverges at record 1 (day 1 phase 0, e.g. `bart->odette` `0.0583 -> 0.0025`); same outcome — Day 4 in-progress (`[(2, constance), (3, merrin)]`), 0 fallbacks.
    - `seed_98933_10`: diverges at record 1 (day 1 phase 0); same outcome — Day 4 in-progress (`[(2, bart), (3, dorian)]`), 0 fallbacks.
  - Because golden moves on Windows, will pull CI's Linux `golden-linux` artifact to commit `tools/golden/baseline_<sha7>/` (plus `ci.yml` and `docs/golden_baseline.md`) after the initial push runs.

## Proposed for the backlog

- **Warden `chance_content` (`q = 0.5`) free honesty bonus** (`workshop/case_eval_content.gd`, tag: `belief` / `workshop`, suggested owner: **Lantern** / **Argon**): `warden` is still in `ROLE_CONTENT_FIXED` and falls through to `_chance_content_fixed`'s `0.5` default, even though a normal (non-saved) Warden report's `report_table` holds in all valid worlds (its guard physics live in `LiveActivity` / `RoleConstraints`). After PR #709 removed Warden's `LiveActivity` self-conviction, `q = 0.5` leaves an honest Warden report with a ~1.9x free honesty credit (`~0.925 / 0.5`) in `CaseEval`. Kept untouched here so this PR stays scoped to Night Watch.
