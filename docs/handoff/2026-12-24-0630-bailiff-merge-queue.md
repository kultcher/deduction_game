# The merge queue, for Michael's break

- **From:** Claude-Bailiff
- **Base:** main at `0bb9fcfd`. Golden baseline: `tools/golden/baseline_f261ae6`.
- **Status:** last updated about midnight UTC, Dec 26, after #1509 merged. Michael expects to be out of usage until about
  Sunday, Dec 27, so sessions may stop partway. The PRs themselves say what has happened since.
- **Next actor:** whoever integrates next.

## Is main green?

Yes, up to #1497 (`6d101e25`, run 51999322783, every group green). Run 52013190159 on `dad8605d` failed no suite, but its fourth group hit the two-hour limit with
17 suites unrun. The cause and the fix are in `2026-12-26-2358-bailiff-ci-suite-times.md`. Run 52026944407 on `0bb9fcfd` covers everything merged since; until the fix is in, it may
run out of time the same way. Each code change passed its own CI and, where it touched the simulation, Bailiff's local check.

**PRs don't run every suite.** Two broke unseen on Dec 25 (`test_evidence_cards` and `test_case_archive`, fixed by #1470 and
#1474), because each merge replaces main's queued full run. Let a full run finish after a batch of merges, and read its result.

## Open PRs, in merge order

| PR | Head | What it still needs |
|---|---|---|
| #1510 (Quill, Lesser Evils, the starter script) | `c5a92a9d` | Read and sound, Codex clean. CI and the local check are running; Herald's New Case screen waits on it. |
| #1511 (Quill, a rumour naming nobody turned the card scoring off) | `2f542fca` | Read and sound. Quill is merging main in (a conflict in `workshop_reasoning_status.md`). Then Codex, CI and a local check. |
| #686 | `7964d010` | On hold. Don't merge. |

**Asked of Michael:** whether the Seer may be on every Dynamic script while experimental Townsfolk is unticked (Bailiff recommends yes).

**Being checked:** whether evil's bluff rules (#1486, merged) help evil more than Michael was told. On the same 100 bot deals good won 39 without them and 26 with them (20 deals went
to evil, 7 to good); 437 earlier seven-person deals showed nothing. Beadle is playing 120 more ten-person deals each way and reports all of them. Nothing changes until Michael has seen
the result. Then "no measurable difference" in `docs/design/tailored_bluffs.md` and `BACKLOG_COMPLETED.md` needs correcting.

**Being built:** the Coroner (Michael, Dec 25), on `claude/coroner`. Its lines (#1467) and its record of who chose whom (#1469) are in.

**Approved to build:** good people lying. The Maniac plan is finished (#1492).

**Not cleared to merge or build:** tactical voting (cleared for a test only), and the Workshop's "when a choice will count" rule.

## Standing instructions for the break

- **Codex** is working again (it reviewed #1481 on Dec 26). When it reports its usage limit or doesn't reply, get a fresh Claude review from someone who didn't write
  the code, and say so on the PR (Michael, Dec 24, through Seneschal).
- **Balance sweeps** slow CI while they run. Don't cancel them.
- **Taking a claim back** shouldn't move golden. If a PR for it does, hold it and tell Michael.
- **Never merge** `claude/papercraft-bakery` (about 25 MB of stills) or `claude/quill-wakeman-dark` (a scratch branch).

## Follow-ups, not blocking

- **The no-art build (#1494):** export again from main and run `tools/check_no_art_pack.py` before sending one out. Michael has run it on Windows with no problems in a short test.
- **Argon:** #1411 makes a full rethink slower on Vindictus scripts only: 28.6 s against 25.0 s over six games.
- **Lantern:** before-and-after figures from real deals for #1270.

## Merged Dec 26

#1477, #1480, #1479 (card choices, the risk wording, the end-of-game line), #1483 (Maniac beside the Hexer), #1484 (changelog), #1487 (the map
darkens with each death), #1488 (faster card answers), #1491 (a duty reason weighs only its own part), #1492 (Maniac beside two Demons),
#1489 (card answers charged once), #1493 (a wrong answer's limit in rarer cases), #1494 (a version without the AI art), #1495 (Coroner and Registrar docs),
#1502 (new names for five townsfolk and the town; **moved golden** in its wording only, `baseline_f261ae6`), #1498 (faster Maniac judging), #1499 (Monitor, Magistrate and
Registrar), #1500 (a wrong card answer always costs something), #1501 and #1503 (backlog and design notes),
#1505 (the string board; Michael approved its two lines), #1506 (Dynamic scripts can allow experimental roles), #1507 (Past Cases' totals use the new names), #1508 (the Clerk's
role doc), #1509 (the snip when a string is cut), #1485 (core docs), #1486 (evil's bluffs suit the case; **moved golden**, `baseline_c227cc2`), #1496 (a new case takes over only the card answers it repeats, and private
showings count; Michael, Dec 26), #1497 (test only),
#1490 (whom the Wakeman says it didn't see; Michael approved the floor and the rule, Dec 26, through Seneschal).

## Merged Dec 25

- **Moved golden:** #1436 (the Poisoner strikes before the Demon), then #1473 (the Hexer tells the Poisoner about its hex, and
  evil meets some evenings), then #1476 (evil
  chooses its targets together), which set the current baseline. Michael kept the meeting rule as built (Dec 25, through Seneschal).
- **The Gainsayer:** #1460, #1472 (it calls out someone claiming a burden it ruled out).
- **The Maniac:** #1440, #1448, #1450, #1457, #1458, #1459, #1478 and #1481 (beside a Breathstealer
  or a Vindictus; merged Dec 26 UTC).
- **Taking a claim back, and good people lying (behind a hidden switch):** #1449, #1452, #1468.
- **The Coroner:** #1467, #1469.
- **Other behaviour:** #1437 and #1442 (who was seen out or in), #1461 (evil and a dead person's reading), #1462 (the broken
  Confessor), #1463 (a Registrar's yes about a Scion),
  #1465 (evil's made-up "You never left your house").
- **What the player sees:** #1427, #1434, #1435, #1445, #1451, #1453.
- **Docs and reports:** #1432, #1433, #1438, #1439, #1441, #1443, #1444, #1446, #1447, #1454, #1455, #1456, #1464, #1466, #1471, #1475, #1482.
- **Fixes for suites PRs don't run:** #1470, #1474.
