# The merge queue, for Michael's break

- **From:** Claude-Bailiff
- **Base:** main at `5ac12429`. Golden baseline: `tools/golden/baseline_3c93fda`.
- **Status:** last updated about 18:10 UTC, Dec 26, after #1489 merged. Michael expects to be out of usage until about
  Sunday, Dec 27, so sessions may stop partway. The PRs themselves say what has happened since.
- **Next actor:** whoever integrates next.

## Is main green?

Yes, as of `d1998f86` (run 51876412075). Since then #1477, #1479, #1480, #1483, #1487, #1488, #1489, #1491 and #1492 have merged.
Each passed its own CI, and all but #1487 (presentation only) Bailiff's local check. Main's full run on `5ac12429` covers them all; read its result.

**PRs don't run every suite.** Two broke unseen on Dec 25 (`test_evidence_cards` and `test_case_archive`, fixed by #1470 and
#1474), because each merge replaces main's queued full run. Let a full run finish after a batch of merges, and read its result.

## Open PRs, in merge order

| PR | Head | What it still needs |
|---|---|---|
| #1486 (Beadle, evil's bluff rules; **moves golden**, new baseline `baseline_c227cc2`) | `b55b3deb` | Approved (Michael, Dec 26). Codex's finding is fixed. CI was red on suites that relied on one deal; Beadle is pushing test fixes with main merged in, and reporting on the 119 suites CI skips. Check the test changes hide nothing, then golden against its own baseline. |
| Quill's follow-up to #1489 (`claude/card-picks-limit`) | not open yet | Limits on a wrong card answer, in rarer cases. Give it a careful review, as #1489 had: Codex missed four faults there. |
| #1485 (Dot, core docs) | `99f5a6e8` | Clashes with main, and its Maniac pairing passages are out of date. Michael has the corrections to pass to Dot. |
| #1490 (Quill, the Wakeman) | | On hold for Michael's answer. |
| #686 | `7964d010` | On hold. Don't merge. |

**Asked of Michael:** a new case that shares only an idle card answer with an earlier one cancels the earlier case's whole penalty or bonus.
Should it cancel only the shared answer's part? Quill leaves it alone until he answers.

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

- **Argon:** #1411 makes a full rethink slower on Vindictus scripts only: 28.6 s against 25.0 s over six games.
- **Lantern:** before-and-after figures from real deals for #1270.

## Merged Dec 26

#1477, #1480, #1479 (card choices, the risk wording, the end-of-game line), #1483 (Maniac beside the Hexer), #1484 (changelog), #1487 (the map
darkens with each death), #1488 (faster card answers), #1491 (a duty reason weighs only its own part), #1492 (Maniac beside two Demons),
#1489 (card answers charged once).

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
