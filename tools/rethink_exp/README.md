Experiment, never merges: people don't rethink old clues until something prompts them (docs/design/rethinking_old_clues.md).
Rename the two .txt files to exp_rethink.gd and _probe_rethink.gd, then `python3 apply.py <worktree at the log's own build> <this folder>`, build, import, and
run tools/probe_replay.gd with res://tools/_probe_rethink.gd. `an.py` reads what it writes.
