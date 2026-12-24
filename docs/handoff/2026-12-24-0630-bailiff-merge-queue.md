# The merge queue, for Michael's break

- **From:** Claude-Bailiff
- **Base:** main at `0682b7d0`. Golden baseline: `tools/golden/baseline_484689b`.
- **Status:** first written 06:30 UTC, Dec 24; rewritten that evening, after #1411 merged. Michael expects to be out of
  usage until about Sunday, Dec 27, so sessions may stop partway. The PRs themselves say what has happened since.
- **Next actor:** whoever integrates next.

## Is main green?

One known failure: `test_agency_s2_days`. The test is right. When a case cites one card from a night's evidence, its
badge strengthens all of that night's evidence, including what clears the accused (found by Lantern). Seneschal is
putting the fix to Michael. Don't merge anything that loosens the test.

- The run at `fad9c30d` (after #1403) had no other failure when last read, with one group of suites still running.
- No full run has finished on anything merged after #1403. Each push to main cancels the run that's waiting, so read the
  newest one.

## Open PRs

| PR | Head | What it still needs |
|---|---|---|
| #1404 (Beadle and Lantern, Augur's rulings) | `cb52765e` | **Michael's answer:** how strongly the Demon avoids someone just poisoned, 4 (as built) or 2. Bailiff recommends 4. Beadle is merging main in (status doc conflict); then the local check and CI on that head. |
| #1410 (Beadle, evil stands by its answers) | `d945cd64` | **Stopped: Michael's answer** on one more try or dropping it (two-attempts rule). Beadle and Bailiff recommend one more try, with the review's findings written as tests first. The fallback is main's behaviour. |
| #1407 (Lantern, lying Veteran, two Sextons) | `06dc8700` | Approved by Michael. **Held until Seneschal says the Dec 24 sweeps have been read.** Then: merge main, capture golden twice (it moves seed 42), local check, CI, merge alone. |
| #1414 (Dot, core docs) | `e323df84` | Docs only. Two passages say second-hand movement reports are still to do; #1406 did them. Needs that fix and Vicar's review. |
| #1388 (Argon, saved list-reading results) | `5797c937` | **Don't merge this head.** The `_core_cache` key leaves out each claim's night, and needs `after_end`. Argon fixes, Lantern confirms, then review, CI and the local check. |
| #686 | `7964d010` | On hold. Don't merge. |

## Standing instructions for the break

- **Codex** reached its usage limit about 10:05 UTC on Dec 24. When it doesn't reply, get a fresh Claude review from
  someone who didn't write the code, and say so on the PR (Michael, Dec 24, through Seneschal). Those reviews have found
  real faults that reading the diff alone missed.
- **GitHub sometimes marks a PR as conflicting when git merges it cleanly.** It happened to #1408 and #1411 after a
  branch they contained had merged. Merging main into the PR clears it.
- **Balance sweeps:** don't cancel the Dec 24 ones, or the Friendly/Spiteful sweep (run 51016918655).
- **Never merge** `claude/papercraft-bakery` (about 25 MB of stills) or `claude/quill-wakeman-dark` (a scratch branch).

## Follow-ups, not blocking

- **Herald:** five places still know only the Night Watch, not the Wakeman: `game/card_model.gd:115` and `:156`,
  `ui/murder_tag.gd:63`, `ui/workshop_card_layout.gd:207`, `workshop/reason_attribution_whys.gd:226`.
- **Argon:** #1411 makes a full rethink slower on Vindictus scripts only: 28.6 s against 25.0 s over six games.
- **Lantern:** before-and-after figures from real deals for #1270.
- **Michael:** wording for the experimental roles (`docs/design/experimental_roles_wording.md`).

## Merged Dec 24

#1399, #1400, #1376, #1402, #1403, #1405, #1412, #1409 (the Vindictus), #1401 (the Diviner), #1406, #1413, #1408 (the
Wakeman), #1411. Only #1406 moved golden. The three new roles are experimental and on no built-in script.
