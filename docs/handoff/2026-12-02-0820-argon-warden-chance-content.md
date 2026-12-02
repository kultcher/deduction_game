# 2026-12-02 08:20 UTC — Argon: Remove Warden q=0.5 free honesty bonus in CaseEval

- **Base:** `f7215080` (`origin/main`), branch `argon/warden-chance-content`
- **Status:** PR open (golden-moving on `seed_692_10`; Windows `--tol 0` determinism verified, needs **Lantern** belief-model review and **Bailiff** Linux golden re-baseline; merges independently / before or after #725 — disjoint files except Bailiff re-baselines)
- **Next actor:** CI / Codex -> **Lantern** (belief-model review) -> **Bailiff** (Linux golden re-baseline against `tools/golden/baseline_9d29353` and merge)

## What changed and why

Follow-up proposed in `docs/handoff/2026-12-01-1824-argon-nightwatch-self-conviction.md` (after PR #709 removed Warden's `LiveActivity` self-conviction and #710 fixed Night Watch's `q = 1.0`):

1. **`workshop/case_eval_content.gd` (`_chance_content_fixed`):**
   Added `"warden"` alongside `["monitor", "martyr", "nightwatch"]` so `CaseEval.chance_content()` returns `1.0` instead of falling through to the `0.5` fallback. A Warden's guard physics live in `LiveActivity` / `RoleConstraints` while its `report_table` holds in every valid world (when guard target was alive), so `q = 0.5` had been awarding an honest Warden report a ~1.9x free honesty credit (`~0.925 / 0.5`) after #709 eliminated the compensating `LiveActivity` self-conviction. `"warden"` stays in `ROLE_CONTENT_FIXED` so graded reading-challenge checks keep working.
2. **`tools/test_walker_self_conviction.gd`:**
   Added a regression check asserting `CaseEval.chance_content(v_w, c_w[0]) == 1.0` for Warden reports (mirroring the existing Night Watch check).

## Measured

- **C# build:** `dotnet build Demonologist.csproj -c Debug --nologo -v q` -> `0 Error(s)`.
- **Suites run (`11/11` PASS, 0 failures via `tools/run_gd_tests.py`):**
  - `test_walker_self_conviction` (`3.8s`), `test_role_content_fixed` (`9.9s`), `test_evidence_honesty` (`3.7s`), `test_beliefs` (`4.7s`), `test_connections` (`21.9s`), `test_workshop_vote_and_alibi` (`5.6s`), `test_workshop_regressions` (`7.4s`), `test_nightwatch_whole_list` (`4.2s`), `test_warden_challenge` (`3.7s`), `test_warden_quiet_route` (`3.7s`), `test_warden_saves` (`4.2s`).
- **Golden (Windows captures; `tools/golden/baseline_9d29353` NOT overwritten):**
  - Determinism: `golden_w_a` vs `golden_w_b` identical at `--tol 0 --ignore engine` across all 5 seeds (`seed_42_7`: 124 records, `seed_54875_10`: 350 records, `seed_692_10`: 200 records, `seed_900_7`: 189 records, `seed_98933_10`: 355 records).
  - Diff vs `tools/golden/baseline_9d29353` (`--tol 1e-12 --ignore engine`):
    - `seed_42_7`: matches within tolerance (`13` float-rounding diffs, `124` records)
    - `seed_54875_10`: matches within tolerance (`137` float-rounding diffs, `350` records)
    - `seed_900_7`: matches within tolerance (`51` float-rounding diffs, `189` records)
    - `seed_98933_10`: matches within tolerance (`156` float-rounding diffs, `355` records)
    - `seed_692_10`: diverges at record `56`, refresh `#45` (`nisha, day 2 phase 2`, ~`1e-5`–`8e-5` log-odds shift, e.g. `constance 0.484733 -> 0.484803`, `hollis -0.168649 -> -0.168729`); same final outcome (`day=4`, `refreshes=165`, `over=false`, executions `constance` d2 / `merrin` d3, `0` fallbacks).
  - Flagged for **Bailiff** to capture the Linux `--tol 0` baseline (`seed_692_10` only moved among the 5 golden seeds). Note PR #725 also touches golden (`phase 2` evening on all 5 seeds), so golden-moving PRs #725 and this PR should merge one at a time.

Signed: Argon
