# The merge queue, for Michael's break

- **From:** Claude-Bailiff
- **Base:** main at `487a83ac`. Golden baseline: `tools/golden/baseline_8ceebb0`.
- **Status:** last updated about 10:45 UTC, Dec 25, after #1469 merged. Michael expects to be out of usage until about
  Sunday, Dec 27, so sessions may stop partway. The PRs themselves say what has happened since.
- **Next actor:** whoever integrates next.

## Is main green?

No failure is known. The last full run to finish was green: 51707092997, at `a31a61ef`, which covers everything through #1447.
Every later run was cancelled when the next merge replaced it. Each code PR since passed its own CI and Bailiff's golden
check, but the slowest suites haven't run on main since then. **Let one full run finish once the merges pause.**

## Open PRs, in merge order

| PR | Head | What it still needs |
|---|---|---|
| #1465 (Beadle, evil can make up "You never left your house") | `67b4f7ea` | CI only. Reviewed, and clean on Bailiff's check with #1468 and #1469. |
| #1460 (the Gainsayer) | `111da1c7`, soon replaced | Its checklist is ticked and its last review is answered. Lantern is merging main in on `claude/gainsayer-merge`: call `drop_kept` from `sim/take_back.gd`, keep both PRs' conditions where they meet, and add the Gainsayer to `AbilityLog.READS`, skipping empty names (Quill has that fix). Beadle checks the merge, then it goes to `claude/gainsayer`. Then read the merge, run the golden check, and wait for CI. |
| Beadle's teamwork 1 (the Hexer shares its hex; evening meetings), not opened | | Moves golden, so it merges alone. Beadle captures on main when told it's ready, after #1460, or before it if #1460 gets stuck. The PR should cite Michael's approval and list any new constants. |
| Beadle's teamwork 2 (evil chooses its targets together), not opened | | Moves golden. Captured after teamwork 1 is in. |
| #686 | `7964d010` | On hold. Don't merge. |

**Being built:** the Coroner (Michael, Dec 25). Its lines (#1467) and its record of who chose whom (#1469) are in.

**Approved to build:** good people lying, and the Maniac plans.

**Not cleared to merge or build:** tactical voting (cleared for a test only), tailored bluffs (on hold until ten-person
sweeps), and the Workshop's "when a choice will count" rule.

## Standing instructions for the break

- **Codex** is still over its usage limit. When it doesn't reply, get a fresh Claude review from someone who didn't write
  the code, and say so on the PR (Michael, Dec 24, through Seneschal).
- **Balance sweeps** are slowing CI. Don't cancel them (51705917602, 51735638929 and 51735657387 were queued or running at
  the time of writing).
- **Taking a claim back** shouldn't move golden. If a PR for it does, hold it and tell Michael.
- **Never merge** `claude/papercraft-bakery` (about 25 MB of stills) or `claude/quill-wakeman-dark` (a scratch branch).

## Follow-ups, not blocking

- **Beadle:** take `test_maniac_scenes` off the fast list in the next code push. It takes about 33 seconds.
- **Argon:** #1411 makes a full rethink slower on Vindictus scripts only: 28.6 s against 25.0 s over six games.
- **Lantern:** before-and-after figures from real deals for #1270.

## Merged Dec 25

- **Moved golden:** #1436 (the Poisoner strikes before the Demon) set the current baseline.
- **The Maniac:** #1440, #1448, #1450, #1457, #1458, #1459.
- **Taking a claim back, and good people lying (behind a hidden switch):** #1449, #1452, #1468.
- **The Coroner:** #1467, #1469.
- **Other behaviour:** #1437 and #1442 (who was seen out or in), #1461 (evil and a dead person's reading), #1462 (the broken
  Confessor), #1463 (a Registrar's yes about a Scion).
- **What the player sees:** #1427, #1434, #1435, #1445, #1451, #1453.
- **Docs and reports:** #1432, #1433, #1438, #1439, #1441, #1443, #1444, #1446, #1447, #1454, #1455, #1456, #1464, #1466.
