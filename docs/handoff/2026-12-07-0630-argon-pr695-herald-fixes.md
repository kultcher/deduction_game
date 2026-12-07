# Argon: UI, tutorial, and fear-trade Lookout fixes from Steward A13/A15/A16/A17 (`argon/pr695-herald-ui-fixes`)

- **Base:** `origin/main` (`ae12cd76`), branch `argon/pr695-herald-ui-fixes`
- **Status:** PR open, zero drift.
- **Next actor:** CI / Codex review → Herald (and Michael for the 15 draft `request_vigil` voice lines) → Bailiff (merge).
- **Overlapping open PRs:** touches `ui/live_case_workshop.gd` (also touched by PR #818) and `game/game_conversation.gd` / `sim/mind_dialogue.gd` (also touched by PR #686); no semantic conflict, either can merge first with a clean rebase/merge.

## What changed and why

Carries out the remaining UI/presentation findings from PR #695 (`docs/maintenance/2026-11-30.md`):

1. **A13 — Fear-trade Lookout names the suspect & block:**
   - Updated `request_vigil` in all 15 cast voice files (`sim/voices/*.gd`) to include `{name}` and `{block}` matching each character's `request_vigil_suspect` tone *(draft wording for Herald & Michael to confirm)*.
   - Guarded `MindDialogue.protection_line` (`sim/mind_dialogue.gd`) when `t == null` so fallback wording runs without leaving `{name}` empty.
   - Stored `what`, `suspect`, and `block` on `g.approach` in `game/game_conversation.gd` and passed `suspect_id` from `_grant_protection` to `_offer_command(..., "trade", suspect_id)` so the promise narration names the suspect.
   - Updated the fear-trade Lookout buttons in `ui/main_actions.gd` (both approach and talk states) to show the suspect's name and block.
   - Held back A14 (release-build typed-command hints) as already fixed by Herald on Dec 4 (`ui/log_text.gd`).

2. **A15 — Stale `"vigil"` player-facing wording:**
   - `game/game_screens.gd`: `vigil <block>` → `lookout <block>` in typed help.
   - `ui/live_case_workshop.gd`: `"linking a vigil or Night Watch sighting"` → `"linking a lookout or Night Watch sighting"`.
   - `ui/log_text.gd`: removed the dead `During your vigil` branch from `_lead`.

3. **A16 — Stuck hover state in `FormattedTextLabel`:**
   - `ui/formatted_text_label.gd`: added `reset_hover()` and connected `mouse_exited` and `visibility_changed` (when hidden) to clear `manual_under_pointer`.
   - `ui/courtroom_stage.gd` & `ui/day_conversation_view.gd`: call `speech.reset_hover()` right before `speech.clear()` so replacing speech while the pointer rests on a role link cannot leave click-to-advance locked.

4. **A17 — Tutorial `after_command()` awaits `reset_to_checkpoint()`:**
   - `ui/tutorial.gd`: awaited `reset_to_checkpoint()` inside `after_command()`.
   - `ui/main.gd`: awaited `tutorial.after_command(...)` in `_run_workshop` and `_after_run`, and awaited `_after_run(...)` in `_run`, `_run_deferred`, and `_run_seq_deferred`.
   - Updated `tools/test_tutorial_controller.gd`, `tools/test_tutorial_walkthrough.gd`, `tools/test_text_ui.gd`, `tools/test_vigil_suspect.gd`, and `tools/test_dialogue.gd` (added `"name": "Hollis"` to `request_vigil` slot checks).

## Measured

- **Suites (8/8 passed on `argon/pr695-herald-ui-fixes`):** `test_text_ui`, `test_ui`, `test_tutorial_controller`, `test_tutorial_walkthrough`, `test_tutorial_kit`, `test_vigil_suspect`, `test_playtest_release`, `test_dialogue`.
- **Golden:** two local parallel captures identical at `--tol 0`; diff vs `tools/golden/baseline_fb9179f` matches at `--tol 1e-12 --ignore engine` (zero drift, baseline untouched).

## Proposed for the backlog

None.

**Signed:** Argon
