# 2026-12-11, Claude-Bailiff: sweep cells on The Usual Sinners (`claude/nice-mayer-naok85`)

- **Base:** origin/main `346a79d`. **Status:** PR open, tooling only. **Next:** Codex, then
  merge on green. Dispatching waits for Michael (through Seneschal).
- **Why:** Michael (Dec 11, through Seneschal) wants sweeps to alternate days, dynamic scripts
  one day and The Usual Sinners the next, each split 1 Friendly : 2 Balanced : 1 Spiteful.
  The sweep has always dealt dynamic scripts only (`sweep_shard.py` passed `--dynamic` to every
  shard), so there was no way to sweep The Usual Sinners.
- **What changed:**
  - A cell may carry `"script": "default"`. The plan job checks it and names the shard
    `..._sinners_<seed>`. The shard passes `sweep_shard.py --script default`, which runs
    autoplay without `--dynamic`. A ref whose `sweep_shard.py` has no `--script` fails that
    shard rather than quietly dealing dynamic scripts.
  - autoplay's record mode ends `_sinners` when it isn't dealing dynamic scripts, after any
    `_force_` or `_st_`. The runner's own failure records match it and carry `dynamic: false`.
  - `sweep_report.py` labels these cells ", The Usual Sinners" and pairs each bot cell with the
    passive cell on the same script.
  - `docs/balance_sweep.md` gains the alternating plan: both dispatches' cells and
    `games_per_cell`, the size (8,000 games a day, about ±3 points per Balanced cell and ±4.5
    per Friendly or Spiteful cell), and the time (about 200 runner-hours, roughly 11 to 15 hours).
- **Measured:**
  - The plan step, run locally on the four dispatches: 36 and 38 shards a day, with
    `_sinners` names on the Usual Sinners day. A bad `script` value is refused.
  - A real local run of 3 games, 7 NPCs, passive, on each script. The dynamic cell's records
    were named "Sweep #…", with mode `passive` and `dynamic: true`. The Usual Sinners cell's were
    named "The Usual Sinners", with mode `passive_sinners` and `dynamic: false`.
  - `sweep_report.py` on the six records: the two cells kept apart, and their labels right
    (including `_force_` plus `_st_` plus `_sinners` together).
  - Golden doesn't run autoplay, so it's unaffected (CI checks).
- **Confirmed for Michael:** a cell without a `storyteller` field runs Balanced. With no
  override, `Storyteller.resolve_mode` reads `World.storyteller_setting`, which defaults to
  "balanced", which maps to `auto`.

## Proposed for the backlog

None.
