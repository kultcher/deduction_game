# Handoff: reuse bystander and unchanged-Minion factors in `ManiacScore`

**Author:** Argon
**Base:** `d2efcbdbd` (`origin/main`), branch `argon/maniac-score-reuse`
**Status:** Ready for review (C# Debug build green, 6/6 targeted suites green, `Connections.cache_verify` 0 wrong, Windows golden identical at `--tol 0` and within `1e-12` of `baseline_a5435f5`).
**Next actor:** CI/Codex, Lantern (multiplication-order / exactness check on `ManiacScore`), then Bailiff.
**Overlapping files:** `workshop/cs/LiveActivity.cs` is also touched by PR `#1615` (`argon/maniac-variant-batch`) in a completely separate hunk (`ComputeManiacVariantsBatch` / `BuildAltMinusBuf` vs `ManiacScore` / `HunterScore`). `#1615` can merge first; this branch will merge cleanly.

## What changed and why

In `LiveActivityKernel.ManiacScore` (`workshop/cs/LiveActivity.cs`), each world previously called `DirectScore` ("no Maniac dealt") and then `HunterScore` for each unbarred Minion × up to 2 bell outcomes (worked vs failed) — 3 to 5 full loops over all `n` people per world. For the good bystanders and unchanged Minions (plus the Demon in `dayType` / Hexer worlds, and when `asDemon == factor`), `PersonValue` is identical across those branches.

- **`workshop/cs/LiveActivity.cs`:**
  - In `ManiacScore`, lazily computes `goodProd` (good bystanders), `minionBase` (stackalloc `Span<double>` of unchanged-Minion factors), and `demonHexFactor` (when `dayType && demon >= 0`) once per world on the first branch that actually needs movement scoring.
  - Caches `demonDirectFactor` across `DirectScore` and any `HunterScore` branch where `asDemon == factor`.
  - Passes the precomputed `personProduct` into `HunterScore`, eliminating redundant `PersonValue` loops with zero divisions and zero heap allocations.

## Measured

- **C# Debug build:** `0` errors, `42` pre-existing warnings.
- **Test suites (6/6 pass):** `test_maniac_judge` (`9.9s`), `test_maniac_handover` (`14.2s`), `test_vindictus_judge` (`22.1s`), `test_beliefs` (`9.8s`), `test_codex_fixes` (`6.4s`), `test_movement_cache_order` (`8.6s`).
- **`Connections.cache_verify`** on 3 real 10-NPC Maniac + Lamplighter + Vindictus games (seeds `1001`, `1002`, `1003`; D4 with 2 hangings on both `1001`/`1003`, game-over D2 on `1002`): **`wrong = 0`** across `11,539` hits and `16,748` misses (`3,775`/`6,956`, `2,754`/`3,982`, `5,010`/`5,810`).
- **Golden captures (dual parallel Windows runs vs `tools/golden/baseline_a5435f5`):**
  - `a` vs `b` at `--tol 0`: identical across all 5 seeds (`seed_42_7`, `seed_54875_10`, `seed_692_10`, `seed_900_7`, `seed_98933_10`).
  - `a` vs `baseline_a5435f5` at `--tol 1e-12`: pass on all 5 seeds (standard Windows vs Linux last-digit float rounding). `BASELINE` unchanged.
- **Solo benchmark (`case_76676.jsonl`, 136 cmds, D1–D2):**
  - Total: `12,899 ms` -> `12,484 ms` (`-415 ms`, `-3.2%`)
  - `case_eval_compile` self: `3,146.8 ms` -> `2,632.6 ms` (`-514.2 ms`, **`-16.3%`**) — `ManiacScore` runs inside `compile`, not `channel_sum_product`.
  - `channel_sum_product` self: `3,118.4 ms` -> `3,173.5 ms` (noise, `+1.8%`)
  - `seq 203` (`lookout docks`, `comp`): `698 ms` -> `607 ms` (`2,487 ms` -> `2,456 ms` cmd)
  - `seq 1145` (testimony, `comp`): `762 ms` -> `624 ms` (`2,088 ms` -> `1,930 ms` cmd)
  - `seq 1141` (testimony, `comp`): `481 ms` -> `375 ms` (`1,707 ms` -> `1,574 ms` cmd)
  - `rng` identical, `max_susp_diff = 9.992e-16` (1 ULP from multiplying the same positive factors in a different order).
  - *Comparison caveat:* the baseline JSON was captured on `bca873b91` and this branch sits on `d2efcbdbd` (which included `#1608`/`#1609` and moved `BASELINE` to `baseline_a5435f5`); every command/refresh/cache count on those 136 D1–D2 commands was identical (`j=952`, `kept=259`, `h=541->677`, `hv=230->283`, `cr=339->436`, `fits=1289`, `bfits=38`, `dfits=452`), and `rng` matched identically. Day 3–4 before/after was not timed separately here.

## Exactness notes for Lantern

- `goodProd` skips `(evil & (1 << i)) != 0 || i == demon` so the Demon is never double-counted.
- `minionBase` stores each Minion's `hunts: false` factor once; each `(m, bell)` branch multiplies all `j != m` directly (no divisions).
- `dayType` (`Hexer`) evaluates the Demon once with `hunts: false`, `align = 1`, no guards, matching both `DirectScore` and every `HunterScore`.
- `demonDirectFactor` is cached only when `asDemon == factor` and `!dayType`.
- `workshop/cs/LiveActivity.cs` is in the **belief** CI lane, so CI will run fast + slow suites + Linux golden at `--tol 0`.

## Proposed for the backlog

None.
