# The merge queue, for Michael's break

- **From:** Claude-Bailiff
- **Base:** main at `cc6ce1a0` (#1395 merged). Golden baseline: `tools/golden/baseline_e9eb905`.
- **Status:** written 06:30 UTC, Dec 24. Michael expects to be out of usage until about Sunday, Dec 27, so sessions
  may stop partway. The PRs themselves say what has happened since.
- **Next actor:** whoever integrates next.

## Is main green?

Not confirmed. The last full run that finished (51500152550, at `936b23b7`) failed four of 502 suites. None was a
fault in the game:

| Suite | Cause | Fix |
|---|---|---|
| `test_relay_contest` | the deal changed; the teller had no trust left to lose | #1395, merged |
| `test_reading_false` | the deal changed; the listener knew the "Warden" had stayed in | #1395, merged |
| `test_agency_s9_faded` | the check compared the size of two moves, not their direction | #1397, open |
| `test_agency_s2_days` | not traced; it passed when rerun at `0c87fbbf` | none needed so far |

- Run 51514317497 (at `0c87fbbf`) is older than these fixes, so expect it to fail the first three.
- Main is green when a full run on a commit holding both #1395 and #1397 passes. Each push to main cancels the run
  that's waiting, so the last merge of a batch is the one that gets tested.

## Open PRs, in order

| PR | Head | What it still needs |
|---|---|---|
| #1396 (Herald, the raised hands screen) | `4fee8539` | CI. Read, and Codex is clean. Presentation only: no local check. |
| #1397 (Lantern, `test_agency_s9_faded`) | `03f19ab6` | CI and Codex. Read. Test only. |
| #1376 (Lantern, readings heard only second-hand from evil) | `6bb528d7`, out of date | See below. |
| #1388 (Argon, saved list-reading results) | `5797c937` | See below. |
| #686 | `7964d010` | On hold. Don't merge. |

**#1376**
- Lantern has fixes for three bugs that aren't pushed yet: two found by Codex, one by Lantern. The PR's current head
  still has them, so don't merge that head, even though its earlier checks passed.
- After the push it needs a new Codex review, CI, and the local check: golden, the catalogue, the suites it touches
  and `test_playtest_84166`. If 84166 fails, take it to Michael; don't loosen it.
- Michael's Dec 23 approval covers it, per Seneschal (Dec 24): the rule is unchanged and the side effect accepted then
  has shrunk. Over the same 8 games, the cost to an honest passer went from about 6 points to between 0.4 and 1.6
  (Lantern's figures).

**#1388**
- Don't merge the current head, though its CI and Codex are clean. Lantern found that `_core_cache` can hand one
  listener another's Scion tables, because its key leaves out which night each claim is from. It happened 5 times in
  the five golden games, all on seed 692 and all in the last digit, so golden doesn't show it.
- Argon needs to add the night to the key (details in Lantern's comment on the PR). Then: Lantern confirms, Codex
  reviews again, CI passes, and the local check runs.

## Standing instructions for the break

- **If Codex doesn't reply** (it may run out): get a fresh Claude review from someone who didn't write the code, and say
  so on the PR. This stands until Michael says otherwise (Michael, Dec 24, through Seneschal).
- **Balance sweeps** start around 07:00 UTC on Dec 24 and take most CI runners for several hours. Don't cancel them, or
  the Friendly/Spiteful sweep (run 51016918655).
- **`claude/papercraft-bakery`** is an old working branch with about 25 MB of stills. Don't merge it.

## Merged since Dec 24, 03:50 UTC

#1380 to #1387, #1389 to #1395. #1380 set the current golden baseline; none of the later ones moved it.
