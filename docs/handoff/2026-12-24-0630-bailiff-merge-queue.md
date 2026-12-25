# The merge queue, for Michael's break

- **From:** Claude-Bailiff
- **Base:** main at `ce8bab76`. Golden baseline: `tools/golden/baseline_cae4b23`.
- **Status:** first written 06:30 UTC, Dec 24; last updated just after midnight UTC, Dec 25, after #1427 merged. Michael expects to be out of
  usage until about Sunday, Dec 27, so sessions may stop partway. The PRs themselves say what has happened since.
- **Next actor:** whoever integrates next.

## Is main green?

No failure is known to remain. `test_agency_s2_days`, the case badge test, was the only one, and #1430 fixed it. It passed in
that PR's CI.

- The last completed full run (51683701644, at `68a75950`, before #1430) failed only that test: 130 of 131 suites passed, and golden
  matched. It covers everything through #1410.
- Run 51694866979, at `ce8bab76`, is going. It adds #1388, #1426, #1430, #1433 and #1427.

## Open PRs

| PR | Head | What it still needs |
|---|---|---|
| #1434 (Herald, conversation options on the Steam Deck) | `bb5c1298` | **Don't merge: it can crash the game.** At some window sizes the options and their scrollbar resize each other for ever (`_share_height` in `ui/day_conversation_view.gd`). Bailiff sent Herald the cause and a fix that worked in a copy. Then a check of the fix, CI, and **Michael seeing the picture**, since the dialogue paper gets shorter on small screens. |
| #686 | `7964d010` | On hold. Don't merge. |

**Coming:**
- **Beadle:** the Poisoner acts before the Demon on every script, and the Demon avoids whoever the Poisoner chose (approved
  by Michael, Dec 24). It will probably move golden, so it merges alone.
- **Beadle:** "You never left your house". Michael has answered (`docs/design/smarter_evil.md` 3.8).

- **Beadle:** evil's bluffs, chosen to help evil (decided Dec 24, `docs/design/tailored_bluffs.md`). It moves golden, so it
  merges alone too.

**Not cleared to merge or build:** tactical voting (cleared for a test only), and the Workshop's "when a choice will count" rule.

## Standing instructions for the break

- **Codex** reached its usage limit about 10:05 UTC on Dec 24. When it doesn't reply, get a fresh Claude review from
  someone who didn't write the code, and say so on the PR (Michael, Dec 24, through Seneschal). Those reviews have found
  real faults that reading the diff alone missed.
- **GitHub sometimes marks a PR as conflicting when git merges it cleanly.** It happened to #1408 and #1411 after a
  branch they contained had merged. Merging main into the PR clears it.
- **Balance sweeps:** two start about 02:00 UTC on Dec 25. Don't cancel them, the Dec 24 ones, or the Friendly/Spiteful sweep (run 51016918655).
- **Never merge** `claude/papercraft-bakery` (about 25 MB of stills) or `claude/quill-wakeman-dark` (a scratch branch).

## Follow-ups, not blocking

- **Argon:** #1411 makes a full rethink slower on Vindictus scripts only: 28.6 s against 25.0 s over six games.
- **Lantern:** before-and-after figures from real deals for #1270.

## Merged Dec 24

#1399, #1400, #1376, #1402, #1403, #1405, #1412, #1409 (the Vindictus), #1401 (the Diviner), #1406, #1413, #1408 (the
Wakeman), #1411, #1415, #1416 (which includes #1414), #1407, #1404 (the Augur),
#1418, #1419, #1420, #1417 (experimental role cards), #1421 (the poisoned Wakeman), #1422, #1424, #1425, #1423, #1410,
#1428, #1429, #1388, #1426, #1430, #1431. Dec 25: #1432, #1433 (sweep tables), #1427 (the score screen). #1406 and #1407 moved golden. The three new roles are experimental and on no built-in script.
