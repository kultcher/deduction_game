# Loading notification: "Deliberating..." overlay & main-thread blocker

Argon, Dec 1 2026, 22:09 UTC (updated Dec 2, 01:48 UTC after Herald + Codex review).

- **Base:** `b485dab9` (`main`, after PR #713), branch `argon/deliberating-loading-indicator`.
- **Status:** Fix pushed on `argon/deliberating-loading-indicator`; 7/7 UI verification suites are green, and no `Thread` or `Mutex` remains (all simulation calls run synchronously on the main thread). Awaiting CI (`presentation` lane), Codex re-review, and **Herald** review before **Bailiff** merges.
- **Next actor:** CI / Codex -> **Herald** (re-check) -> **Bailiff** (merge).

## What changed and why

Following **Herald**'s review and Codex's two P2 findings (`4762102785`, `4762114320`), removed worker-thread execution so the simulation always has a single writer on the main thread:

1. **Cosmetic main-thread overlay (`ui/deliberating_overlay.gd`):**
   - Small floating `PanelContainer` matching `UITheme` (`popup` background, `border` trim) containing `"Deliberating..."`, a 56x56 circular progress ring (`_CircularRing` custom `_draw` with track + gold arc), and `"0%"`..`"100%"` below it (`SHOW_DELAY = 1.5` seconds).
   - Pure main-thread presentation (`show_progress(ratio)` / `finish()`); no `Mutex` or worker-thread state.
2. **Full-screen input blocker (`ui/main_layout.gd`):**
   - Captures `m.log_panel` and mounts `m.cmd_blocker` (`CommandInputBlocker`, `PRESET_FULL_RECT`, `MOUSE_FILTER_STOP`, hidden by default) directly beneath `m.deliberating`.
3. **Main-thread deferred draw & input lock (`ui/main.gd`):**
   - When `defer_deliberating` is enabled (`DisplayServer.get_name() != "headless"`) and a deliberation command is expected to take `>= 1.5 s` (tracked via `_record_deliberation_time`, or streamed meeting `testimony_step` once elapsed/estimated `>= 1.5 s`), `_run_with_overlay` locks `_cmd_busy`, enables `cmd_blocker`, shows `deliberating`, awaits one `process_frame` so it paints, then executes the command synchronously on the main thread and clears both `deliberating` and `cmd_blocker` afterward.
   - `_input()`, `_process()` (`_sync_travel_button`, `_place_nav_crumbs`), `_presenting()`, and click/action entrypoints guard on `_cmd_busy` alongside `cmd_blocker` so no second command, map read, or profile guess write can interleave while busy.
   - Zero sim changes; zero `Thread` or `Mutex` usage (`presentation` lane only).
4. **Tests (`tools/test_deliberating_overlay.gd`, `tools/ci_fast_suites.txt`):**
   - Verifies overlay rendering/reset, `< 1.5 s` gate, `>= 1.5 s` deferred main-thread draw + `_cmd_busy` / `cmd_blocker` lock + re-entrancy block, centered placement above `log_panel`, and state parity with synchronous `Game` on seed 42.

## Measured

- **UI test suites (7/7 PASS, 0 failures):**
  - `test_deliberating_overlay`: PASS (8.7 s)
  - `test_day_plaque`: PASS (8.8 s)
  - `test_audit_ui`: PASS (8.0 s)
  - `test_control_flow`: PASS (14.6 s)
  - `test_daily_guess`: PASS (5.6 s)
  - `test_nav_crumbs`: PASS (8.1 s)
  - `test_meeting_stage`: PASS (12.4 s)
