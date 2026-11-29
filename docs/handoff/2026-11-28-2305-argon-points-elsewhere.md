# Drive `test_juror` `points_elsewhere` from `heard` (`ProfileJudge`) + backlog cleanup

- **From:** Argon
- **Branch:** `argon/backlog-workshop-cleanup` (PR [#615](https://github.com/kultcher/deduction_game/pull/615))
- **Base:** `origin/main`
- **Status:** Ready for CI + Codex re-review, then Bailiff merge (Quill reviewed code; Michael approved tuning values Nov 28).

## What changed and why

1. **Drive `test_juror`'s `points_elsewhere` directly from `heard` (`ProfileJudge`) instead of full-weight `CaseEval`:**
   - `game/profile_judge.gd`: exposed `prior` alongside `posterior_before` and `posterior_after` so baseline odds are available under `without_cards` when `before.posterior` is empty.
   - `game/workshop_canvas.gd`: replaced the full-weight `CaseEval` (`shape_cat` + `ev.rivals`) check in `test_juror` with `_heard_points_elsewhere()`, removing the last full-weight `CaseEval` dependency from the Test juror's flags while preserving the Case `#21798` regression guard. Skips dead rivals (`!w.by_id[id].alive`).
   - `sim/tuning.gd` (`Tuning.Workshop`) & regenerated `tuning_catalogue.md` — Michael's approved values (Nov 28):
     - `POINTS_ELSEWHERE_RIVAL_RATIO = 1.5`
     - `POINTS_ELSEWHERE_MIN_SHIFT = 0.07`
     - `POINTS_ELSEWHERE_MIN_POSTERIOR = 0.35`
     - Looser than the NPC rule's `0.2 / 0.5` because the Test juror reads the dampened heard listener (the reference 3-Seer case in `tools/test_points_elsewhere.gd` moves `0.30 -> 0.39` heard vs `0.30 -> 0.69` full weight).
2. **Backlog cleanup (`BACKLOG.md` & `BACKLOG_COMPLETED.md`):**
   - Moved to `BACKLOG_COMPLETED.md`: *Drive "points elsewhere" from `heard`*, *Show answers carried into the next case when filing* (already built in `ui/live_case_workshop.gd`), *Duty claim vs. reading* (already built in `workshop/live_activity_profiles.gd`), and *Presenting a card to one NPC* (superseded when Burdens landed).
   - Updated *Argon's audit: cleanup* wording to drop already-deleted flags (`ALLOW_NO_GIFT_DENIAL`, `USE_FLAVOR_SECRETS`) and reflect only the two remaining items (`LEGACY_EXTRA_SHIFT_DRAW` deferred; Tier 3 splits held for Connections purge).
   - Removed 4 tabled items per Michael (*Named corroborators in alibis*, *Evidence chains*, *A false name in the daytime-whereabouts defence*, *Relationships*).

## Measurement & Verification

- **47-case Day-2 measurement (52 accusing cases across 10 7-NPC games, 47 weak/contrary on `heard`):**
  - Old `CaseEval` (`0.2 / 0.5`): **19/47 (40.4%)**
  - `heard` with `0.2 / 0.5` + alive: **10/47 (21.3%)** (fails `test_points_elsewhere.gd` Fixture 1)
  - `heard` with `0.07 / 0.35` + alive (Michael's values): **27/47 (57.4%)** (blocks `2% -> 3.5%` low-posterior false positives while keeping Fixture 1 passing)
- **Tests:** `test_points_elsewhere` (12/12 checks, including dead-rival and `2% -> 3.5%` guards), `test_badge_text`, `test_workshop_canvas`, and `test_cs_tuning_parity` all pass. Zero golden drift.
