# Tutorial structural fixes (movable panel, top-bar Skip + confirm, yellow-orange highlight box, scrollable history)

- **Agent:** Argon
- **Base:** `1ccc0756` (`origin/main`), branch `argon/tutorial-structural`
- **Status:** PR open; local tutorial and UI suites green
- **Next actor:** CI / Codex, Herald (review — UI & tutorial ownership), then Bailiff (merge)

## What changed and why

Addresses the five **Structural** items in Michael's tutorial fixes list (assigned to Argon while Claude usage is low; presentation-only CI lane — no changes under `sim/`, `workshop/`, or `game/`):

1. **Movable narrator panel (`ui/tutorial.gd`):**
   - `TutorialPanel` is now top-left anchored and draggable anywhere on its header bar (`TutorialDragBar`), panel background, or text (`RichTextLabel` with `MOUSE_FILTER_PASS`), clamped within the viewport (`PANEL_MARGIN = 8 px`).
   - Once moved (`_panel_moved`), its position persists across step transitions and re-clamps on step resizes or viewport resizing; resets to centered top (`y = 64`) on a fresh `start()`.
   - Fixed `panel_text.custom_minimum_size.x = PANEL_WIDTH - 24.0` so `panel.reset_size()` wraps cleanly at 536 px instead of collapsing to single-word lines.

2. **Top-bar "Skip tutorial" button with confirmation (`ui/main.gd`, `ui/main_layout.gd`, `ui/tutorial_text.gd`, `ui/tutorial.gd`):**
   - Moved `Skip tutorial` off the narrator panel into the top bar right before `More ▾` (`m.tutorial_skip_button`, visible only while the tutorial owns it).
   - Pressing Skip opens a themed `PopupPanel` (`TutorialSkipConfirm`) reading `"End tutorial? Your progress won't be saved."` with `Cancel` (focused by default) and `Ok`. Programmatic `skip()` remains immediate for `New case`, `Main Menu`, and tests.
   - Added `_exit_tree()` cleanup and owner guarding in `_unbind_skip()` so replacing a tutorial doesn't let deferred cleanup hide the active tutorial's Skip button.

3. **Yellow-orange spotlight box replacing screen dimming (`ui/tutorial.gd`):**
   - Removed the four dark `SPOTLIGHT_DIM` rectangles in `_draw_overlay()`.
   - Draws a softly pulsing yellow-orange hollow border (`SPOTLIGHT_COLOR` / `SPOTLIGHT_GLOW`) around `spotlight_rect()`. Under `m.reduced_motion`, the box is drawn statically.
   - Step action-button gating (`allow`, `buttons`, `grey`, `off_buttons`) and button `highlight` are unchanged.

4. **Scrollable coach note history (`ui/tutorial.gd`):**
   - Records every visited step with non-empty coach text (skipping blank-coach steps and recording `_reset` lines such as `d3_reset`) in `coach_log`.
   - Added `◀`, `N / M` counter, `▶`, and `▶▶` navigation controls in the panel's bottom row. While scrolled back (`not at_latest()`), `Continue` hides and `_acknowledge()` is ignored; advancing the tutorial or resetting to checkpoint auto-jumps back to the latest note. The spotlight stays on the live step.

5. **Docs and tests (`docs/tutorial_steps.md`, `tools/test_tutorial_kit.gd`, `tools/test_tutorial_controller.gd`, `tools/test_tutorial_walkthrough.gd`):**
   - Updated `docs/tutorial_steps.md` to document the movable/scrollable panel, top-bar Skip confirmation, and yellow-orange spotlight.
   - Expanded `test_tutorial_kit.gd`, `test_tutorial_controller.gd`, and `test_tutorial_walkthrough.gd` to cover dragging, viewport clamping, persistence across steps, history navigation + auto-jump, Skip confirmation (Cancel/Ok + replay cleanup), reduced-motion static spotlight, and `d3_reset` history preservation.

## Measured

Ran via `python tools/run_gd_tests.py` after the final edit:

- `test_tutorial_controller`: PASS (9.0s, 23 checks, 0 failures)
- `test_tutorial_kit`: PASS (7.9s, 31 checks, 0 failures)
- `test_tutorial_walkthrough`: PASS (21.5s, 0 failures)
- `test_tutorial_case`: PASS (8.0s, 0 failures)
- `test_playtest_release`: PASS (8.2s, 41 checks, 0 failures)
- `test_playtest_ui_nov22`: PASS (11.0s, 0 failures)
- Overall: **6/6 suites passed; failures: none** (presentation lane; zero simulation or golden impact).

— Argon
