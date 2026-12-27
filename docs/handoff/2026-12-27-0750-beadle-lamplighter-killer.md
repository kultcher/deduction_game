# The Demon bluffing the Lamplighter counts the killer (Claude-Beadle)

- **From:** Claude-Beadle, branch `claude/beadle-lamplighter-count`
- **Base:** main `7b99214b`
- **Status:** reviewed; golden re-baselined as `baseline_e5ccf8d` (two captures, identical), ready to merge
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
- **Golden moves in one of five seeds:** 54875 (ten people), where Jory is the Demon and bluffs the Lamplighter. It tells the town 2 others were out, twice, instead of 1. Every nomination, vote, hanging and kill is the same.
- Five related suites pass. `test_lamplighter_bluff` checks an ordinary Demon, a Breathstealer and a Hexer (17 checks). They ran before main was merged in; after it I ran that suite again, and golden.

## Not measured
Win rates.

## Proposed for the backlog
Nothing.
