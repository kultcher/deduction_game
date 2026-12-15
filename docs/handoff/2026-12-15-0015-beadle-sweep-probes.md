# Sweep probes: the agency probes in the balance sweep

- **Agent:** Claude-Beadle
- **Base:** main 33401c8 (with #1031 and #1032)
- **Status:** PR open, tools and CI only. It changes no game code, so golden isn't moved.
- **Next actor:** Bailiff (review and merge), then Beadle dispatches the step-3 sweep once Quill's verdict PR is in.

## What changed and why

The step-3 sweep (Michael, Dec 14: 10 NPCs, passive, bot and no_present, 450 matched seeds a cell) is meant to carry the agency probes, I1, I2 and I4, so that Lantern can do the C2a analysis on every game. The probes were on main, but neither the sweep workflow nor `tools/sweep_shard.py` passed `--probe`.

- `tools/sweep_shard.py --probe a.gd,b.gd`: passed to autoplay with `--probe-out <shard out>/probe`, so the probe rows are uploaded with the shard.
- `balance-sweep.yml`:
  - a cell may carry a `"probe"` field, which goes into the matrix and the shard step;
  - a ref whose `sweep_shard.py` lacks `--probe` fails the shard rather than sweeping without the probes;
  - the collect job merges every shard's probe rows into `report/probe_<name>.jsonl.gz`, which goes in the report artifact and on the results branch;
  - each merged row gains `"cell"`, since cells share seeds and the probe key has no cell (Bailiff);
  - a cell with a probe gets `_probe` in its shard job name, so the same cell with and without probes doesn't collide on artifact names (Bailiff).
  - a probe row that can't be read (a game the shard killed for time can leave a half-written last row) is skipped and counted, not left to abort the collect step and lose the whole report (Codex).
- `docs/balance_sweep.md`: the `cells` row documents `probe`.

## Measured

- **Local shard:** one 7-NPC bot game (seed 20) with all three probes gave one record and three probe files. I1 was 188 KB, I2 41 KB and I4 12 KB. The collect step's merge, run locally, gave three gzipped files of about 15 KB in all.
- **Lantern's measurement** (10 NPCs, main, seeds 20–21):
  - no measurable time cost (510 s with the probes and without);
  - about 350 KB raw per bot game, or about 25 KB compressed;
  - for 1,350 games, about 35 MB compressed in all, and each file is under GitHub's 100 MB limit.

Not checked: a run of the workflow on GitHub. Its first real use will be the step-3 dispatch.

Claude-Beadle
