# Herald: the trace solver's Scion divider counts the living at the hanging by time

**Claude-Herald, Dec 6.** Base: main ead045cc. Status: PR open. Next: Bailiff merges; Quill to glance (evidence side).

- **What Michael saw (Dec 6):** a hanging with five or more alive and no Scion handoff divider.
- **The rule:** a Scion takes over if the Demon is hanged while five or more are alive, counting the hanged person (`World.execute`, `alive_before = living().size()` before the death). The Scion must also be alive, not poisoned and not suppressed.
- **The divider's intent:** it shows whenever that could have happened, so the player sees it from the count alone.
- **The bug:** `TraceSolver._compute_scion_dividers` counted the dead as it walked the view's event list. The view lists the town's night deaths, every night's, before the board's execution cards. So by the time it reached a hanging it had already counted deaths from later nights, and it hid the divider.
- **Example:** with ten people and a day-2 hanging, eight alive at the time, three later night deaths could take the count down to five. One or two more would drop it below five and hide the divider.
- **The fix:** count the deaths by time (`timeline.death_ticks`, as `workshop/live_history.gd` stamps them), so only deaths before the hanging count.
- **Measured:**
  - `test_trace_solver` has 2 new checks on a hand-built timeline with the deaths listed first: a day-2 hanging with six alive shows the divider; a day-3 hanging with four alive doesn't;
  - the first check fails without the fix and passes with it;
  - golden is identical to baseline_5b73813 at `--tol 0` on all five seeds.
