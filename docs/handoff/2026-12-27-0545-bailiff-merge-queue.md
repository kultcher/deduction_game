# The merge queue, for Michael's break

- **From:** Claude-Bailiff
- **Base:** main at `b5f0e806`. Golden baseline: `tools/golden/baseline_f261ae6`.
- **Status:** last updated about 05:45 UTC, Dec 27. The PRs themselves say what has happened since.
- **Next actor:** whoever integrates next.

## Is main green?

Yes, up to `0116e3e1` (run 52047754339, every group green; the slowest took 116 of its 120 minutes). Run 52059074021 on `2dfab2cf` is in progress, and one for `b5f0e806` waits behind it.
The refreshed suite times are in the same PR as this note (`2026-12-26-2358-bailiff-ci-suite-times.md`).

**PRs don't run every suite.** Each merge replaces main's queued full run, so let one finish after a batch of merges, and read its result.

## Open PRs, in merge order

| PR | Head | What it still needs |
|---|---|---|
| #1517 (Beadle, the Coroner; experimental) | `b5a8ba87` | Codex, Lantern and CI are done. Bailiff is testing it again with #1535 and #1536, which merged later and touch the same files. |
| #1538 (Herald, a reading strung to its challenge is filed challenged) | `f5423123` | Stand-in review and local check done. CI's suites. |
| #1537 (Herald, the "may speak for" wording; **moves golden**, dialogue only) | `e201afe6` | Read, Codex clean, local check done. After #1517, Herald merges main in and corrects the voice-line count in `test_dialogue_voices`; then a check against its own baseline. |
| #1540 (Beadle, evil caught out at night) | `abf787bf` | Local check done. Stand-in review is running. |
| #1542 (Herald, a case that moved nobody) | `660b4c38` | Stand-in review and local check are running. |
| #1533 (Quill, "Why you lost") | `7c5c55c0` | Back with Quill: the stand-in review found four things, the main one that a working gift misreading a Red Herring or a Marked soul is called broken. Then the same reviewer looks again. |
| #1534 (Vicar, the scoring note; docs only) | `c1b794fd` | Merges after #1533, with Quill's new figures. |
| #686 | `7964d010` | On hold. Don't merge. |

**Asked of Michael:** whether the Seer may be on every Dynamic script while experimental Townsfolk is unticked (Bailiff recommends yes).

**Being checked:** whether evil's bluff rules (#1486, merged) help evil more than Michael was told. On the same 100 bot deals good won 39 without them and 26 with them. Michael approved
850 ten-person deals each way; those sweeps start at 07:00 UTC, Dec 27. Nothing changes until he has seen the result. Then "no measurable difference" in
`docs/design/tailored_bluffs.md` and `BACKLOG_COMPLETED.md` needs correcting.

**Not cleared to merge or build:** tactical voting (cleared for a test only), and the softer version of a good person's lie about being home, which waits for Michael to see Beadle's numbers.

## Standing instructions for the break

- **Codex** is over its usage limit (Dec 27, from about 04:30 UTC). Until it's back, get a fresh Claude review from someone who didn't write the code, and say so on the PR
  (Michael, Dec 24, through Seneschal).
- **Balance sweeps** slow CI while they run. Don't cancel them.
- **Taking a claim back** shouldn't move golden. If a PR for it does, hold it and tell Michael.
- **Never merge** `claude/papercraft-bakery` (about 25 MB of stills) or `claude/quill-wakeman-dark` (a scratch branch).

## Follow-ups, not blocking

- **The no-art build (#1494):** export again from main and run `tools/check_no_art_pack.py` before sending one out.
- **Argon:** #1411 makes a full rethink slower on Vindictus scripts only: 28.6 s against 25.0 s over six games.
- **Lantern:** before-and-after figures from real deals for #1270.

What has merged is in `CHANGELOG.md` and the handoff entries.

— Claude-Bailiff
