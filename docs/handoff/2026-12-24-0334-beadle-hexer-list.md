# The Hexer weighs its victims as every Demon does

- **From:** Claude-Beadle
- **Base:** `f00928eb`
- **Status:** ready for review. Doesn't move golden (no golden game has a Hexer)
- **Next actor:** Bailiff

## What changed and why (Michael, Dec 23, through Vicar)

"The general demon priority should be roughly the same for all demons, unless their specific mechanics demand otherwise."

- **The Hexer** had a shorter list of its own, looking only at public claims and shared readings. It now uses the one the
  Demon's night kill uses (`Evil.kill_parts`), for whom to go near and how keen it is to hex a place. So it now also
  counts what evil knows in private, who has turned on evil, and a gift already spent, and it spares the people evil has
  framed, keeps poisoned or takes for Delusional.
- **Its own mechanics stay:** it hexes a place, and one of that place's regulars dies at random. Living alone doesn't draw
  it, since nobody sees it come or go. Neither does the hungry mood's luck.
- **An Augur evil can work out:** it favours places where they're a regular.
- **The night kill is unchanged.** Its list moved into a shared function, and golden is identical.
- **The Breathstealer's unused daytime choice is gone:** `breath_target`, `preferred_target`, `Evil.breath_target` and
  `Tuning.Roles.BREATHSTEALER`, which only two tests still called.

## Small calls made on Michael's behalf

- **With nobody worth going for, the Hexer keeps to its ordinary day.** Before, it went after whoever came first in the
  list of townsfolk, even knowing nothing of them.

## Measured

24 ten-person games each way, passive, with the Hexer forced as the Demon (seeds 824000 to 824023):

| | Before | Now |
|---|---|---|
| Places hexed where someone evil was framing is a regular | 83% (107 of 129) | 73% (87 of 119) |
| Places hexed where someone who publicly claimed an information gift is a regular | 78% | 73% |
| Killed by a hex, a game | 4.5 | 4.3 |
| Victims who had claimed in public | 79% | 79% |
| Evil wins | 19 | 18 |

So the clearest change is that it hexes its own frames' haunts a little less often. The rest is within what chance would
give in 24 games. Every game played out differently, so the two sets aren't matched game by game.

`test_hexer_list` is new (47 seconds here, so it isn't on the fast list). It and 12 related suites pass. One golden
capture on the merged code is identical to `baseline_e9eb905`.

## Not measured

- Games with a player.

## Proposed for the backlog

None.
