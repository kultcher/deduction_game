# Argon: per-target lazy `ReasonAttribution`

- **Base:** `fc59eacd0` (`origin/main`), branch `argon/reason-attribution-per-target` (separate from `#1688`, which remains on hold)
- **Status:** Ready for review
- **Next actor:** CI / Codex, **Lantern** (review), then **Bailiff** (merge)

## What changed and why

In `case_97629` (played on `43bbd3a2`, 10 NPCs, Vindictus + Scion), `ReasonAttribution` took **105.1 s (39.4%)** of the game and **65.5 s (59.7%)** of Day 5 — including **99.9%** of Day 5's `hear` (`seq 1720`, 32.5 s). The sole simulation caller, `MindNomination.case_against(w, n, t_id)`, always asks for one specific target, yet `WorkshopOwnership.reasons_for(g, n)` computed reasons for every suspect on the listener's board.

This PR attributes reasons lazily **one target at a time**, keeping the exact same setup and output:

- **`workshop/reason_attribution.gd`:** Split `_attribute_refresh_impl` into `suspect_ids_for`, `prepare_refresh` (retaining the exact `attended` union, `limit`, and compiled `cc` across all suspects — Lantern point 2), and `attribute_target(prep, pid)` (sharing `single_report_pre` and `loo_ctx.memo` across targets). `attribute_refresh` keeps its existing signature and delegates to them.
- **`game/workshop_ownership.gd`:** Updated `reasons_for(g, n, target = "", mode = "")`. Tracking (`reasons_done`, `reasons_asked`, `prep`, `computed`, `computed_targets`, `computed_all`, `frozen`) lives in `g._workshop_reason_ctx[key]`, never on `n.workshop_state`.
  - When `target != ""`, only that target is attributed and `reasons_pending` stays `true`; repeat calls for the same target return immediately.
  - When `mode == "if_asked"`, returns immediately unless the mind was already asked since its last refresh (Lantern point 1).
  - Snapshots `circumstantial_incidents`, `presentations`, `requested`, `circumstantial_requested`, `considered`, and `public_good` at refresh time in `ctx["frozen"]` so a suspect asked later sees what it would have seen at the first ask (Lantern point 3).
  - If a caller clears `rctx["computed"]` (e.g. `test_cite_what_moved.gd`), per-target tracking resets cleanly.
- **`game/game.gd`, `sim/world_base.gd`, `sim/mind_nomination.gd`:** Threaded optional `(target, mode)` through `w.workshop_reasons` and passed `t_id` from `MindNomination.case_against`.
- **`sim/mind_cases.gd`:** `card_weight_against` and `card_already_weighed` call `w.workshop_reasons.call(mind, target_id, "if_asked")` before reading `workshop_state.reasons`, preserving exact parity on asked minds while keeping unasked minds empty (Lantern point 1). Passed `w` to `card_already_weighed` from `_public_case_hear`.
- **`tools/golden_capture.gd`:** Calls `g.w.workshop_reasons.call(n, "", "if_asked")` (and for `n.shadow`) before snapshotting `DevLog.npc_state`, filling all remaining targets on minds already asked while leaving unasked minds untouched (Lantern point 4).
- **`tools/test_reason_attribution_per_target.gd` + `tools/ci_fast_suites.txt`:** New parity regression suite covering exact per-target vs full attribution across 3 real deals (`tools/fixture_seeds.gd`), lazy uncomputed suspects, repeat caching, partial→full completion, `if_asked` (unasked vs asked), and frozen-input mutation.

### Notes on Seneschal's / Lantern's items
- **Eligibility check in `MindSupport`:** Left `sim/mind_support.gd`'s decision flow untouched so no `_mind().decide()` RNG draw or call order shifts (`_choose_good` already gates `_has_own_reason` and `heard_reason_against` behind `not holds_tongue and sus >= SUPPORT_PILE_ON_MIN_SUSP`). Moving `already_accused` or `_fits_its_vote` earlier would risk shifting RNG or eligibility, so this PR skips that micro-optimization.
- **`_weights_on` shortcut:** Not touched (left for Lantern to measure later).
- **Separate UI note (not in this PR, for Herald):** During the `case_97629` investigation, `hear`, `search`, `clemency`, `case`, and `answer` (when `questions_left > 1`) were found missing from `DELIBERATION_*_VERBS` in `ui/main.gd`, so they run synchronously on the main thread without the "Deliberating" overlay.

## Measured

### `case_97629` replay (solo, Windows)
Played build `43bbd3a2` vs `argon/reason-attribution-per-target` (off `fc59eacd0`). Note: `fc59eacd0` also includes `has_cx`/`cc_cards` in `workshop/reason_attribution.gd` lines 82–84 (not present in `43bbd3a2`), which accounts for a small slice of the difference. `VotesMatch: true` on both runs; `HandleDrops: 2 -> 1`.

| Metric | Before (`43bbd3a2`) | After (`argon/reason-attribution-per-target`) | Change |
|---|---:|---:|---:|
| Full game wall | 280.1 s | 205.2 s | -74.9 s (-26.8%) |
| `reason_attribution` (incl) | 105.1 s (66 calls) | 40.1 s (112 calls) | -64.9 s (-61.8%) |
| `live_activity` (self) | 108.3 s | 70.5 s | -37.8 s (-34.9%) |
| Day 5 total | 109.8 s | 61.4 s | -48.4 s (-44.1%) |
| `seq 1720` (`hear`, D5) | 32,521 ms | 11,002 ms | -21.5 s (-66.2%) |
| `seq 1612` (`bye`, D5) | 13,101 ms | 4,552 ms | -8.5 s (-65.3%) |
| `seq 1668` (`testimony`, D5) | 8,969 ms | 3,497 ms | -5.5 s (-61.0%) |
| `seq 1540` (`search`, D5) | 4,532 ms | 706 ms | -3.8 s (-84.4%) |
| `seq 1705` (`nominate constance #210`, D5) | 22,068 ms | 18,607 ms | -3.5 s (-15.7%) |

*(By day: D1 3.4→3.1 s, D2 25.0→23.9 s, D3 67.6→57.8 s, D4 74.3→58.9 s, D5 109.8→61.4 s.)*

### Test suites (Windows)
All 8/8 passed:
- `test_reason_attribution_per_target` (16.1 s)
- `test_cite_what_moved` (34.4 s)
- `test_joint_reasons` (45.8 s)
- `test_meeting_reasons` (31.9 s)
- `test_night_sighting_rebuttal` (50.6 s)
- `test_trace_reasons` (43.8 s)
- `test_beliefs` (10.2 s)
- `test_codex_fixes` (6.7 s)

### Golden (`tools/golden/baseline_7593997`, Windows)
- Two parallel captures (`golden_ra_pt_5`, `golden_ra_pt_6`): **identical at `--tol 0 --ignore engine`** across all 5 seeds (`RC=0`).
- Against `tools/golden/baseline_7593997` at `--tol 1e-12 --ignore engine`: **matches across all 5 seeds** (`RC=0`: `seed_900_7` identical; 1-ULP Windows vs Linux float rounding on the other 4).
- `BASELINE` left untouched; Linux CI will check `--tol 0`.

## Proposed for the backlog
- **Add missing slow verbs to `DELIBERATION_*_VERBS` in `ui/main.gd`:** `hear`, `search`, `clemency`, `case`, and `answer` (`questions_left > 1`) bypass `_run_with_overlay` and freeze the main thread with no "Deliberating" popup (e.g. `case_97629` `seq 1720` `hear` froze for 32.5 s before this PR, 11.0 s after; `seq 1540` `search` froze for 4.5 s before). Suggested owner: **Herald**.
