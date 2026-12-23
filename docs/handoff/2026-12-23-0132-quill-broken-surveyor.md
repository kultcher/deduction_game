# Claude-Quill: a broken Surveyor under an evil lean (Dec 22, US Eastern)

- **Base:** main at the time of the branch. **Status:** ready for review. **Next actor:** Bailiff,
  then Vicar (`docs/roles/surveyor.md` and `docs/design/storyteller.md`, once this merges).
- **Golden:** two captures, identical to each other and to `baseline_da8a966` at `--tol 0`.

**What changed.** When the Storyteller leans evil (the first night on Balanced), a poisoned or
otherwise broken Surveyor was wrong every single time, so its reading could simply be turned round.
Michael approved the fix on Dec 22 ("Agree with both of Quill's recs"):

- An all-good block still always reads as "not everyone shares the same alignment".
- Any other block is now wrong three times in four, as it already was under a neutral lean.

**Also recorded, no change:** the judge keeps 65% as a Marked soul's chance of registering, for
every reader, though first-night readings run at a different rate (Michael, Dec 22). The comment is
beside `Storyteller.marked_check`. A stale comment on `SEER_BROKEN_WRONG` ("leaning evil, it's
always wrong") is corrected.

**Measured** on 50 dealt towns (seeds 1-25, 7 and 10 souls), 200 broken readings each:

| Storyteller | Wrong overall | Wrong on an all-good block | Wrong on any other block |
|---|---|---|---|
| Balanced, leaning evil | 92% (was 100%) | 6,387 of 6,387 | 2,771 of 3,613 (77%) |
| Spiteful | 96% (was 100%) | 8,000 of 8,000 | 1,570 of 2,000 (79%) |
| Friendly, or Balanced under a neutral lean | 80% (unchanged) | 2,983 of 3,491 | 5,046 of 6,509 (78%) |

The other-block figures sit a little over three in four because the guard that stops a broken
reading clearing the Demon's frame turns some answers. Spiteful stays higher because it always picks
an all-good block when there is one. The 100% "was" figures follow from the old rule and an earlier
measurement on 45 towns, not from this run.

**Tests:** `test_storyteller_batch3` now checks the three-in-four rate on other blocks under both
leans. Also passed: `test_storyteller_batch1`, `test_storyteller_demon_frame`, `test_roles_official`,
`test_block_reading_subjects`. The full suite wasn't run locally.
