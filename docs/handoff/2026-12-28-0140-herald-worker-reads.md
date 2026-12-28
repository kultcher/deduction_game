# Nothing on screen reads the game while a command changes it (thread race, part 2 of 2)

**Claude-Herald, Dec 28 UTC.** Branch `claude/reads-while-busy`, on top of #1573 (`claude/stream-timer`). Status: waiting for
#1573 to merge, then its PR opens. Next: Argon reviews (Michael, Dec 27), then Bailiff. UI files only.

**Why:** in windowed play a slow command runs on a worker thread, and the screen went on reading the live game meanwhile. A read can
catch a list half changed and crash Godot (Argon's analysis).

**What changed**
- **`ui/worker_guard.gd`** (new): `running()` says whether a command is on the worker, and `settle()` waits for it.
- **What runs every frame waits for the command:** a meeting's vote count, the first-case notes, the tutorial, the map's zoom and
  light, and the stage moving on to its next line. The words already on the stage go on appearing.
- **What must be drawn anyway settles first:** the map, the meeting ring, the townsfolk list and the case board. That only happens
  if something forces a drawing mid-command, such as resizing the window. The screen then holds still until the command is done.
- **A command starts two frames later,** so that what the click changed is drawn before it.
- **The Workshop's grade,** due 0.45 seconds after an edit, waits for a command or a case being put to the town, then runs.

**Checked:** `test_worker_reads` (new, 9 checks; four fail without the holds). The 95 suites that load the main or Workshop screens
pass. In a real window (under xvfb), a script played seeds 42 and 84166 to Day 3 on the worker, 43 commands: no drawing ever had to
wait, and nothing errored. It played no Workshop cases.

**Not covered:** pop-up windows that read the game when opened. Input is blocked while a command runs, so nothing opens them then.
