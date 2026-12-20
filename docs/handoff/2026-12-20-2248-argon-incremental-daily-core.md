# Incremental daily Connections.core rebuild + core_verify check mode (WIP)

- **Agent:** Argon
- **Base:** `d189e718` (`origin/main`) -> branch `argon/incremental-daily-core`
- **Status:** **Draft — holding for Lantern to trace the 3 `core_verify` diff cases** before any merge or golden re-baseline decision
- **Next actor:** Lantern (trace the 3 diff cases below and advise whether to tighten the rule — e.g. also re-testing existing `memory.members` — or accept as an approximation), then Michael / CI / Codex / Bailiff
- **Lane:** `belief` (`workshop/connections.gd`, `tools/test_connections_core.gd`)

## What changed and why

Implements Lantern's #2 approximation on top of `d189e718` (without `#1174`/`#1175`):

- Added `Connections.incremental_daily_core` (default `true`), `Connections.core_verify` (default `false`), `Connections.core_verify_stats`, and `Connections.reset_core_verify_stats()` in `workshop/connections.gd`.
- Added `Connections._person_status()` tracking per-person status snapshots (`demon_death`, `execution`, `martyr`, `martyr_declared`, `clear`, `omen_hanged` events; `claim`/`secret_claim` cards + `public_roles`; `baseline` cleared/proven state; `proved` state). Uses `run.get("people", run.get("others", []))` and `run.get("view", {})` so synthetic fixtures in `tools/test_connections_core.gd` stay compatible.
- Extended `Connections.candidates()` and `Connections.core_memory()` (backwards-compatible optional args) with `rebuild_known` and `rebuild_status` saved on each full rebuild and preserved across same-day and incremental daily rebuilds.
  - On a new day with unchanged `seed`/`firsthand`, re-tests only items holding a card gained since the last full rebuild OR touching any person whose status changed since the last full rebuild (including existing members, so they can drop out).
  - Extracted `_core_lean_for()` so `core_verify` runs the full rebuild reference on the exact same inputs and logs every member/lean mismatch into `core_verify_stats`.
- Added unit tests for incremental daily candidate selection, member eviction, and `core_verify` compatibility in `tools/test_connections_core.gd`.

## Measured

- **Suites run (Windows, Godot 4.7.2 .NET):** **4/4 passed** via `tools/run_gd_tests.py`:
  - `test_connections_core` (`203.5s`)
  - `test_connections` (`113.8s`)
  - `test_connections_cache` (`197.1s`)
  - `test_beliefs` (`9.5s`)
- **Case `#58715` dawn timing (`d189e718`, uncontended, without `#1174`/`#1175`):**

| Dawn | `inc=false` (full) | `inc=true` (incremental) | Wall delta | `core` stage |
|---|---:|---:|---:|---:|
| Day 2 (`seq 210`) | `3,159 ms` | `2,720 ms` | `-439 ms` (`-13.9%`) | `1,657 -> 1,231 ms` (`-25.8%`) |
| Day 3 (`seq 579`) | `12,453 ms` | `11,290 ms` | `-1,163 ms` (`-9.3%`) | `9,497 -> 8,206 ms` (`-13.6%`) |
| Day 4 (`seq 956`) | `33,605 ms` | `21,950 ms` | `-11,655 ms` (`-34.7%`) | `24,646 -> 13,637 ms` (`-44.7%`) |

  - `core_verify` on `#58715`: `0 / 30` diffs (`max_lean_diff = 0.0`).
  - Note: `seq 1250` and `seq 1486` were `0 ms` no-ops on `d189e718` due to replay drift from `2659c188`.
- **Golden (`tools/golden/baseline_2246dbe`, Windows capture):**
  - Determinism: two parallel captures (`golden_inc_1`, `golden_inc_2`) are **identical at `--tol 0`** across all 5 seeds.
  - Schema note: storing `rebuild_known` / `rebuild_status` inside `workshop_state.connections.core` adds two new keys at record 1 of every golden seed.
  - Diff with `--ignore engine,rebuild_known,rebuild_status --tol 1e-12`:
    - `seed_42_7` (227 records): matches within `1e-12`
    - `seed_692_10` (377 records): matches within `1e-12`
    - `seed_98933_10` (229 records): matches within `1e-12`
    - `seed_900_7`: diverges at record 88, refresh #69 (`greta`, Day 3) — `applied/lian`: `-0.5098 -> -0.5474` (`0.038` delta)
    - `seed_54875_10`: diverges at record 198, refresh #170 (`edda cover`, Day 4) — `applied/greta`: `-0.5468 -> -0.5977` (`0.051` delta)
- **5-game passive 10-NPC `core_verify` sweep (seeds `1..5`):**
  - `96` incremental rebuilds checked total (`16 + 23 + 32 + 10 + 15`); seeds `1, 2, 4, 5` had `0` diffs; seed `3` had `1` diff.

## The 3 `core_verify` diff cases for Lantern to trace

Across all datasets (`165` incremental rebuilds checked), `3` (`1.8%`) differed:

| Dataset | Seed | Checked | Diffs | Listener / Day | `changed_people` | Member diff | `max_lean_diff` (log-odds) |
|---|---:|---:|---:|---|---|---|---|
| Golden (`7` NPCs) | `900` | `13` | `1` | `greta`, Day 3 | `[]` | **stale kept:** `fact:e803fc52401bafba7342aa907d0f4432083dce1174db037a46af23f7b40a5270` | `0.783342` |
| Golden (`10` NPCs) | `54875` | `26` | `1` | `edda`, Day 4 | `["greta","dorian","agnes","lian"]` | **missed join:** `fact:aeceed1afcb598b59684b578b84945b00f857ec877a030da9a4f2e11efda350f` | `0.787275` |
| Sweep (`10` NPCs, passive `1..5`) | `3` (6 days) | `96` | `1` | `greta`, Day 4 | `["hollis","lian"]` | **stale kept:** `fact:23bd9c117bd10edb14e8feb96e53c6ed7476759b5803a18532f719f1dc79be1c` | `0.287612` |
| Case `#58715` | `58715` | `30` | `0` | — | — | — | `0.000000` |

## Open questions for Lantern

1. Two of the 3 diffs (`seed 900`, `seed 3`) are stale existing members whose interaction fell below threshold — always re-testing `memory.members` would catch both cheaply. The third (`seed 54875`, `edda`, Day 4) is a non-member crossing above threshold without directly naming `changed_people`.
2. Should `rebuild_known` / `rebuild_status` stay in `workshop_state.connections.core` (moving golden schema) or move to a non-golden side cache if we want golden diffs to track belief changes only?
