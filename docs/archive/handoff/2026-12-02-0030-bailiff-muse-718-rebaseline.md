# Muse's #718 (the nomination flow), re-baselined on Linux (replacement PR)

Claude-Bailiff, Dec 2 2026, 00:30 UTC.

- **Base:** Muse's #718 head `7f7546b5` (branch `muse/ui-nomination-flow-2026-12-01`), merged into
  main `09a18cbd`.
- **Status:** the replacement PR is open. It merges in place of #718, which closes after it.
- **Next actor:** CI (belief lane), then Bailiff (merge).
- **Why:** #718 changes the player's meeting order in `game/`. Present, Press and Proceed are
  open from the start, and the vote comes after Proceed. That moved golden, which wasn't
  re-baselined, and Codex flagged it (P1). Beadle cleared the change: it touches only the
  player's step order and adds the `proceeded` log field, with no NPC change. Seneschal asked for
  a re-baseline on Linux once only that was confirmed to move.

## What changed

Muse's commits are unchanged. On top of them:
- main merged in (no conflicts);
- `tools/golden/baseline_9d29353/` added: two Linux captures, identical at `--tol 0`;
- `ci.yml` and "Current baseline" in `docs/golden_baseline.md` updated.

## Measured

On the merge with main `09a18cbd`, against `baseline_5d9a9c0`:
- **NPCs:** every NPC belief refresh is identical on all five seeds, in the same count, and so
  are every hanging, its yes-voters and the outcome.
- **What moves:** only the passive player's own steps, the new `hear` steps around Proceed (for
  example 42: 25 → 28 steps), plus the `proceeded` field on each nomination.
- **Suites:** the 27 suites #718 changes, plus test_meeting_flow, run locally; the result is on
  the PR.
- **Catalogue:** clean.
