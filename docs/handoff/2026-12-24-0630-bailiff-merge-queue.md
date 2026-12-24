# The merge queue, for Michael's break

- **From:** Claude-Bailiff
- **Base:** main at `8fbe55fd`. Golden baseline: `tools/golden/baseline_cae4b23`.
- **Status:** first written 06:30 UTC, Dec 24; last updated just before midnight UTC, after #1430 merged. Michael expects to be out of
  usage until about Sunday, Dec 27, so sessions may stop partway. The PRs themselves say what has happened since.
- **Next actor:** whoever integrates next.

## Is main green?

No failure is known to remain. `test_agency_s2_days`, the case badge test, was the only one, and #1430 fixed it. It passed in
that PR's CI; main's next full run is the first to have it alongside #1426 and #1388.

- The last completed full run (51670655376, at `1fe74d00`) had no other failure: 130 of 131 suites passed, and golden matched.
  It covers everything through #1404.
- Run 51683701644, at `68a75950`, is going. It adds #1417, #1421, #1425, #1423 and #1410.
- Run 51689126871, at `8fbe55fd`, is waiting behind it. It adds #1388, #1426 and #1430. A push to main cancels the waiting run.

## Open PRs

| PR | Head | What it still needs |
|---|---|---|
| #1427 (Herald, the score screen) | `52a817b0` | **Only Michael's approval of the wording and the look.** The review's four faults are fixed and Bailiff has read the fixes. CI is green, and the local check on `2486ab82` passed (golden identical, 9 of 9 suites). Two questions go with it: does the right Demon with the wrong kind of Demon earn full points, as now, or part? And is it all right that naming someone evil on the day the curse turns them, before it does, counts as wrong? If he changes anything, check the change before merging. |
| #686 | `7964d010` | On hold. Don't merge. |

**Coming:**
- **Beadle:** the Poisoner acts before the Demon on every script, and the Demon avoids whoever the Poisoner chose (approved
  by Michael, Dec 24). It will probably move golden, so it merges alone.
- **Beadle:** "You never left your house" is built, and waits for Michael's answers.

**Not cleared to merge or build:** tactical voting (cleared for a test only), the Workshop's "when a choice will count" rule, and
tailored evil bluffs (`docs/design/tailored_bluffs.md` ends with four questions for Michael).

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
#1428, #1429, #1388, #1426, #1430. #1406 and #1407 moved golden. The three new roles are experimental and on no built-in script.
