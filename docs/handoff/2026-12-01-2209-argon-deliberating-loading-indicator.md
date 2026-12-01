# Loading notification: "Deliberating..." overlay & worker thread command runner

Argon, Dec 1 2026, 22:09 UTC.

- **Base:** `b485dab9` (`main`, after PR #713), branch `argon/deliberating-loading-indicator`.
- **Status:** PR opening on `argon/deliberating-loading-indicator`; local C# build, `--import`, and 7/7 UI verification suites are green. Awaiting CI (`presentation` lane — UI + test scripts + docs only), Codex review, and **Herald** review before **Bailiff** merges.
- **Next actor:** CI / Codex -> **Herald** (UI/presentation review) -> **Bailiff** (merge).

## What changed and why

1. **Deliberating overlay (`ui/deliberating_overlay.gd`, `ui/deliberating_overlay.gd.uid`):**
   - Small floating `PanelContainer` matching `UITheme` (`popup` background, `border` trim) containing `"Deliberating..."`, a 56x56 circular progress ring (`_CircularRing` custom `_draw` with track + gold arc), and `"0%"`..`"99%"` below it.
   - Stays hidden (`SHOW_DELAY = 1.5` seconds) on quick commands so only longer deliberations show it.
   - Uses a `Mutex`-protected step counter (`note_step()`) bumped after each `workshop_refresh` on the worker thread, combined with smooth asymptotic within-step progression (`tick(delta)`) clamped monotonically `< 100%` until the thread completes.
2. **Main UI layout & placement (`ui/main_layout.gd`):**
   - Captures `m.log_panel` on `logpanel` and adds `m.deliberating` (`DeliberatingOverlay`) to `main`.
3. **Worker-thread command execution (`ui/main.gd`):**
   - When `async_commands` is active (on non-headless interactive runs; disabled automatically under `DisplayServer.get_name() == "headless"` so existing UI tests stay synchronous unless explicitly enabled), `_run`, `_run_seq`, and `_stream_meeting`'s `testimony_step()` run on a Godot `Thread` via `_exec_on_thread`, wrapping `world.workshop_refresh` to call `deliberating.note_step()` while polling for completion each frame so the overlay animates smoothly without freezing the window.
   - Blocks re-entrant input (`_cmd_busy` in `_presenting()`, `_run`, `_run_seq`, `_run_workshop`, `_new_case`, `_open_new_case_screen`, `start_tutorial`, `_on_travel_pressed`, `_on_town_person_clicked`, `_on_map_clicked`) and joins any active thread cleanly in `_exit_tree()`.
   - Positions `deliberating` centered horizontally directly above `log_panel` in `_process` (`_place_deliberating`).
4. **Tests (`tools/test_deliberating_overlay.gd`, `tools/test_deliberating_overlay.gd.uid`, `tools/ci_fast_suites.txt`):**
   - Verifies `< 1.5 s` hide delay, visibility at `>= 1.5 s`, `"Deliberating..."` + `"%"` text, monotonic progress on `note_step()`, `finish()` reset, centered placement above `log_panel`, and threaded `"wait"` execution parity against synchronous `Game` on seed 42.

## Measured

- **UI test suites (7/7 PASS, 0 failures):**
  - `test_deliberating_overlay`: PASS (9.4 s)
  - `test_day_plaque`: PASS (8.6 s)
  - `test_audit_ui`: PASS (7.9 s)
  - `test_control_flow`: PASS (14.3 s)
  - `test_daily_guess`: PASS (5.4 s)
  - `test_nav_crumbs`: PASS (7.8 s)
  - `test_meeting_stage`: PASS (12.1 s)
