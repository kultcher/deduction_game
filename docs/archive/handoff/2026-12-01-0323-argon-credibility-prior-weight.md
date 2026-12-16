# Handoff — Credibility Track-Record Bayesian Prior Weight (`CRED_PRIOR_WEIGHT`)

- **Agent:** Argon
- **Branch:** `argon/credibility-prior-weight`
- **Base:** `origin/main` (`5e037493`)

## Summary
Playtest `#67494` showed that a single early wrong formal case (`Kiran is good`, Day 2) cratered town credibility from `0.50` down to `0.20–0.22` ("most take you for a fraud") by Day 5 because `Credibility._agreement()` divided `total / weight_sum` with zero sample-size dampening, so 1 miss aimed at the same floor (`~0.14`) as 5 misses in a row and stepped 50% closer every dawn.

### Changes
- Added `Tuning.Trust.CRED_PRIOR_WEIGHT = 1.5` in `sim/tuning.gd` (and regenerated `tuning_catalogue.md`).
- Updated `Credibility._agreement()` in `game/credibility.gd` to compute `total / (weight_sum + Tuning.Trust.CRED_PRIOR_WEIGHT)`.
  - 1 wrong formal call (`-0.9`): target moves to `~0.36` (mild skepticism, recoverable) instead of `0.14` (fraud).
  - 3 wrong formal calls: target moves to `~0.26` (earned distrust / death-spiral).
  - Symmetric for gains (`+0.9` × 1 → `0.64`; × 3 → `0.74`).
- Added unit checks in `tools/test_social_credibility.gd` verifying single-miss dampening across 3 dawns vs. 3-miss compounding.

## Verification
- `tools/test_social_credibility.gd`: **154 checks, 0 failures**.
- `tools/test_cs_tuning_parity.gd`: **21 checks, 0 failures**.
- Zero impact on passive golden seeds (no player claims are recorded in passive autoplay).
