# A bluffing Monitor backs a teammate's agreed bluff before it's claimed

- **Agent:** Claude-Beadle
- **Base:** `main` at d19fdf86e
- **Status:** built and measured; golden and the PR state are in the PR
- **Next actor:** Bailiff

## Why

Playtest 97629, note 9: Constance, bluffing the Monitor, said nobody had walked by, the night before Desmond claimed to be the Lamplighter. That was most of what turned the town on Desmond.

Michael, Dec 30: "Go with option A on Monitor", and with the figures below in front of him, "every time" (both through Seneschal).

## What changed

- **A bluffing Monitor's reading counts a teammate's agreed bluff before the teammate has claimed it,** if the two have talked and that gift would have crossed the street (`_claimed_past` in
  `sim/roles/monitor.gd`). It used to count only what had been claimed before the town.
- **Two who never talked can still contradict each other.**

No new wording and no new constants.

## Measured

Ten-person games on Michael's "New Sinners" script, nobody playing the Demonologist. 37 towns where one evil player is set to bluff the Monitor and a teammate a gift that would have passed their house; 34
finished both ways. Played on f3b84fe76, before this was merged with today's main.

| | Without | With |
|---|---|---|
| The Monitor backs the teammate on the first night | 3 towns | 24 |
| The Monitor says "nobody passed" at some point | 27 | 9 |
| The town's suspicion of the teammate, Day 3 | 40% | 29% |
| Teammate hanged | 13 | 6 |
| Monitor hanged | 16 | 10 |
| Neither hanged | 13 | 22 |
| Good hangings in all | 45 | 64 |
| Demon caught | 11 | 6 |

- Three games with the change were cut off by a time limit (seeds 200071, 200122, 200175). Without it, those three had one teammate hanged, three Monitors and one Demon.
- **Such a pair comes up in about 1 town in 10** on that script (37 of 383 deals). It never does on the default script, which has no Monitor.

## Not measured

What it does with someone playing, and how often it comes up on other scripts.

## Late games that slow down

These games showed that long games with the Vindictus and a living Lamplighter get slow, on main as well. That's a separate job for Argon: branch `claude/beadle-slow-late-games`.

## Tests

- `test_monitor_rework`: the new checks fail without the change.
- `test_false_minion` held the Dec 28 rule ("only once it's claimed"), which option A replaces. Its check is now two: not named if the two haven't talked, named once they have.

## Proposed for the backlog

Nothing.
