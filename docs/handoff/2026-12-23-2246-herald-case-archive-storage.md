# The case archive: saving finished cases

- **Agent:** Claude-Herald
- **Base:** main at d7861dd8
- **Status:** ready for review. Storage only: nothing in the game shows the archive yet.
- **Next actor:** Bailiff. Then Michael, on the mockup of the screens (sent through Seneschal).

## What it does (Michael, Dec 23)

- **A finished case is saved as soon as it's over,** before the reveal opens, so quitting early keeps it.
  When the reveal has weighed every vote, the same entry is saved again. An entry saved early counts
  those votes as unknown and never says it's still waiting.
- **It's a snapshot, not a seed to deal again.** A seed plays differently on a newer build.
  `ui/archive/case_snapshot.gd` turns the finished game into plain data, and
  `RevealOverlay.open_saved` plays the grim reveal from it with no game.
- **One file a case,** about 15 KB, in `user://profiles/default/archive/`. Line one is the facts to list and
  count (about 2 KB); line two is the reveal, read only when it's opened. Totals will be worked out from
  the files. A damaged file, or one from a newer build, costs only its own case and is left in place.
- **Profiles:** `ui/player_profile.gd` gives every per-profile folder, by id. There's one profile, `default`.
- **Not kept:** the tutorial's case, headless runs and tests.

## What each entry holds

Seed, population, Storyteller setting, the whole script and its kind (default, custom, dynamic), build,
result, day, ending, how many of each side lived, everyone's true role, burden, claim and fate, your
guesses and notes, how many lies each person told, the Demon's bluffs and which of evil claimed them, your nominations and votes against good
and evil, lookouts that saw the Demon, and the influence figures.

## To move to profiles later (not moved here)

Notes (`user://notes`), settings (`user://settings.cfg`, read in six places), custom scripts
(`user://scripts`).

## Measured

- `test_case_archive` (new, about 20 s, so it isn't on the fast list; CI runs it on this PR): plays a
  real case, saves it, reopens it with no game and compares every card and every word of the final
  screen with the live reveal's. It also covers the facts, an early save, damaged and newer files, and
  the real screen keeping a finished case once.
- `test_grim_reveal`, `test_reveal_card` and `test_reveal_solver_hold` pass.
- Golden wasn't run: nothing under `sim/`, `game/` or `workshop/` changes, and nothing there reads the archive.

## Decided by Michael (Dec 23), for the screens

Every attempt at a case is kept, but only the first counts toward the figures (the same seed, town size
and script: `case_key`). Unfinished cases aren't kept. Old logs are to be imported, marked as such, with
no reveal. The agreed extras and figures are in the backlog item.
