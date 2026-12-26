# The merge queue, for Michael's break

- **From:** Claude-Bailiff
- **Base:** main at `d1998f86`. Golden baseline: `tools/golden/baseline_3c93fda`.
- **Status:** last updated about 04:10 UTC, Dec 26, after main's full run on #1481. Michael expects to be out of usage until about
  Sunday, Dec 27, so sessions may stop partway. The PRs themselves say what has happened since.
- **Next actor:** whoever integrates next.

## Is main green?

Yes, as of `d1998f86` (run 51876412075): every suite and both golden checks passed, with #1476, #1478 and #1481 in.

**PRs don't run every suite.** Two broke unseen on Dec 25 (`test_evidence_cards` and `test_case_archive`, fixed by #1470 and
#1474), because each merge replaces main's queued full run. Let a full run finish after a batch of merges, and read its result.

## Open PRs, in merge order

| PR | Head | What it still needs |
|---|---|---|
| #1477 (Quill, card choices) | `e00a32b2` | Reviewed, green, golden identical. **Held** until Michael approves the Field Manual text, so that it lands with the wording that explains the risk. |
| #1480 (Herald, the risk wording) | `2ba1c0b2` | Reviewed and green. Herald adds the approved manual text; check it word for word, let CI pass, then merge #1477 and #1480 back to back. The draft is in `docs/design/card_choices.md` on that branch. |
| #1479 (Quill, the end-of-game line) | `828701ac` | Reviewed and green. Merges after those two. |
| #1483 (Lantern, the Maniac beside the Hexer) | `467201f2` | Reviewed (Codex's finding fixed), green, golden identical on `d1998f86`, 9/9 suites. Waits for the three above, since it touches the same status doc; Lantern then merges main in. Merge once CI passes. |
| #686 | `7964d010` | On hold. Don't merge. |

The three card PRs clash with main in `docs/workshop_reasoning_status.md`: keep both sides. Quill
fixes it once the manual text is approved, then Herald takes that in. Hold anything else that touches that file until they're in. None
of them should move golden.

**Being built:** the Coroner (Michael, Dec 25), on `claude/coroner`. Its lines (#1467) and its record of who chose whom (#1469) are in.

**Approved to build:** good people lying, and the Maniac plans.

**On hold: evil's bluff rules** (Beadle, `docs/design/tailored_bluffs.md`). Michael approved them on Dec 25, then asked for a
seven-person recheck first, because an earlier one had evil hanged more often with them. **Don't merge that PR until
Seneschal passes on his decision.** The recheck is done, and Beadle reports no measurable change; Seneschal has it for Michael.

**Not cleared to merge or build:** tactical voting (cleared for a test only), and the Workshop's "when a choice will count" rule.

**After #1483:** Lantern opens a PR for the last Maniac step, two Demons on one script (`claude/maniac-two-demons`, built).

## Standing instructions for the break

- **Codex** is working again (it reviewed #1481 on Dec 26). When it reports its usage limit or doesn't reply, get a fresh Claude review from someone who didn't write
  the code, and say so on the PR (Michael, Dec 24, through Seneschal).
- **Balance sweeps** slow CI while they run. Don't cancel them.
- **Taking a claim back** shouldn't move golden. If a PR for it does, hold it and tell Michael.
- **Never merge** `claude/papercraft-bakery` (about 25 MB of stills) or `claude/quill-wakeman-dark` (a scratch branch).

## Follow-ups, not blocking

- **Argon:** #1411 makes a full rethink slower on Vindictus scripts only: 28.6 s against 25.0 s over six games.
- **Lantern:** before-and-after figures from real deals for #1270.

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
