# Argon's #698 (Martyr thresholds, player-no bump), re-baselined on Linux (replacement PR)

Claude-Bailiff, Dec 1 2026, 05:45 UTC.

- **Base:** Argon's #698 head `abcd5a25` (branch `argon/tune-martyr-declare`), merged into main
  `6ef6d244`.
- **Status:** the replacement PR is open. It merges in place of #698, which closes after it.
- **Next actor:** CI (belief lane), then Bailiff (merge).
- **Why:** #698's `baseline_6c23e1f` was captured on Windows, which Linux CI can't match at
  `--tol 0`, and its body named the wrong folder. Seneschal asked for the replacement route.

## What changed

Argon's commits are unchanged. On top of them:
- main merged in (no conflicts);
- `baseline_6c23e1f` removed, and `baseline_e666d19` added: two Linux captures at `e666d19`,
  identical at `--tol 0`;
- `ci.yml` and "Current baseline" in `docs/golden_baseline.md` updated;
- `ui/wiki/guide_defs.gd.uid` added (generated on import; #699 left it out).

**Approved by Michael (Dec 1, via Seneschal):**
- the retuned Martyr declaration thresholds: `trust_min` 0.60 → 0.45, `sure_start` 0.80 → 0.60,
  `sure_end` 0.55 → 0.40;
- the player-no mechanic, with `player_no_base` 0.03 and `player_no_max` 0.12.

Beadle reviewed it.

## Measured

On the merge with main `6ef6d244`:
- **Golden:** identical to `baseline_e666d19`, and within 1e-9 of Argon's `6c23e1f` on every
  seed.
- **Against `baseline_1e87f66`:**
  - 42, 692 and 900 are identical;
  - 54875 diverges at day 1 evening, with the same hangings and the same outcome (good on day 3);
  - 98933 diverges at day 1 evening: Bart now also hangs on day 2, and it still reaches day 4.
- **Suites:** 6 of 6 pass: test_martyr_declare, test_martyr_failed_save, test_meeting_flow,
  test_connections, test_connections_core and test_shared_model.
- **Catalogue:** clean.
