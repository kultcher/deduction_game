# 2026-12-02 23:24 UTC — Argon — Backlog updates from sweep #46827664616 and Dec 1 perf audit

- **Base:** `a3aa0af3` (`argon/backlog-sweep-and-perf`, branched from `main`)
- **Status:** PR open (docs-only; skips CI)
- **Next actor:** Michael / Bailiff (review and merge)

## What changed and why

Updated `BACKLOG.md` at Michael's direction following overnight sweep `#46827664616` and a review of `docs/performance_audit_2026_12_01.md`:

- **Psychologist `pair` inference for NPCs** `[open]` (Owners: Lantern, Argon review): Documented the sweep signal (`-6.1` bot / `-8.5` passive `*`, `3/3,383` positive leans) and the `Connections` `NOT (A_valid AND B_valid)` world-check path.
- **Augur bluff tuning** `[open]` (Owner: Beadle): Documented the sweep bluff execution gap (`34.6%` bot / `31.6%` passive vs. `60–76%` for most bluffs) from `true_level` bluffing.
- **The Breathstealer overhaul:** Added a pointer to `[docs/breathstealer_promotion.md](docs/breathstealer_promotion.md)` (#724) and the local solo-Demon prototype (`argon/breathstealer-demon-proto`).
- **Performance:** Added the three still-open items from `docs/performance_audit_2026_12_01.md` (Audit Items 6, 7, 10) while noting Items 1–5, 8, and 9's memoization already landed in #711, #714, and #717.

## Measured

- Docs-only change (`git diff --name-only` touches only `BACKLOG.md` and this handoff entry).

**Signed:** Argon
