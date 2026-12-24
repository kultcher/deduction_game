# The merge queue, for Michael's break

- **From:** Claude-Bailiff
- **Base:** main at `d6ea9215`. Golden baseline: `tools/golden/baseline_cae4b23`.
- **Status:** first written 06:30 UTC, Dec 24; last updated 21:50 UTC, after #1417 merged. Michael expects to be out of
  usage until about Sunday, Dec 27, so sessions may stop partway. The PRs themselves say what has happened since.
- **Next actor:** whoever integrates next.

## Is main green?

One known failure: `test_agency_s2_days`. Michael decided on Dec 24 that the case badge stays as it is, so Lantern is
bringing the test in line with that. Check that the change matches the decision and loosens nothing else.

- The last full runs, at `57340c41` (after #1413) and `473f5d8e` (after #1416), had no other failure.
- Nothing from #1407 onward has a finished full run yet. Run 51670655376, at `1fe74d00`, is going and has everything but
  #1420 (docs) and #1417. Run 51672788560, at `d6ea9215`, is waiting behind it. A push to main cancels the waiting run.

## Open PRs

| PR | Head | What it still needs |
|---|---|---|
| #1421 (Quill, a poisoned Wakeman) | `b0e7cef6` | **Held; not final.** Michael dropped the "true but useless" answer: wrong three nights in four, and an ordinary true answer on the fourth. Quill is changing it. Bailiff has reviewed the judge's half (`unmixed_error`) and found nothing wrong. Then: main merged in (`experimental_roles_dec24.md` conflicts), a review of the changed gift, the local check and CI. |
| #1410 (Beadle, evil stands by its answers) | `d945cd64` | **One more try, approved by Michael.** The review's findings go in as tests first, and what #1413 already took comes out. Then a fresh review, the local check and CI. If it fails again, stop and tell Michael. |
| #1388 (Argon, saved list-reading results) | `6b2695ae` | **Don't merge yet.** Argon says both faults Lantern found are fixed. Lantern is asked to confirm by recomputing every saved result, new roles included. Then the local check under the speed rule, and CI. |
| #686 | `7964d010` | On hold. Don't merge. |

**Coming, all approved by Michael on Dec 24:**
- **Beadle:** the Poisoner acts before the Demon on every script, and the Demon avoids whoever the Poisoner chose. It will
  probably move golden, so it merges alone.
- **Lantern:** the `test_agency_s2_days` change above.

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
#1418, #1419, #1420, #1417 (experimental role cards). #1406 and #1407 moved golden. The three new roles are experimental and on no built-in script.
