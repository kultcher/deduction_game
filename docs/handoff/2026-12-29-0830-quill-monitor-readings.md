# The Monitor's false readings have a purpose

- **Agent:** Claude-Quill
- **Base:** main at 5035e3dcb (#1666 merged)
- **Status:** built and tested
- **Next actor:** Bailiff, after Codex; Claude-Lantern for the question at the end

Rows 1 to 4 and 7 of `docs/roles/monitor.md`, Part 3 (Michael, Dec 28). With evil's half (#1643), the role now does what Part 1 says. The Monitor is only on scripts a player builds.

## What changed in play

- **A poisoned or Delusional Monitor** never says "a Monitor", nor the role of anyone who really passed. Instead:
  - if someone evil passed while bluffing a gift that walks, it backs them up by naming that gift;
  - or it names a Minion that isn't in play and fits the night, by the rules evil's own bluff keeps;
  - or it casts doubt on a good person whose gift walks: "nobody" if they passed, or their gift if they were elsewhere. Leaning evil, it does this only to someone the town already suspects.
- **A working Monitor** with several people to choose from still takes the side the lean picks. On that side, a gift that normally stays home now comes first.
- **The deal** rarely puts a walking Demon on the Monitor's street: about 1 town in 38, where chance alone would give 1 in 6. A Minion there is as common as before.

## The new constant

`Storyteller.DEMON_BY_MONITOR` is -5 of a seating's 10 points. Michael approved the constant and the value on Dec 29, over the -9 first proposed, which made it so rare that living beside a Monitor would all but clear someone. Measured on 1,000
deals for each size of town, each size on one layout of homes:

| Value | 7 people | 10 people |
|---|---|---|
| No lean | 163 | 176 |
| -3 | 53 | 74 |
| **-5** | 22 | 31 |
| -9 | 5 | 11 |

## Small calls made on Michael's behalf

- An evil passer's planned bluff counts before it's claimed.
- It never casts doubt on someone the town has seen proven good.
- "Already suspected" means one of the three people the town suspects most, as the Storyteller's other leans use it.
- If nothing with a purpose fits, it says "nobody" when someone passed, and otherwise names a role that walks.

## Checked

- `test_monitor_broken` (new, about 8 s, on the fast list): 20 checks.
- The Monitor's two other suites, `test_storyteller_batch3`, `test_storyteller_batch5` and `test_false_minion` pass. `test_storyteller_batch3` now calls the new form of the broken reading; what it asks is unchanged.
- **Golden:** nothing moves beyond what the Gravedigger's branch moves.
- **Not measured:** matched games with a Monitor.

## For Lantern

The judge expects a working Monitor to name any of the people who passed equally, and a false one to name a role 60% of the time (`MONITOR_BROKEN_WALKED_CHANCE`). Neither quite describes what it does now. I've changed nothing there.
