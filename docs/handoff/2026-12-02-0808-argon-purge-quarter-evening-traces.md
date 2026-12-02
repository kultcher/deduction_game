# 2026-12-02 08:08 UTC — Argon: Purge retired quarter traces and evening-in-movement handling

- **Base:** `f7215080` (`origin/main`), branch `argon/purge-quarter-evening-traces`
- **Status:** PR open (golden-moving; Windows `--tol 0` determinism verified, needs Lantern review and Bailiff Linux golden re-baseline)
- **Next actor:** CI / Codex, **Lantern** (belief-model review for dropping `KindEvening` from `NIGHT_KINDS` / `LiveActivity`), then **Bailiff** (Linux golden re-baseline against `tools/golden/baseline_9d29353` and merge)

## What changed and why

Per Michael's request after reviewing sweep `46814338970` (`item:eveningx*` clutter and cache invalidation in `Connections`):

1. **Removed `"evening"` (`KindEvening`) and legacy `material` trace handling from movement / `LiveActivity`:**
   - Removed `"evening"` from `NIGHT_KINDS` in `workshop/connections.gd` while **keeping `DAY_KINDS = ["location", "watch_log", "evening"]`** intact for `DayPresence` / Hexer checks.
   - Removed `KindEvening` and legacy `trace.material == evening` evaluation from `workshop/live_activity_profiles.gd`, `workshop/live_activity_pack.gd`, and `workshop/cs/LiveActivity.cs`.
   - Evening sightings/conversations no longer append to every listener's `movement` item or churn `Connections.judge()` movement cache keys.
   - Updated `tools/test_workshop_live_activity.gd` and `tools/test_workshop_card_adapters.gd` to test structured `locations` traces instead of legacy `material` traces.

2. **Purged retired `"quarter"` traces across sim, workshop, voices, and tuning:**
   - Removed `"quarter"` trace generation/evaluation/voice lines from `sim/world_night.gd` (preserving the `rng.randf()` roll in `build_actor_trace`), `sim/content.gd` (`QUARTER_TOKENS`), `sim/deduction.gd`, `sim/mind_dialogue.gd`, all 15 `sim/voices/*.gd`, `sim/tuning.gd` (`TRACE_QUARTER_BASE_WEIGHT`, regenerated `tuning_catalogue.md` via `python tools/tuning_index.py`), `workshop/circumstantial.gd`, `workshop/live_assessment.gd` (also drops legacy `material` trace acceptance), and `workshop/live_activity_profiles.gd`.
   - Updated `tools/test_trace_solver.gd` (`TRACE_CONNECTION_BASE_WEIGHT` only) and `tools/test_dialogue_voices.gd` (`326` keys).

## Measured

- **C# build:** `dotnet build Demonologist.csproj -c Debug --nologo -v q` -> `0 Error(s)`.
- **Targeted suites (`10/10` passed via `tools/run_gd_tests.py`):**
  - `PASS test_workshop_live_activity` (`4.2s`, `29` checks)
  - `PASS test_trace_solver` (`10.0s`)
  - `PASS test_day_presence` (`3.7s`)
  - `PASS test_connections` (`25.3s`)
  - `PASS test_beliefs` (`5.1s`)
  - `PASS test_dialogue_voices` (`13.0s`, `6808` checks)
  - `PASS test_workshop_circumstantial_hub` (`6.0s`)
  - `PASS test_workshop_profile_traces` (`11.8s`)
  - `PASS test_workshop_two_traces` (`9.6s`)
  - `PASS test_workshop_card_adapters` (`4.2s`, `49` checks)
- **Golden verification (Windows captures; `tools/golden/baseline_9d29353` NOT overwritten):**
  - Parallel determinism: `golden_a` vs `golden_b` identical at `--tol 0 --ignore engine` across all 5 seeds (`seed_42_7`: 171 records, `seed_54875_10`: 371 records, `seed_692_10`: 200 records, `seed_900_7`: 189 records, `seed_98933_10`: 355 records).
  - Diff vs `tools/golden/baseline_9d29353`: removing `KindEvening` from `NIGHT_KINDS` / `LiveActivity` removes its small `haunt -> eveningBlock` consistency shift (`~0.001–0.007` log-odds) starting at `phase 2` evening on all 5 seeds, while **all 5 final outcomes stay identical**:
    - `seed_42_7`: diverges at record `44` (`fenwick`, d2 p2) -> still `winner="good"`, `day=3`
    - `seed_54875_10`: diverges at record `15` (`lian`, d1 p2) -> still `winner="good"`, `day=3`
    - `seed_692_10`: diverges at record `9` (`odette`, d1 p2) -> still `over=false`, `day=4` (`165` refreshes)
    - `seed_900_7`: diverges at record `13` (`odette cover`, d1 p2) -> still `winner="good"`, `day=3` (`148` refreshes)
    - `seed_98933_10`: diverges at record `15` (`isolde cover`, d1 p2) -> still `over=false`, `day=4` (`307` refreshes)

Signed: Argon
