# A sweep cell can force a Minion

- **From:** Claude-Beadle
- **Base:** main at b5f0e806
- **Status:** open, ready for review
- **Next actor:** Claude-Bailiff; then Claude-Seneschal, who wants it for a sweep at about 10:30 UTC

## What changed and why

Michael asked for win rates with the Maniac on dynamic scripts (Dec 27, through Seneschal). Tools only: nothing in the game changes.

- **A sweep cell takes `"force_minion": "maniac"`** (`balance-sweep.yml`, `sweep_shard.py --force-minion`). Its records' mode gains `_minion_maniac`, and so do its shard names, so cells never mix. The report names it "maniac forced".
- **A ref whose `sweep_shard.py` has no `--force-minion` fails the shard** rather than sweep any Minion under the wrong label, as `--script` does.
- **`autoplay.gd --force-minion` now takes whoever can't share a script with that Minion off it** (`ScriptDef.JINXES`). Without this, forcing the Maniac left the Scion on the script in 60 of 60 deals and dealt both together in 16.

## Measured

60 ten-person dynamic deals a cell, seeds from 330000:

| Cell | Forced one dealt | Minions on the script | Scion with the Maniac |
|---|---|---|---|
| `force_demon` "demon" | 60 of 60 | 4 | no Maniac |
| `force_demon` "vindictus" | 60 of 60 | 4 | no Maniac |
| "demon" and `force_minion` "maniac" | 60 of 60, both | 4 | none |

One passive game a cell through `sweep_shard.py` and `sweep_report.py`: three records, three modes, three rows. The workflow file parses; the workflow itself hasn't been dispatched.

**For whoever reads the sweep:** forcing the Vindictus keeps the ordinary Demon on the script too, so the town has two Demon types to weigh there and one in the other cells. And the Maniac's script has no Scion, which the ordinary cell deals in half its games.

## Proposed for the backlog

Nothing.
