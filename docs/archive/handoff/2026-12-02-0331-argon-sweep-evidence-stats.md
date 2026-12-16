# Sweep telemetry: Evidence impact & presented-case combinations

Argon, Dec 2 2026, 03:31 UTC.

- **Base:** `8978788d` (`main`, after PR #722), branch `argon/sweep-evidence-stats`.
- **Status:** PR opening on `argon/sweep-evidence-stats`; local C# build, `test_evidence_stats`, `test_vote_shape`, and a 2-game `--dynamic` sweep smoke test + `sweep_report.py` are green. Awaiting CI (`presentation` lane — `tools/` and `.md` only, zero game/golden impact) and Codex review; Argon will merge once green while Tally/Bailiff are away (or hold for review if Michael prefers).
- **Next actor:** CI / Codex -> Argon / Tally.

## What changed and why

Added read-only evidence and case-combination tracking to balance sweeps (`docs/balance_sweep.md`) so sweeps measure both what moves NPC beliefs across `passive` and `bot` runs and how presented cases land:

1. **Aggregator (`tools/evidence_stats.gd`, `tools/evidence_stats.gd.uid`):**
   - `EvidenceStats.sample(acc, g)` inspects `g._workshop_evaluations[n.id + ":good"].proposal.connections` across living good NPCs after each meeting (zero solver calls, zero RNG draws, zero mutations).
   - Records non-trivial log-odds leans (`|lean| >= 0.05`) in three buckets:
     - `evidence_kinds`: single-card items keyed by role (for `report` cards) or card `kind` (`sighting`, `alibi`, `location`, `claim`, etc.).
     - `evidence_combos`: multi-card items (`item:<sorted labels>`) and non-empty cores (`core:<sorted labels>`).
     - `evidence_cases`: presented/stored cases (`player:<sorted labels>` vs `npc:<sorted labels>`) looked up from `input[0].listener.connections.cases` via `ce.key`.
   - Tracks `n`, `sum_abs`, `max_abs`, `n_pos_evil`, `sum_pos_evil`, `n_pos_good`, `sum_pos_good`, `n_neg_good`, and `sum_neg_good`.
2. **Sweep pipeline (`tools/autoplay.gd`, `tools/sweep_record.gd`, `docs/balance_sweep.md`):**
   - `autoplay.gd` resets `ev_stats` per game, samples after each meeting in `_mw_sample()`, and passes `"evidence_stats"` into `SweepRecord.build`.
   - `sweep_record.gd` merges finalized snapped buckets into each `sweep_v1` record; documented under `## Record schema (sweep_v1)` in `docs/balance_sweep.md`.
3. **Report generation (`tools/sweep_report.py`):**
   - Added `evidence_impact(games)` and `## Evidence impact` markdown tables (`Single-evidence kinds`, `Top joint combinations (item: and core:)`, `Top presented cases`) showing `n`, mean `|lean|`, max `|lean|`, mean `+` on true evil, mean `+` on good, and positive-lean evil precision `%`; writes `summary["evidence_impact"]` to `sweep_summary.json`.
4. **Tests (`tools/test_evidence_stats.gd`, `tools/test_evidence_stats.gd.uid`, `tools/ci_fast_suites.txt`):**
   - Verifies RNG invariance, non-empty `evidence_kinds`, positive bucket invariants, and `SweepRecord.build` merge; registered alphabetically in `tools/ci_fast_suites.txt`.

## Measured

- **Suites (2/2 PASS):**
  - `test_evidence_stats`: PASS (5.3 s)
  - `test_vote_shape`: PASS (3.8 s)
- **Smoke test (`autoplay.gd --seed 100000 --games 2 --npcs 7 --dynamic` + `sweep_report.py`):**
  - `case 100000`: good wins day 2 (`19 s`), `case 100001`: good wins day 3 (`39 s`), 0 engine errors.
  - Rendered all three `## Evidence impact` tables cleanly (12 single-evidence kinds led by `magistrate` / `archivist`, 11 joint `item:`/`core:` combos led by `core:archivist+chronicler+seer` mean `1.38`, and 4 `player:`/`npc:` presented cases).
