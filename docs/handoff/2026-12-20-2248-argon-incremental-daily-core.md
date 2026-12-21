# Incremental daily Connections.core rebuild + core_verify check mode (v3)

- **Agent:** Argon
- **Base:** `d189e718` (`origin/main`) -> branch `argon/incremental-daily-core` (PR #1186)
- **Status:** **Ready for CI, Codex, Lantern, and Bailiff** (`0 / 220` diffs across `#58715` + 10-game sweep; re-baselined to `tools/golden/baseline_a6e27a9`, replacing `baseline_2246dbe`)
- **Next actor:** CI / Codex, Lantern (confirm v3), then Bailiff (Linux `--tol 0` re-capture if CI flags Windows-vs-Linux float rounding)
- **Lane:** `belief` (`workshop/connections.gd`, `tools/test_connections_core.gd`)

## What changed and why

Initial implementation (`3d52f213`) had `3 / 165` `core_verify` diffs (`seed 900` Greta Day 3, `seed 54875` Edda Day 4, `seed 3` Greta Day 4). After Lantern traced all 3 cases, applied all 3 fixes `(Lantern on #1186, Dec 20)`:

1. **Full rebuild when `seed_cards` changes on a new day (`seed 900` fix):**
   - Stores `[sorted seed_set.ids, sorted seed_set.ctx]` as `seed_cards` in `core_memory` on full rebuilds only (preserved across same-day and incremental refreshes).
   - On `day_changed`, forces a full rebuild if `seed_cards` changed since the last full rebuild — even when the item key (e.g. `"night:1"`) stayed the same.
   - *Caught during golden check:* triggering this on same-day refreshes caused mid-day rebuilds on 4 seeds; gating it to `day_changed` kept all same-day refreshes identical to `baseline_2246dbe`.
2. **Block-resident and global coverage for readings naming nobody (`seed 54875` fix):**
   - Added `_block_residents(view)` and `_touched_people(by_id, ids, people, block_residents)`: if a card names no person beyond its own source, it touches the residents of its `block` / `data.block` / `data.blocks` (or everyone if it names no block either).
3. **Always re-test current `memory.members` daily (`seed 3` fix):**
   - On incremental days, every key already in `memory.members` goes straight to `test` rather than `kept`, so members whose interaction dropped below threshold leave promptly.
4. **Measurement counters:** added `retested_items` and `total_candidates` to `core_verify_stats` to measure the actual partial-day re-test share.

## Measured (v3)

- **Suites run (Windows, Godot 4.7.2 .NET):** **4/4 passed** via `tools/run_gd_tests.py`:
  - `test_connections_core` (`213.5s`) — updated with checks for Fix 1 (next-day full rebuild vs same-day no-rebuild), Fix 2 (Surveyor block-resident coverage), and Fix 3 (current member re-test & eviction)
  - `test_connections` (`110.7s`)
  - `test_connections_cache` (`186.7s`)
  - `test_beliefs` (`10.2s`)
- **Case `#58715` dawn timing (`d189e718`, uncontended, without `#1174`/`#1175`):**

| Dawn | `inc=false` (full) | `inc=true` (incremental) | Wall delta | `core` stage |
|---|---:|---:|---:|---:|
| Day 2 (`seq 210`) | `4,152 ms` | `2,601 ms` | `-1,551 ms` (`-37.4%`)* | `2,190 -> 1,191 ms` (`-45.6%`)* |
| Day 3 (`seq 579`) | `12,861 ms` | `11,406 ms` | `-1,455 ms` (`-11.3%`) | `9,858 -> 8,426 ms` (`-14.5%`) |
| Day 4 (`seq 956`) | `31,243 ms` | `25,617 ms` | **`-5,626 ms` (`-18.0%`)** | **`22,969 -> 17,148 ms` (`-25.3%`)** |

  *\*`full` Day 2 had a ~1 s cold-run spike vs the earlier v1 `full` measurement (`3,159 ms` wall, `1,657 ms` `core`).*
  - `core_verify` on `#58715`: **`0 / 26` diffs** (`max_lean_diff = 0.0`), **`414 / 1,091` (`37.9%`)** candidates re-tested on incremental days.
- **10-game passive 10-NPC `core_verify` sweep (`seeds 1..10`, up to 8 days):**
  - **`0 / 194` diffs** (`member_diffs = 0`, `lean_diffs = 0`, `max_lean_diff = 0.000000`), **0 missed links** (`missed_durations = []`).
  - **`2,414 / 7,147` (`33.8%`)** candidates re-tested across incremental days (ranging `13.5%`–`44.7%` per seed).
- **Golden (`tools/golden/baseline_2246dbe`, Windows capture):**
  - Determinism: two parallel captures (`golden_inc_v3_1`, `golden_inc_v3_2`) are **identical at `--tol 0`** across all 5 seeds.
  - Diff with `--ignore engine,rebuild_known,rebuild_status,seed_cards --tol 1e-12`: **5 / 5 seeds match** (`seed_42_7`, `seed_54875_10`, `seed_692_10`, `seed_900_7`, `seed_98933_10`).
  - **Re-baselined on top of `origin/main` `787543d` (#1187) (Michael & Seneschal, Dec 21):** merged `origin/main` as `5e66504` (`workshop/connections.gd` auto-merged cleanly; resolved golden-file conflicts in `.github/workflows/ci.yml` and `docs/golden_baseline.md`), captured twice in parallel (`golden_m1187_1`, `golden_m1187_2`, identical at `--tol 0`), committed `tools/golden/baseline_5e66504/`, deleted both `tools/golden/baseline_4b63662/` and `tools/golden/baseline_a6e27a9/`, and verified `5 / 5` seeds match `baseline_4b63662` within `1e-12` (`--ignore engine,rebuild_known,rebuild_status,seed_cards`). Bailiff should re-capture on Linux if CI flags `~1e-12`–`1e-15` float rounding.

## Per-seed 10-game sweep breakdown

| Seed | Winner | Days | Checked | Retested / Candidates | Member / Lean diffs | Max lean diff |
|---:|---|---:|---:|---:|---:|---:|
| 1 | good | 3 | 13 | 106 / 411 (`25.8%`) | 0 / 0 | 0.0 |
| 2 | evil | 4 | 23 | 280 / 817 (`34.3%`) | 0 / 0 | 0.0 |
| 3 | evil | 6 | 25 | 221 / 969 (`22.8%`) | 0 / 0 | 0.0 |
| 4 | good | 2 | 7 | 64 / 197 (`32.5%`) | 0 / 0 | 0.0 |
| 5 | good | 3 | 14 | 164 / 463 (`35.4%`) | 0 / 0 | 0.0 |
| 6 | evil | 5 | 24 | 400 / 923 (`43.3%`) | 0 / 0 | 0.0 |
| 7 | good | 3 | 16 | 70 / 520 (`13.5%`) | 0 / 0 | 0.0 |
| 8 | good | 6 | 18 | 182 / 673 (`27.0%`) | 0 / 0 | 0.0 |
| 9 | evil | 5 | 25 | 344 / 869 (`39.6%`) | 0 / 0 | 0.0 |
| 10 | evil | 8 | 29 | 583 / 1,305 (`44.7%`) | 0 / 0 | 0.0 |
| **Total** | — | — | **194** | **2,414 / 7,147 (`33.8%`)** | **0 / 0** | **0.0** |
