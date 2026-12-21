# Threaded Deliberating overlay with live dawn progress and spinning ring

- **Agent:** Argon
- **Base:** `f7ac1c39` (`origin/main`, includes PR #1181) -> branch `argon/deliberating-live-progress`
- **Status:** Ready for CI, Codex, Herald, and Bailiff
- **Next actor:** CI / Codex, Herald (UI/animation review), then Bailiff
- **Lane:** `belief` (touches `game/game.gd` and `game/game_day_night.gd` for the Mutex-guarded progress counter only; zero simulation/RNG/golden impact)

## What changed and why

Follow-up Option A built on top of PR #1181 `(Michael, Dec 20)`:

1. **Thread-safe progress counter (`game/game.gd`, `game/game_day_night.gd`):**
   - Added `_progress_mutex` (`Mutex`), `_progress_done`, `_progress_total`, and `reset_progress(total)` / `advance_progress()` / `read_progress()` on `Game`.
   - `Game.command()` calls `reset_progress(0)`; `w.workshop_refresh` calls `game.advance_progress()` after `WorkshopOwnership.refresh(game, n)`.
   - `GameDayNight._resolve_night()` sets `reset_progress(total)` to the living mind count (including shadows) right before `g.w.resolve_night()`.
   - Zero change to simulation logic, RNG, or golden snapshots.
2. **Animated indeterminate spinner (`ui/deliberating_overlay.gd`):**
   - Added `indeterminate` and `spin_angle` to `_CircularRing` plus `_process(delta)` rotation (`0.6 * PI` arc) while visible in indeterminate mode, so single-command pauses visibly animate instead of hiding the ring or freezing at `0%`.
   - Added `THREAD_SHOW_DELAY := 0.4` s for unpredicted slow threaded commands.
3. **Background `Thread` execution + live polling (`ui/main.gd`):**
   - Added `use_worker_thread` (enabled in windowed play, disabled in headless) and `_worker_thread: Thread` with clean `wait_to_finish()` cleanup in `_exit_tree()` and on tree exit.
   - In `_run()` / `_run_seq_deferred()`, deliberation commands run off-thread when `use_worker_thread` is true — keeping the main thread at 60 FPS (avoiding Windows "Not Responding"), animating the spinner, revealing the overlay after `THREAD_SHOW_DELAY` (`0.4 s`) if an unpredicted command runs long, and polling `g.read_progress()` every frame to update `show_progress()` smoothly during dawn refreshes.
   - Falls back cleanly to the synchronous path if `use_worker_thread` is false or `Thread.start()` fails.

Total production diff: `117` insertions / `16` deletions across 4 files (plus tests).

## Measured

- **Thread + `SolverBackend` smoke test:** `THREAD_SMOKE ok=true ticks=225 parity=true ref=2/0/approach got=2/0/approach` (Godot `Thread` running full Day 1 + Night 1 + Day 2 dawn with C# `SolverBackend`, exact RNG/day/phase/state parity).
- **C# build:** `dotnet build Demonologist.csproj -c Debug --nologo -v q` — `0 Error(s)` (27 pre-existing warnings).
- **Suites run (Windows, Godot 4.7.2 .NET):** **4/4 passed** via `tools/run_gd_tests.py`:
  - `test_deliberating_overlay` (`12.5s`) — updated for spinning indeterminate ring + added dawn progress counter check and full worker-thread Day 1 → Day 2 dawn parity/cleanup test.
  - `test_ui_nov30` (`10.3s`)
  - `test_playtest_ui_nov22` (`14.5s`)
  - `test_beliefs` (`10.0s`)
- **Golden (`tools/golden/baseline_4b63662`, Windows capture):** `5 / 5` seeds match within `1e-12` (`--ignore engine`). Zero drift; `BASELINE` not modified.
- **Not verified:** interactive windowed visual animation / Windows "Not Responding" behaviour on a live 20+ s dawn (tests ran headless).
