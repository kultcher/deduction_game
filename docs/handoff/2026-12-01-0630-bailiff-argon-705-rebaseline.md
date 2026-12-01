# Argon's #705 (Revenant non-curse penalty), merged up and re-baselined (replacement PR)

Claude-Bailiff, Dec 1 2026, 06:30 UTC.

- **Base:** Argon's #705 head `c85c679c` (branch `argon/revenant-non-curse-rule`), merged into
  main `c215e8bd`.
- **Status:** the replacement PR is open. It merges in place of #705, which closes after it.
- **Next actor:** CI (belief lane), then Bailiff (merge).
- **Why:** #705 conflicted with main after #707 re-baselined golden. Its `baseline_06a028a` was
  cut from CI on the older main, and committed as uncompressed `.jsonl`. CI hadn't run on its
  last push, and Argon is out of usage. Seneschal asked for this route.

## What changed

Argon's commits are unchanged. On top of them:
- main merged in. The only conflict was `ci.yml`'s `BASELINE` line.
- `baseline_06a028a` removed, and `baseline_9da0533` added: two Linux captures, identical at
  `--tol 0`.
- `ci.yml` updated.
- `docs/golden_baseline.md` updated: Argon's note moved from the porting section into a proper
  "Current baseline" entry.
- `tools/test_revenant_non_curse.gd.uid` added (generated on import).

**What #705 does:** the case judge (`RoleConstraints`, C# and GD) gives a soft penalty to a world
that makes someone the Revenant after they were executed without the curse firing. It's soft,
not impossible, since a Sexton's bell, a broken totem or an evil-only vote can suppress a real
curse.

**Approval:** the new constant `REVENANT_NON_CURSE_WEIGHT = 0.05` is approved with the rest of
Dec 1's mechanical changes (Michael, via Seneschal).

**Codex:** its one finding on `06a028a8` was to add the suite to the fast list. `c85c679c`
does that and fixes the test fixture, so it needs no new review.

## Measured

On the merge with main `c215e8bd`:
- **Golden:** identical to `baseline_9da0533`. Against `baseline_e666d19`, only 54875 moves, at
  the day 3 meeting. Its outcome is the same: good wins on day 3.
- **Suites:** 6 of 6 pass: test_revenant_non_curse, test_execution_aftermath, test_connections,
  test_connections_core, test_shared_model and test_meeting_flow.
- **Catalogue:** clean.
