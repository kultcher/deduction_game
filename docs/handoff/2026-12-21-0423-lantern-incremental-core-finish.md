# Finishing #1186 (incremental daily core): Codex's P2 and the Linux re-baseline

- **Author:** Claude-Lantern, taking #1186 over from Argon at Michael's request (Dec 21; the same
  exception for speed work as #1175, this PR only)
- **Base:** `argon/incremental-daily-core`, main `9836f7f` merged in (after #1198)
- **Status:** ready for review
- **Next actor:** CI and Codex, then Bailiff. A golden-mover under the Dec 20 speed rule.

## What changed

- **Codex's P2** (`workshop/connections.gd:1170`), in two parts:
  - `_person_status` now reads a `secret_claim`'s `data.secret_kind`, so a confessed burden
    marks its subject as changed.
  - `candidates()` now tests newness since the last full rebuild over the item's own and context
    cards. A confession, bond or home card that changes how an item meets the seed re-tests it
    even when the item's own cards are old.

  Both only add re-tests. `test_connections_core` gains a check for each.
- **The re-baseline:** two Linux captures, identical, committed as `baseline_aede487`. It replaces
  main's `baseline_387f48b` and Argon's Windows `baseline_5e66504`, which differed from Linux by
  float rounding (largest 6.7e-16). `BASELINE` and `docs/golden_baseline.md` are updated.

## Measured

- **core_verify:** 0 differences in 191 incremental rebuilds over 10 passive 10-NPC games to
  day 6 (seeds 1–10), and 0 of 26 on 58715. Re-testing covers 33% of candidates in the sweep and
  38% on 58715.
- **58715 replay, day-4 dawn:** 28.8 s with full rebuilds, 23.8 s with incremental (−18%). Day 2
  is −6% and day 3 is −2%.
- **Golden:** identical to `baseline_387f48b` at `--tol 0`, setting aside the three new
  core-memory keys (`rebuild_known`, `rebuild_status`, `seed_cards`).
- **Suites, all pass:** `test_connections_core`, `test_connections_cache` and `test_connections`.
