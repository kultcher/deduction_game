# Deliberating overlay reliability and anti-flicker fixes

- **Agent:** Argon
- **Base:** `d189e718` (`origin/main`) -> branch `argon/deliberating-overlay-fix`
- **Status:** Ready for CI, Codex, Herald, and Bailiff
- **Next actor:** CI / Codex, Herald (UI wording/presentation review), then Bailiff
- **Lane:** `presentation` (only `ui/`, `tools/test_deliberating_overlay.gd`, `docs/handoff/`; no simulation or golden impact)

## What changed and why

During playtest `#58715`, the "Deliberating..." overlay failed to appear during the longest dawn pauses and flickered briefly on shorter commands right afterward. Four causes lived in `ui/main.gd` and `ui/deliberating_overlay.gd`:

1. **Single shared EMA (`_est_deliberation_sec`):** Fast daytime verbs (`bye`, `vote`, `gossip`, `done`) dragged the shared estimate below `SHOW_DELAY` (`1.5 s`), hiding the overlay during long Day 2+ dawns (`lookout`/`ward`/`sleep`). After a long dawn spiked the estimate, the next fast command flashed the overlay for a moment and disappeared.
   - **Fix:** Split `_est_deliberation_sec` into a per-bucket `Dictionary` (`dawn`, `case`, `light`, `stream`), added `"press"` to `DELIBERATION_VERBS` (in `case`), and always show the overlay for Day 2+ `dawn` transitions (`lookout`/`ward`/`sleep`) `(Michael, Dec 20)`.
2. **One `process_frame` before blocking:** Awaiting a single `process_frame` wasn't always enough for the newly visible card to paint before synchronous work blocked the main thread.
   - **Fix:** Await two `process_frame`s in `_run_with_overlay()` (not `RenderingServer.frame_post_draw`, which hangs in headless) `(Michael, Dec 20)`.
3. **Stuck `0%` ring on single synchronous commands:** Single commands can't report live progress while running synchronously, so the overlay sat at `0%`.
   - **Fix:** Added `DeliberatingOverlay.show_indeterminate()` (hides the ring and `0%` label; keeps `"Deliberating..."`) and used it for single-command freezes while keeping `show_progress(ratio)` for streamed meeting steps.
4. **Per-speaker flicker in `_stream_meeting()`:** Calling `finish()` on every speaker step made the overlay blink off/on across consecutive `testimony_step()` calls.
   - **Fix:** Added `keep_open` to `_run_with_overlay()` so `_stream_meeting()` keeps the overlay visible across consecutive steps (still hiding it whenever `meeting_view.stage.waiting() > 0` or the loop exits).

The indeterminate/progress split leaves room to add live dawn progress later (e.g. yielding between NPCs or running off-thread) without undoing anything here.

## Measured

- **C# build:** `dotnet build Demonologist.csproj -c Debug --nologo -v q` — `0 Error(s)` (27 pre-existing warnings).
- **Suites run (Windows, Godot 4.7.2 .NET):** `3/3` passed via `tools/run_gd_tests.py`:
  - `test_deliberating_overlay` (`8.9s`) — expanded to cover `show_indeterminate()` / `show_progress()` toggling, per-bucket isolation (`fast light` doesn't hide `Day 2+ dawn`, `25 s dawn` doesn't flash `bye`/`gossip`/`wait`, `press` tracked in `case`), indeterminate deferred `_run("wait")`, input blocking, placement, and parity with synchronous `Game`.
  - `test_ui_nov30` (`10.0s`)
  - `test_playtest_ui_nov22` (`13.3s`)
- **Golden:** Not run (presentation-only lane; no `sim/`, `workshop/`, or `game/` files touched).
- **Not verified:** Interactive windowed visual paint timing on a live 20+ s dawn (tests ran headless).

## Proposed for the backlog

- **Live progress during dawn belief refreshes** (optional follow-up): yield between NPCs or move the dawn refresh loop off-thread so the overlay ring can advance smoothly (`1/N .. N/N`) and avoid Windows "Not Responding" on long dawns. Builds cleanly on top of this PR's `show_progress()` / `show_indeterminate()` split. Tag: `ui`/`perf`, owner: Argon + Herald.
