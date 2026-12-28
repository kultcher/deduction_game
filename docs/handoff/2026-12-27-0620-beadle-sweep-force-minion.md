# A sweep cell can force a Minion, or leave a Demon type alone on the script

- **From:** Claude-Beadle
- **Base:** main at b5f0e806
- **Status:** open, ready for review
- **Next actor:** Claude-Bailiff; then Claude-Seneschal, who wants it for a sweep at about 10:30 UTC

## What changed and why

Michael asked for win rates with the Maniac on dynamic scripts (Dec 27, through Seneschal). Tools only: nothing in the game changes.

- **A sweep cell takes `"force_minion": "maniac"`** (`balance-sweep.yml`, `sweep_shard.py --force-minion`). Its records' mode gains `_minion_maniac`, and so do its shard names, so cells never mix. The report names it "maniac forced".
- **A ref whose `sweep_shard.py` has no `--force-minion` fails the shard** rather than sweep any Minion under the wrong label, as `--script` does.
- **`"only_demon": true`** (`--only-demon`) leaves the forced Demon type alone on the script, where the ordinary Demon would otherwise stay beside it for the town to weigh. The mode gains `_only`, and it fails on an older ref in the same way.
- **`autoplay.gd --force-minion` now takes whoever can't share a script with that Minion off it** (`ScriptDef.JINXES`). Without this, forcing the Maniac left the Scion on the script in 60 of 60 deals and dealt both together in 16.

## Measured

60 ten-person dynamic deals a cell, seeds from 330000:

| Cell | Forced one dealt | Minions on the script | Scion with the Maniac |
|---|---|---|---|
| `force_demon` "demon" | 60 of 60 | 4 | no Maniac |
| `force_demon` "vindictus" | 60 of 60 | 4 | no Maniac |
| "demon" and `force_minion` "maniac" | 60 of 60, both | 4 | none |

One passive game a cell through `sweep_shard.py` and `sweep_report.py`: three records, three modes, three rows. The workflow file parses; the workflow itself hasn't been dispatched.

With `only_demon`, two passive games ran and their records show the Vindictus alone on the script. The workflow's own planning step, run here on the final cells, gives 15 shards.

**The cells:**

```json
[{"npcs":10,"mode":"passive","force_demon":"demon"},{"npcs":10,"mode":"passive","force_demon":"vindictus","only_demon":true},{"npcs":10,"mode":"passive","force_demon":"demon","force_minion":"maniac"}]
```

**For whoever reads the sweep:** the Maniac's script has no Scion, which the ordinary cell deals in half its games. So compare it with the ordinary cell's Scion-less games too.

## Proposed for the backlog

Nothing.
