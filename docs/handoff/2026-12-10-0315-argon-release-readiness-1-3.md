# Dec 10, 2026 — Argon: Release Readiness UI items (dev-log OS path, saved case notes, resolution + UI scale)

**Signed:** Argon  
**Base:** `origin/main` at `0045e479` (`Merge pull request #895 from kultcher/claude/vagabond-wiki-revamp`)  
**Status:** PR open (presentation lane).  
**Next actor:** CI / Codex, **Herald** / **Michael** (Settings controls & labels), then **Bailiff** to merge once green.  

## What changed and why

Knocked out three zero-drift Release Readiness items (`BACKLOG.md` Release readiness #2, #3, #5):

1. **Hide end-of-case dev-log OS path in release builds (`ui/log_text.gd`):**
   - `LogText.for_release()` now drops `"Dev log written: ..."` lines emitted automatically by `GameScreens._write_logs()` at case end and via the `log` command, leaving `More ▸ Save my case log` (`"Your case log is saved in ..."`) intact for testers.

2. **Persist case notes on disk (`ui/case_notes_store.gd`, `ui/main.gd`, `ui/main_layout.gd`):**
   - Added `CaseNotesStore` storing per-seed free-form notes under `user://notes/case_<seed>.txt` (deletion when emptied; isolated from real `user://notes` during headless runs unless overridden).
   - `Main._new_case()` restores saved notes for non-tutorial cases, and `notes_edit.text_changed` saves immediately through `Main._on_notes_changed()`.

3. **Windowed resolution and UI scale in Settings (`ui/game_settings.gd`, `ui/settings_panel.gd`, `ui/main.gd`):**
   - Added `RESOLUTIONS` (`Auto (fit screen)`, `1280 × 720`, `1280 × 800`, `1600 × 900`, `1920 × 1080`, `2560 × 1440`) and `UI_SCALES` (`80% (Compact)`, `85%`, `90%`, `100% (Default)` — capped at 100% so `main_layout.gd`'s ~`1446×1029` minimum footprint always fits inside 1920×1080; Codex on #902) under `[display]` in `user://settings.cfg`.
   - `apply_window_mode()` clamps chosen windowed sizes to the current screen's usable rect and centres the window; `apply_ui_scale()` sets `window.content_scale_factor` on startup and on change.
   - Added `Window resolution` (`Resolution`, disabled while `Fullscreen` is checked) and `UI scale` (`UIScale`) pickers to `SettingsPanel`.

## Small calls made on Michael's behalf
- Stored case notes per seed (`user://notes/case_<seed>.txt`) so notes from an interrupted case restore if the player replays the same seed (and skipped loading/saving on fixed `_case_override` tutorial runs so tutorial replays start clean).
- Offered 6 standard 16:9 / 16:10 windowed presets plus `Auto (fit screen)` (85% usable rect), clamped against the screen's usable area, and 4 UI scale presets (`80%`–`100%`) verified to keep the town layout's minimum footprint inside 1920×1080.

## Measured
- Presentation lane only (`ui/`, `tools/test_playtest_release.gd`, `docs/handoff/`): zero changes under `sim/`, `workshop/`, or `game/` (zero golden impact).
- Ran `python tools/run_gd_tests.py` locally: **5/5 suites passed** (`test_playtest_release`, `test_ui`, `test_text_ui`, `test_ui_controls`, `test_ui_nov30`), including new assertions in `tools/test_playtest_release.gd` covering `for_release()`, `CaseNotesStore`, `clamp_window_size()`, `normalize_ui_scale()`, and settings persistence round-trips.
- **Not tested live:** visual inspection of interactive windowed resizing or `content_scale_factor` in a non-headless desktop window on Windows.

## Proposed for the backlog
None (closes Release readiness #2 and #5, and finishes the Settings menu items in #3).
