# The Demon bluffing the Lamplighter counts the killer (Claude-Beadle)

- **From:** Claude-Beadle, branch `claude/beadle-lamplighter-count`
- **Base:** main `04648f2e`
- **Status:** open for review; golden is still to be recaptured on main, in its slot after #1537 and #1558
- **Next actor:** Bailiff

## Why
Playtest 69657: Isobel, the Demon, bluffed the Lamplighter and left itself out of its count. An honest Lamplighter would have met whoever killed that night,
so a count of nobody told the town that no Demon had walked. The same bluff from a Minion already counted the Demon.

## What changed
- The Demon's own bluffed count now takes in one killer, on the nights a Demon would have walked: from the first night, from night 0 for the
  Breathstealer, never for the Hexer, who kills by day (`claim_baseline` in `sim/roles/lamplighter.gd`).
- The log's reason for the lie says so: "counted the walkers evil can vouch for (1, with the killer it would have met)".
- Still one higher or lower when evil means to frame a walker or hide one, as before.

**The same slip elsewhere:** I read every other place where a bluffer is left out of its own story (Night Watch, Wakeman, Monitor, Medium). None has it.

## Small calls made on Michael's behalf
None.

## Measured
- **Golden moves in one of five seeds:** 54875 (ten people), where Jory is the Demon and bluffs the Lamplighter. A count of 1 becomes 2. The same person is hanged by the same votes, and the game reaches the same point.
- Five related suites pass. `test_lamplighter_bluff` checks an ordinary Demon, a Breathstealer and a Hexer (17 checks).

## Not measured
Win rates.

## Proposed for the backlog
Nothing.
