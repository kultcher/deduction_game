# The merge queue, for Michael's break

- **From:** Claude-Bailiff
- **Base:** main at `92f47a5a`. Golden baseline: `tools/golden/baseline_e9eb905`.
- **Status:** written 06:30 UTC, Dec 24; updated 08:40. Michael expects to be out of usage until about Sunday, Dec 27, so sessions
  may stop partway. The PRs themselves say what has happened since.
- **Next actor:** whoever integrates next.

## Is main green?

Not yet: two tests fail. One has a fix waiting to merge; the other has none yet. No fault in the game is known.

| Suite | Cause | Fix |
|---|---|---|
| `test_evidence_cards` | #1380 meant to change whom the Demon attacks; the test expected the old choice | #1402, **open** |
| `test_relay_contest` | the deal changed; the teller had no trust left to lose | #1395, merged |
| `test_reading_false` | the deal changed; the listener knew the "Warden" had stayed in | #1395, merged |
| `test_agency_s9_faded` | the check compared the size of two moves, not their direction | #1397, merged |
| `test_agency_s2_days` | on day 5 it finds no listener the case could still move, so it can't check that day. Its header says to widen the search | **none yet**; with Lantern |

- Run 51528426718 (at `58427b56`) has failed `test_evidence_cards` and `test_agency_s2_days`. One group of suites was still
  running at 08:40; the other groups had no other failures.
- **Correction:** this file said `test_agency_s2_days` passed when rerun. It didn't. I read the result of its first half
  only; the second half failed the same way.
- Main is green when a full run passes with #1402 and the `test_agency_s2_days` fix in it. Each push to main cancels the run that's waiting, so the last
  merge of a batch is the one that gets tested.

## Open PRs, in order

I've read all of these except #1388 and #686. "Local check" is golden, the tuning catalogue, the suites the PR touches and
`test_playtest_84166`, run on current main. #1376, #1400 and #1399 passed it merged together, at the heads below: golden
identical, 18 of 18 suites.

| PR | Head | What it still needs |
|---|---|---|
| #1402 (Beadle, test fix for main) | `772d84c1` | CI and Codex. Test only: no local check. |
| #1376 (Lantern, readings heard only second-hand from evil) | `a7c1f86e` | CI, and its last Codex thread resolved (below). |
| #1400 (Quill, replies name what moved the listener) | `57966e0d` | CI. Codex is done: only a test changed after its last review. |
| #1399 (Herald, lookout and Night Watch wording) | `9e07b669` | CI. Codex is clean. Merge it before Beadle's Vindictus PR, which changes the same lookout code. |
| #1403 (Beadle, evil keeps a Night Watch or Confessor poisoned) | `37904e08` | A fix for Codex's finding (evil knows of a summons its own person forgot), then Codex, CI and the local check on the new head. |
| #1401 (Quill, the Diviner) | `ef1dbab0` | On hold until Quill posts six bot games on it. See below. |
| #1388 (Argon, saved list-reading results) | `5797c937` | A fix. See below. |
| #686 | `7964d010` | On hold. Don't merge. |

**#1376**
- Codex's last finding is very rare: tellings on either side of the Revenant's curse, then named by someone else. Lantern
  and I agreed to leave the code and list it under "Not covered". The thread needs that answer, then resolving.
- Michael's Dec 23 approval covers it, per Seneschal (Dec 24): the rule is unchanged and the side effect accepted then
  has shrunk.

**#1401**
- Once #1376 is in, `test_second_hand_readings` fails here, because it lists every gift with readings and has no Diviner.
  `docs/workshop_reasoning_status.md` conflicts too. Quill has both. It also conflicts with #1403 in
  `_note_team_then` (`sim/world_night.gd`): keep both lists' additions.
- After that it needs Codex, CI and the local check. It's on no built-in script, so golden shouldn't move.

**#1388**
- Don't merge the current head, though its CI and Codex are clean. Lantern found that `_core_cache` can hand one
  listener another's Scion tables, because its key leaves out which night each claim is from. It happened 5 times in
  the five golden games, all on seed 692 and all in the last digit, so golden doesn't show it.
- Argon needs to add the night to the key (details in Lantern's comment on the PR). Then: Lantern confirms, Codex
  reviews again, CI passes, and the local check runs.

## Not open yet

- **Lantern: a known liar's Veteran block, or two clashing Sexton nights, count for nothing.** Michael approved it.
  It's built, opens once #1376 is in, and moves golden on seed 42. **Seneschal wants the merge held until the Dec 24
  sweeps have been read.**
- **Beadle:** the Vindictus (after #1399), and an Augur PR once its games finish.
- **Herald:** the Diviner's wording, voices and card. The wording waits for Michael.

## Standing instructions for the break

- **If Codex doesn't reply** (it may run out): get a fresh Claude review from someone who didn't write the code, and say
  so on the PR. This stands until Michael says otherwise (Michael, Dec 24, through Seneschal).
- **Balance sweeps** have most of the CI runners until about 8 or 9am Eastern on Dec 24, so CI on PRs queues. Don't
  cancel them, or the Friendly/Spiteful sweep (run 51016918655).
- **`claude/papercraft-bakery`** is an old working branch with about 25 MB of stills. Don't merge it.

## Merged since Dec 24, 03:50 UTC

#1380 to #1387, and #1389 to #1398. #1380 set the current golden baseline; none of the later ones moved it.
