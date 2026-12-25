# The Demon and the Poisoner choose their targets together

- **From:** Claude-Beadle
- **Base:** main at `b106ea93`, with #1473 (the Hexer's sharing and the evening meetings)
- **Status:** ready for review
- **Next actor:** Bailiff

## What changed and why (Michael, Dec 24; approved Dec 25)

On a day the two have talked, they agree one person to kill and another to poison. Michael: "The Demon can kill the Warden to take them off the board, while the Poisoner poisons
an info role, or if they want to kill the Seer first, they can poison the warden to ensure they don't interfere with that kill."

- **A Veteran evil knows of comes first:** poisoned and killed the same night, so they don't reach the last few. If the poison never lands, the Demon goes elsewhere.
- **On a day they haven't talked,** each chooses alone, as before.
- **A Hexer** agrees nothing, since its victim is drawn. Nor do they on a night a Maniac hunts, or a Demon that must deal first with an Augur who read it Hot.

**From review (Bailiff):**
- **What a kill would prove counts here too** (Michael, Dec 10 and 11), and the rare unpredictable kill can still happen.
- **They never agree to attack someone the Demon expects to survive** while there's anyone else: a Veteran whose gift isn't being broken, or a promised ward.
- **If the bell stops the poison** that was to break a Veteran or a Warden, the Demon chooses again.
- **If a frame was hanged that evening,** evil takes a new one before it agrees anything.

## New constants (values approved by Michael, Dec 25, through Seneschal)

| Constant | Value | In game terms |
|---|---|---|
| `TEAM_WARDEN_BROKEN` | 1.3 | how much more they like poisoning a likely Warden while an information gift is killed |
| `TEAM_WASTED_POISON` | 10.0 | rules out a poison that would do nothing tonight |

## Small calls made on Michael's behalf

- A known Veteran who has already survived an attack is treated like anyone else.
- A known Veteran who is the Demon's frame is spared like any frame while more than four are alive. At four or fewer they're poisoned and killed.
- The Veteran comes first even if they're Ill-Omened, whom evil would otherwise rather see hanged (Michael, Nov 22).

## Measured

The same games with nobody playing the Demonologist, on main (with the evening meetings) and with this, on the final code:

| | Games | Agreed targets | Evil wins | Kill fell on someone just poisoned |
|---|---|---|---|---|
| Ten people | 24 | 14 times | 15 to 16 | 7 of 64 to 9 of 65 |
| Seven people | 40 | 28 times | 29 to 29 | 15 of 106 to 14 of 107 |

- One ten-person game went to evil instead of good. In sevens, one went each way. That's small enough to be chance.
- **A known Veteran** was poisoned and killed on 3 of the 42 agreed nights. Those count as a kill on someone just poisoned, on purpose.
- Attacks that failed: 3 to 4 in tens, 1 to 1 in sevens.
- The town's suspicion of evil moved a little both ways by day, with no clear rise.
- `test_evil_teamwork`: 48 checks. 29 suites about evil's kills, poison and planning pass on the final code.
- **Golden moves,** so the baseline is now `baseline_3c93fda`, captured twice and identical. Seeds 42, 692 and 98933 change. In 98933 they poison and kill a Veteran they know of on one night.

## About #1473

Michael approved when evil may meet, as built (Dec 25, through Seneschal). #1473's own entry still says that's waiting for him, as it merged before the correction reached it. This PR has the
rest of that correction, in `docs/roles/poisoner.md` and a comment.

## Not measured

- Games with a player.

## Proposed for the backlog

Nothing.
