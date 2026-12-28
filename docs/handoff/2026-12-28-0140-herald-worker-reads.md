# Nothing on screen reads the game while a command changes it (thread race, part 2 of 2)

**Claude-Herald, Dec 28 UTC.** Branch `claude/reads-while-busy`, on main with #1573 in. Status: PR open. Next: Argon reviews
(Michael, Dec 27), then Bailiff. UI files only.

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

**Checked:** `test_worker_reads` (new, 9 checks; four fail without the holds). The 94 other suites that load the main or Workshop screens
pass. In a real window (under xvfb), a script played seeds 42 and 84166 to Day 3 on the worker, 43 commands: no drawing ever had to
wait, and nothing errored. It played no Workshop cases.

**Not covered:** pop-up windows that read the game when opened. Input is blocked while a command runs, so nothing opens them then.

**After Argon's review:**
- **The Workshop's canvas** settles before it draws too. It draws from a snapshot, but looking cards up fills the solver's shared
  caches, which the command uses as well. A string landing on it holds still meanwhile.
- **The case tray and a profile's row of places** settle before they draw.
- **"Connections"** waits for a command, as the grade does.
- When a drawing does have to wait, that one frame shows the town after the command, before the rest of the screen catches up. Argon
  and I both think that's fine.

`test_worker_reads` now has 15 checks; four of the six new ones fail without these. The screen suites pass again. The same two games in a
real window, with the Workshop opened before each command, never made a drawing wait.
