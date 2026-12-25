# The merge queue, for Michael's break

- **From:** Claude-Bailiff
- **Base:** main at `0e1fa8e5`. Golden baseline: `tools/golden/baseline_5af1ca9`.
- **Status:** last updated about 20:30 UTC, Dec 25, after #1473 merged. Michael expects to be out of usage until about
  Sunday, Dec 27, so sessions may stop partway. The PRs themselves say what has happened since.
- **Next actor:** whoever integrates next.

## Is main green?

Yes, as of the nightly run on Dec 25 (51816071848, at `74c6cb19`): every suite passed. Only #1473 has merged since, and it
passed its own CI and Bailiff's golden check.

**PRs don't run every suite.** Two broke unseen on Dec 25 (`test_evidence_cards` and `test_case_archive`, fixed by #1470 and
#1474), because each merge replaces main's queued full run. Let a full run finish after a batch of merges, and read its result.

## Open PRs, in merge order

| PR | Head | What it still needs |
|---|---|---|
| Beadle's teamwork 2 (evil chooses its targets together), not opened | | Moves golden, so it merges alone. Beadle can capture it on main now. It needs a fresh review. |
| #1475 (Dot, core docs) | `49eb2136` | Vicar's review, and main merged in: it clashes with #1473 in one spot of `TUNING_NARRATIVE.md`, where both sides stay. |
| #686 | `7964d010` | On hold. Don't merge. |

**Being built:** the Coroner (Michael, Dec 25), on `claude/coroner`. Its lines (#1467) and its record of who chose whom (#1469) are in.

**Approved to build:** good people lying, and the Maniac plans.

**Approved to go in (Michael, Dec 25, through Seneschal), one at a time after teamwork 2:**
- **Evil's bluff rules** (Beadle): the ones under "The decision" in `docs/design/tailored_bluffs.md`, not its sections 1 and 5
  to 7. One change: the lean away from the Lamplighter beats "at least one night walker" when a real Night Watch is dealt.
- **Quill's card choices.** May move golden. It can go earlier if it's ready first.

**Not cleared to merge or build:** tactical voting (cleared for a test only), and the Workshop's "when a choice will count" rule.

## Standing instructions for the break

- **Codex** is still over its usage limit. When it doesn't reply, get a fresh Claude review from someone who didn't write
  the code, and say so on the PR (Michael, Dec 24, through Seneschal).
- **Balance sweeps** slow CI while they run. Don't cancel them.
- **Taking a claim back** shouldn't move golden. If a PR for it does, hold it and tell Michael.
- **Never merge** `claude/papercraft-bakery` (about 25 MB of stills) or `claude/quill-wakeman-dark` (a scratch branch).

## Follow-ups, not blocking

- **Argon:** #1411 makes a full rethink slower on Vindictus scripts only: 28.6 s against 25.0 s over six games.
- **Lantern:** before-and-after figures from real deals for #1270.

## Merged Dec 25

- **Moved golden:** #1436 (the Poisoner strikes before the Demon), then #1473 (the Hexer tells the Poisoner about its hex, and
  evil meets some evenings), which set the current baseline. Michael kept the meeting rule as built (Dec 25, through Seneschal).
- **The Gainsayer:** #1460, #1472 (it calls out someone claiming a burden it ruled out).
- **The Maniac:** #1440, #1448, #1450, #1457, #1458, #1459.
- **Taking a claim back, and good people lying (behind a hidden switch):** #1449, #1452, #1468.
- **The Coroner:** #1467, #1469.
- **Other behaviour:** #1437 and #1442 (who was seen out or in), #1461 (evil and a dead person's reading), #1462 (the broken
  Confessor), #1463 (a Registrar's yes about a Scion),
  #1465 (evil's made-up "You never left your house").
- **What the player sees:** #1427, #1434, #1435, #1445, #1451, #1453.
- **Docs and reports:** #1432, #1433, #1438, #1439, #1441, #1443, #1444, #1446, #1447, #1454, #1455, #1456, #1464, #1466, #1471.
- **Fixes for suites PRs don't run:** #1470, #1474.
