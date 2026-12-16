# Lantern: an evil Monitor's "no one walked" is contested by its alignment

- **Agent:** Claude-Lantern
- **Base:** main `6361072`
- **Status:** PR open, zero drift. Next actor: Bailiff.

## What changed and why

A Monitor's "no one walked by my house" keeps everyone else's route off its block in the movement model. It was scored as if the Monitor were honest in every world. So an evil Monitor's false "nobody walked" cleared a teammate who walked as firmly as a true one did, and the clash with a walk the listener knew of weighed only on the walker. Michael decided (Dec 4) to contest it by the teller's alignment, as sightings are.

- `LiveActivity._sighting_contests` now treats a Monitor's "nobody walked" like a sighting by its teller about everyone it would keep off the block. In a world where the Monitor is evil, each person's movement is mixed with their profile without the report. This works the same way as an invented sighting: an invented report is weighed as likely as an honest one, from what an outsider could know.
- A "walked" report is unchanged: its role table already lets an evil teller say anything. A duty-only copy pins nothing and isn't contested.

## Measured

- New suite `test_monitor_nobody_contest` (fast list). The Monitor lives on the Square and says no one walked; the listener knows a was out on the Square. Against the all-good world:
  - Before: the Monitor being the Demon explained the clash ×1.23, and the Monitor being a Minion ×1.00.
  - After: ×8.0 and ×7.8.
  - Worlds where the Monitor is good are unchanged.
  - Three of the four checks fail without the fix (the unchanged good-Monitor world passes either way).
- When the walk is public knowledge, the contest moves little. An honest Monitor's "nobody" is then already unlikely from an outsider's view, so the invented one isn't favoured. This follows the sighting contest's design.
- Golden: identical at `--tol 0` (no golden seed deals a Monitor). Two captures were identical.
- Suites: `test_sighter_contest`, `test_monitor_rework`, `test_codex_fixes`, `test_workshop_live_activity`, `test_relayed_alibi` and `test_cs_tuning_parity` pass.

## Notes

- The Monitor counts as one sighter for every person. `SIGHTER_CONTEST_MAX` keeps the most-cited sighters per person, so on a night with several sighters the Monitor can be the one left out.
