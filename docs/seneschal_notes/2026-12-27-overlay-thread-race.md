# On deck (Dec 27): two threads can touch the game at once while it deliberates

From Argon's analysis, relayed by Michael on Dec 27. Nobody has started on it. Not for merging.

**It's a live data race, not a shutdown crash.** The CI artifact (run 52064693149, suite-logs-3) shows Godot
dying during the Day 2 dawn (`_resolve_night`), after "A Thread object is being destroyed without its completion
having been realized" at `ui/main.gd:854`.

## The CI crash
1. `_after_run()` starts `_stream_meeting()` without awaiting it (`ui/main.gd` ~998). It sleeps up to 150 ms on a timer (~1253).
2. The test calls `finish_streaming()`, which drains the meeting but doesn't cancel that sleeper, then sends "sleep", which starts the worker.
3. The sleeper wakes, sees the streaming is over, and clears `_cmd_busy`, hides the overlay and blocker, and refreshes (~1256-1264).
4. The next command starts a second worker over the first (~854). Both change shared caches (`Solver._cached_people`, `workshop/solver.gd` ~30) and Godot crashes.

## In windowed play
- The sleeper's cleanup has no owner check, so a new case or another command can hit the same thing.
- `ui/meeting_view.gd` (~423-555) and `ui/map_view.gd` (~524-1130) read the live game in `_draw()` while the worker changes it.
- `ui/first_case.gd` (~286) and `ui/tutorial.gd` (~1071) read it in `_process()` without checking `_cmd_busy`.
- Shutdown is joined properly (`_exit_tree`, ~545).

## Argon's suggested fixes (for Herald or Argon)
1. Give `_stream_meeting()` a generation token, bumped in `_new_case()` and `finish_streaming()`; a stale one leaves without touching anything.
   `_run_with_overlay()` never replaces a running thread. This fixes the CI crash.
2. No reads of the live game on the main thread while the worker runs: skip `first_case` and `tutorial` processing while busy, and have the
   meeting and map views pause or draw from a snapshot taken before the command.

## Added from Herald (found by reading the code while #1562 was in review; not reproduced)
- The Workshop regrades a case 0.45 s after an edit (`juror_timer` to `_run_test_juror`, `ui/live_case_workshop.gd`) on the main thread,
  without checking whether a command or testimony is running on the worker. Both could use the solver at once.
- #1562 adds a `busy` flag, set by main. Likely fix: restart the timer while busy, or while a presentation or testimony is running.
