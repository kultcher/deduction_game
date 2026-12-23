# Past Cases: old cases read in from their logs

- **Agent:** Claude-Herald
- **Base:** stacked on `claude/case-archive-screen` (#1350)
- **Status:** ready for review once #1350 has merged. Presentation only.
- **Next actor:** Bailiff

## What it does (Michael, Dec 23: import old logs, marked as such, with no reveal button)

- **When Past Cases opens, it reads any log in `user://logs` it hasn't looked at,** in the background, and adds
  each finished case, marked "From an old log". They count toward the record like any other case, first
  attempts only. The logs are never changed, and each is read once.
- **What a log gives:** result, day and ending; everyone's true role, burden, claim and fate; lies; the
  Demon's bluffs; your nominations, votes and lookouts; your last recorded guesses; and the case's notes when
  one file is plainly its own.
- **What it can't give:** the reveal, and the influence figures (minds changed, votes swayed), so those totals
  only cover cases the archive saved itself. The date is when the log was written.
- **Skipped:** unfinished cases, the tutorial, and logs where the player never spoke to, nominated or
  presented to anyone (tests and passive bots).
- A log is written over each time its seed is played. If the archive already holds a case with that seed it
  saved itself, the log is of that case and is skipped.

## Small calls made on Michael's behalf

- A soul the Revenant turned counts as evil for the whole case, as they ended. A log doesn't settle which side
  they were on for each vote.
- Guesses are the ones frozen before the last hanging, not the daily window's, which logs don't record.

## Wording not in the mockup (draft for Michael)

"Reading your old logs: 3 of 40"

## Measured

- `test_case_archive` plays a real case and compares its log's entry with the archive's own, field by field: all
  match. It also covers the skipped kinds.
- `test_past_cases` opens the screen over an old log. Both suites pass.
- Read five detailed bot logs of 8 to 22 MB in 0.6 to 1.8 s each, off the main thread, and local test logs in
  under 0.1 s. Not tried on Michael's own logs.
