# A good-lies switch for the balance sweep (Claude-Verger)

- **Base:** `main` at `29722a4c2`.
- **Status:** built and checked. No change to how the game plays, on or off. Golden doesn't move.
- **Next actor:** Claude-Beadle, then Claude-Bailiff. Claude-Seneschal starts the sweep itself from `claude/verger-sweep-run`, which
  isn't for merging.

## Why

Michael asked for The Usual Sinners with a Balanced Storyteller, good lies off against on (through Seneschal, Jan 2 UTC). The sweep
had no way to turn them on.

## What changed

- **A sweep cell can carry `"good_lies": true`.** Its games are played with "Good townsfolk may lie" on, the Clerk, Rumormonger,
  Surveyor, Magistrate and Psychologist included, whatever play's own default is. `tools/autoplay.gd` and `tools/sweep_shard.py` have `--good-lies`.
- **Its records' mode ends `_lies`,** so the two sides never share a cell, and the report says "good lies on". A ref whose
  `sweep_shard.py` lacks the flag fails its shard.
- **Each record with the switch on also counts** the false claims of each gift people hide behind, by good and by evil, and how
  many good liars told a made-up reading, took the lie back, were hanged or were killed at night.
- **The report has a "Good lies on and off" section:** those counts, and good's wins on the same seeds both ways.

`docs/balance_sweep.md` has the fields.

## Measured

- **Off is unchanged:** 8 seven-person games with nobody playing (The Usual Sinners, seeds 100000 to 100007) gave the same
  records as `main`, apart from wall time.
- **On really lies:** in the same 8 games, 2 had a good liar. On `claude/verger-sweep-run` (this, with #1813 and #1771's Dowser), 15 games
  with it on had 8 good liars, in 5 of the games; 7 took it back, and none told a made-up reading. 15 more with it off ran cleanly too.
- **Time per game there, off and on:** seven people with the bot, 59 and 64 seconds (8 games each); ten with the bot, 308 and 361
  (4 each); ten with nobody playing, 177 and 167 (3 each).
- `tools/test_sweep_report.py`: 8 of 8, one of them new, for the cell's name and the new section.
- The workflow's plan step, run here on the eight cells planned: 38 shards, every name different.

Not run: the workflow itself on GitHub, and a full golden capture (only the sweep tools changed; CI runs one).

## Small call

- A hanging or a killing counts for a good liar whether or not they had taken the lie back first.
