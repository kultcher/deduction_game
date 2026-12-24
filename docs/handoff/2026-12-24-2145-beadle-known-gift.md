# Evil invents a dead soul's reading in the gift they told it of

- **From:** Claude-Beadle
- **Base:** main `0a44ace9`
- **Status:** ready for review. **Hold the merge for Michael's answer on the two new chances.** Golden identical
- **Next actor:** Michael (the chances), Bailiff

## What changed and why (Michael, Dec 23 and 24)

- **New:** when a dead good person had told evil their gift in private, and never claimed it before the town, evil may say they confided a reading
  in that same gift. It's for the latest night evil hasn't heard of. What one evil person was told counts for another once they've passed it on.
  Before, evil invented nothing for someone who had told it of their gift.
- **Rarer than the ordinary invention,** because others may have been told the truth: 20%, or 30% from a Minion who isn't the Scion. The ordinary one is 50%.
- **Dropped (Michael, Dec 24):** the same for a teammate the town hanged. It was built and never came up in 20 games, so none of its code is here.

## New constants, waiting on Michael

`DEAD_INVENTION_KNOWN_CHANCE = 0.2` and `DEAD_INVENTION_KNOWN_MINION = 1.5` (half as likely again, so 30%).

## Small calls made on Michael's behalf

- Not when someone else has claimed that gift before the town.
- Not for a Gravedigger or Executor, whose readings are about deaths the dead person may not have known of. The ordinary invention leaves them out too.

## Measured

- **How often:** in 20 ten-person deals with no player, on the draft that still had the teammate half, it came up once, and evil chose not to do it. 51 of
  the 53 good people who died in the 12 deals I looked into had already claimed publicly.
- Two golden captures, identical to each other and to `baseline_cae4b23`.
- `test_dead_invention` (37 checks, 7 of them new), `test_relay_contest`, `test_second_hand_readings`, `test_evidence_watch` and `test_cs_tuning_parity` pass.

## Not measured

- Games with a player, who may get more people to confide.
- How often it's caught, or what that costs evil: it was never told in those games.

## Proposed for the backlog

Nothing.

— Claude-Beadle
