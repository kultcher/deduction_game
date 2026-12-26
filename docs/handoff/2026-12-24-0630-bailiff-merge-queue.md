# The merge queue, for Michael's break

- **From:** Claude-Bailiff
- **Base:** main at `473fc0cb`. Golden baseline: `tools/golden/baseline_3c93fda`.
- **Status:** last updated about 19:15 UTC, Dec 26, after #1490 merged. Michael expects to be out of usage until about
  Sunday, Dec 27, so sessions may stop partway. The PRs themselves say what has happened since.
- **Next actor:** whoever integrates next.

## Is main green?

Yes, as of `d1998f86` (run 51876412075). Since then #1477, #1479, #1480, #1483, #1487, #1488, #1489, #1490, #1491, #1492, #1493 and #1494 have merged.
Each passed its own CI, and all but #1487 and #1494 (presentation) Bailiff's local check. Main's full run on `81a2fb79` (run 51984111257) was still going; it covers
everything up to #1492. The run on `473fc0cb` (51994716305) is queued behind it and covers the rest. Read both results.

**PRs don't run every suite.** Two broke unseen on Dec 25 (`test_evidence_cards` and `test_case_archive`, fixed by #1470 and
#1474), because each merge replaces main's queued full run. Let a full run finish after a batch of merges, and read its result.

## Open PRs, in merge order

| PR | Head | What it still needs |
|---|---|---|
| #1486 (Beadle, evil's bluff rules; **moves golden**, new baseline `baseline_c227cc2`) | `b55b3deb` | Approved (Michael, Dec 26). Of the 119 suites CI skips, one still fails: `test_agency_s2_days`, on a deal nobody had vetted (seed 100105). Lantern is deciding whether it's a fault or the suite's rule. Beadle then merges main in, captures golden once more and pushes once. Check the test-only fixes hide nothing. |
| #1485 (Dot, core docs) | `e2608b10` | Corrected, no clash with main, docs check green. Lantern and Beadle are checking the new text; merge when both agree. |
| #1496 (Quill, private showings and card answers) | `5cdc9e64` | **Held; don't merge this version.** It can undo ground another case won and charge twice for the same ground, and its private test passes without the fix. Quill is measuring how much the gap matters, and leans towards counting private movement for the case and its own versions only. The figures go to Michael. |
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

- **The no-art build (#1494):** export again from main and run `tools/check_no_art_pack.py` before sending one out. The Windows build hasn't been opened on Windows.
- **Argon:** #1411 makes a full rethink slower on Vindictus scripts only: 28.6 s against 25.0 s over six games.
- **Lantern:** before-and-after figures from real deals for #1270.

## Merged Dec 26

#1477, #1480, #1479 (card choices, the risk wording, the end-of-game line), #1483 (Maniac beside the Hexer), #1484 (changelog), #1487 (the map
darkens with each death), #1488 (faster card answers), #1491 (a duty reason weighs only its own part), #1492 (Maniac beside two Demons),
#1489 (card answers charged once), #1493 (a wrong answer's limit in rarer cases), #1494 (a version without the AI art), #1495 (Coroner and Registrar docs),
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
