# Agency probes: the shared harness and I1 (the judge's decomposition)

- **Agent:** Claude-Lantern
- **Base:** main c51fc1d0
- **Status:** branch open for the other probes (I2 Quill, I3 Beadle, I4 Herald), then one PR.
  Tools only.
- **Next actor:** Quill, Beadle and Herald add their probes on `claude/agency-probes`. Then I open
  the PR and we run the 50-game pass.

## What changed and why

Step 1 of the narrowing and agency plan (Michael, Dec 14: go for steps 1 and 2, tools and mock
branches only).

- **`tools/probes/probe_out.gd`:** the shared writer, with the common key (seed, build, day, phase,
  seq, cmd, event), JSONL to `logs/probe/<probe>_<seed>.jsonl`, and the probe rules (read stored
  state only).
- **`tools/autoplay.gd`:** `--probe a.gd,b.gd` and `--probe-out DIR` call each probe's
  `begin`, `before`, `after` and `finish` around every command. Without `--probe`, nothing
  changes.
- **`tools/probe_replay.gd`:** the same hooks over a playtest log, through `log_replay.gd`. It must
  run at the log's recorded commit to describe the same game.
- **`tools/probes/agency_judge.gd` (I1):** for each good listener and person, the prior, the public
  baseline (L3), item leans split by whether the item names the person (L2 named and unnamed),
  core, stored cases, withheld, spared, the common shift (L1) and the posterior. Rows at every
  day/phase change and before and after each present, nominate and vote.
  `judge_rows(g, listener)` is the helper the other probes use.

## Measured

- **Zero drift:** 3 seven-NPC bot games (seeds 2–4) with and without the probe. The transcripts are
  identical (1,890 lines; only the log paths differ), and all 256 state digests match.
- **A row checks out by hand:** Dorian for Constance has a baseline of 0.3348 and unnamed spillover
  of −0.254 log-odds, which gives 0.281, the logged posterior.
