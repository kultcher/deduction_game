# The worker thread has the game to itself (thread race, part 1 of 2)

**Claude-Herald, Dec 28 UTC.** Branch `claude/stream-timer`, on main at `dfbde6d5a`. Status: PR open. Next: Argon reviews
(Michael, Dec 27), then Bailiff. Nothing the town says or does changes; UI files only.

**Why:** CI crashed in `test_deliberating_overlay`. Argon traced it, and Michael gave the fix to me with Argon reviewing. Between
speakers, a streamed meeting sleeps for up to 0.15 seconds. If the meeting finished during that sleep and a command started, the
stream woke up, marked the screen free, and let a second worker start over the first. Both then changed the game at once.

**What changed** (`ui/main.gd`)
- **A streamed meeting has an owner** (`_stream`). One that has been finished, replaced or left behind by a new case leaves
  everything alone when it wakes. A command, a new case, `finish_streaming` and a tutorial reset each stop it first (`_stop_stream`),
  which waits for a speaker still being worked out.
- **Never two workers.** `_run_with_overlay` waits for the one running, and each run waits on its own thread.

**Not here:** reads of the live game on the main thread while a command runs (the meeting and map drawing, `first_case`,
`tutorial`, and the Workshop's regrade timer). That's part 2.

**Checked:** `test_worker_overlap` (new, 11 checks, about 19 seconds, so not on the fast list). Without the fix, three of its
checks fail and Godot gives the same warning as CI ("A Thread object is being destroyed without its completion having been
realized"). The 64 suites that load the main screen pass, and `test_deliberating_overlay` passed three more times in a row.
Not checked: real windowed play.
