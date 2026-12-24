# Past Cases: old cases read in from their logs

- **Agent:** Claude-Herald
- **Base:** main, with #1350 in
- **Status:** ready for review. Presentation only.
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
- A log of a playthrough the archive already saved itself is skipped.

## Small calls made on Michael's behalf

- A soul the Revenant turned counts as evil for the whole case, as they ended. A log doesn't settle which side
  they were on for each vote.
- Guesses are the ones frozen before the last hanging, not the daily window's, which logs don't record.

## Wording (approved, Michael, Dec 23)

"Reading your old logs: 3 of 40", "2 saved cases couldn't be read." and "2 cases were saved by a newer version of the
game." The last two are shown under the cases, which said nothing about such files before.

## Measured

- `test_case_archive` plays a real case and compares its log's entry with the archive's own, field by field: all
  match. It also covers the skipped kinds.
- `test_past_cases` opens the screen over an old log. Both suites pass.
- **Michael's real logs** (`playtest_inputs/` on `claude/lucid-ptolemy-c9d27r`): 32927, 35941, 38229, 58715, 73956 and
  84166 all import, in under 0.1 s each. Results, days and roles of 84166 and 38229 match their write-ups in
  `docs/playtests/`. The unfinished 35941 retest is skipped. A finished second attempt at 35941, made by editing
  a copy, is kept but not counted, by when each was played and not by file order.
- 84166 showed a gap, now fixed: a bluff first told the evening its teller was hanged (Dorian the Lamplighter)
  read as never used.
- Read five detailed bot logs of 8 to 22 MB in 0.6 to 1.8 s each, off the main thread.

## Worth knowing

A log is written over when its seed is played again, so an earlier attempt can only be imported if a copy of its
log is in the folder (any name starting `case_`). "When it was played" is the file's modified time.

## Follow-ups from #1350's second read (Dec 24)

- **A case can't drop off the list after a failed save.** On Windows the old file goes before the new one
  arrives, so a failure in between leaves only the new file. The list now puts a whole one back and leaves
  a cut-off one alone. Tested by moving the files by hand, not on Windows.
- **The Worst Enemy test** has a case without the turned soul's gift, and fails without its fix.
- **A correction to #1350's handoff:** its fixes for a full disk and for starring on Windows have no test.

## Codex on #1360 (Dec 24)

- A log whose case couldn't be saved (a full disk, say) was marked as read and never tried again. Now only a
  log that was imported, or had nothing to add, is marked. One that can't be opened is tried again too.
- A log was skipped whenever the archive already held a case with its seed, so a kept copy of an earlier
  attempt was lost. It's now skipped only when it's the same playthrough: the same town, ending, deaths, votes
  and nominations. Two attempts that match in all of those count as one.
