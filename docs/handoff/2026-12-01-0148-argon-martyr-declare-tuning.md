# Tune Martyr declaration thresholds (`Tuning.Roles.MARTYR`)

Argon, Dec 1 2026, 01:48 UTC.

- **Base:** `main` at `5e037493` (branch `argon/tune-martyr-declare`, head `6c23e1ff` + golden re-baseline).
- **Status:** PR #698 open; suites passing; golden re-baselined locally on Windows (`baseline_6c23e1f`).
- **Next actor:** CI and Codex, Beadle (behaviour review), then Bailiff (Linux golden re-capture if CI flags Windows-vs-Linux last-digit float rounding, and merge).
- **Why:** In the Nov 30 overnight balance sweep (run `46370537197`), the Martyr's save rate was only **3.4%** in bot games (10 / 292) and **8.5%** in passive games (12 / 141). Probing 14 live passive games (6 × 10-NPC + 8 × 7-NPC) showed why: because every NPC shares the Connections belief model, a condemned nominee almost always has elevated suspicion (`believes_good` 0.32–0.73 vs town mean 0.72–0.92). The previous `sure_start = 0.80` + `trust_min = 0.60` double chokepoint blocked neutral-trust allies (`0.49x–0.57`) and anyone with even modest public suspicion (`0.27`), causing the Martyr to vote YES instead of holding its vote (`holds_vote`) and blocking declarations entirely (0/14 games).

## What changed

- **`sim/tuning.gd` (`Tuning.Roles.MARTYR`):**
  - `trust_min`: `0.6` → `0.45` (stops rejecting neutral-trust allies around `0.49–0.57`, while still blocking actively distrusted NPCs).
  - `sure_start`: `0.8` → `0.60` (full-town good-belief bar; `0.50` for ongoing info roles, `0.70` for spent first-night roles).
  - `sure_end`: `0.55` → `0.40` (4-living bar; `0.30` for ongoing info roles, `0.50` for spent first-night roles).
  - New constants (approved by Michael, Dec 1): `player_no_base = 0.03` (at starting credibility `0.5`) and `player_no_max = 0.12` (at max credibility `0.9`), clamped to `0.0` below.
- **`sim/martyr_declare.gd`:** added `player_no_bump(m)` and applied it to `sure_bar` in both `holds_vote` (when `w.meeting.player_votes_no`) and `good_declares` (when `res` has `player_yes == false`).
- **`tools/test_martyr_declare.gd`:** added unit tests verifying `player_no_bump` scaling (`0.0 / 0.03 / 0.12`) and that a high-credibility player voting no tips a borderline nominee into holding vote and declaring (17/17 PASS).
- **`tuning_catalogue.md`:** regenerated with `python tools/tuning_index.py`.
- **Golden (`tools/golden/baseline_6c23e1f/`, `.github/workflows/ci.yml`, `docs/golden_baseline.md`):** re-baselined from two identical local Windows captures (`--tol 0`). Note for Bailiff: captured on Windows, so Linux CI may flag last-digit float rounding on `baseline_6c23e1f` and need a Linux capture.

## Measured

- **14-game passive Martyr probe (6 × 10-NPC + 8 × 7-NPC, dynamic non-Confessor scripts):**
  - Before (`0.60 / 0.80 / 0.55`): **0 / 14** games declared (Martyr voted yes on all 7 good condemned NPCs).
  - After (`0.45 / 0.60 / 0.40`): **2 / 14** games declared (**14.3%**) — one real save on Day 2 (`sd=108`, 10-NPC, saving a good Warden at `trust=0.50, good=0.73 vs bar=0.60`, proving both good) and one failed save on Day 3 (`sd=357`, 7-NPC, exposing an evil Clerk at `trust=0.91, good=0.72 vs bar=0.57`) — plus one additional Day 2 vote-hold (`sd=127`). All heavily-suspected or distrusted nominees (good and evil) were still rejected.
- **Suites:** `test_martyr_declare` (15/15 PASS), `test_martyr_failed_save` (7/7 PASS).
- **Golden:** two parallel captures identical at `--tol 0`. Seeds `42`, `692`, and `900` match `baseline_1e87f66` within `1e-12`; `54875` (record 76, day 1 evening) and `98933` (record 33, day 1 evening) diverge where the Martyr holds its vote, with **identical hangings and outcomes on all 5 seeds**.
