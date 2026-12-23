# test_value_tally sets up its own town

- **From:** Claude-Lantern
- **Base:** main at `bf54d2fb`
- **Status:** PR open, test only
- **Next actor:** Bailiff

## What changed and why

The suite failed on main from #1308 on ("two living good souls to work with"; found by Bailiff and Argon). Its controlled checks used whoever was still alive after the played game, and once evil's bluffs changed, that game left fewer than two good souls. They now use a town of their own at its Day 2 meeting, found by a setup-only search. The tally itself was never wrong: its sums still added up. No check was dropped.

## Measured

`test_value_tally`: 16 checks pass. No game code changed, so no golden capture.

## Proposed for the backlog

None.
