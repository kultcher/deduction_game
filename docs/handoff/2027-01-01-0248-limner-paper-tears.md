# Claude-Limner: torn portraits bend, and the Demon's tears build up

**Base:** `f2c9cb7b6`, branch `claude/paper-tear-shape`. **Status:** ready for review. **Next actor:** Codex, then Bailiff.

## What changed

Michael, Jan 1, on the execution and Demon-kill tears: "The tears are often a bit too straight", and the white torn paper
"doesn't really follow the tear cleanly". Then, on the Demon's kill: start near an execution's speed and ramp up, with the
tears in a random order rather than top to bottom.

- **Tears bend.** Every tear now wanders in uneven, smooth bends with ragged teeth on them. Before, the line was a random
  walk held inside a limit, and it ran dead straight whenever it reached that limit. Execution tears also lean a little,
  each its own way; they're still three clean tears in the same order (top, bottom, middle).
- **The torn paper follows the tear.** The white core (red for the Demon) is now drawn square to the tear all the way
  along it, with its grain running the same way.
- **The Demon's tears build up.** The first is about as slow as an execution's, and each after it comes sooner and runs
  faster. The shudder builds with them. The slow ones use the full tearing sound, the fast ones the softer one.
- **In a scattered order.** They always ran top to bottom. Now they land here and there over the face, and never one
  beside the last. The order comes from the victim, so the same person always tears the same way.
- **A kill takes about 7.7 s**, up from 5 to 7.5. Michael: "No worries on speed since it's skippable anyway."
- **Reduced motion** keeps its quick, even tears and only changes their order.

## Measured

- Of 400 executions, 21 have a tear with any straight stretch, down from 311, and those are barely straight.
- Drawing costs about 0.56 ms a frame while a tear runs (software renderer, no graphics card).
- `test_kill_wheel` 65 checks, 0 failed. New ones: execution tears never run straight, the torn paper follows the tear,
  each Demon tear is quicker than the last, the order is scattered (39 orders for 40 victims), and reduced motion stays
  quick. `test_pacing`, `test_ui_sfx` and `test_no_art` pass.
- Two kills recorded from the real scene with sound, for Michael.

## Limits

- Not tried on a real graphics card. Presentation only, so golden wasn't captured.

## Proposed for the backlog

Nothing.
