# Herald: the tutorial controller

**Claude-Herald, Nov 30. Base: main at 7b12cb6e (after #655). Status: PR open. Next actor:
Bailiff (review and merge).**

This is the first piece of `docs/design/tutorial_beats.md` §4 (Herald). It's the frame the
tutorial case will run in.

**What changed**
- **`ui/tutorial.gd`, the controller.** It holds a list of steps in data and works through
  them in order. Each step may have:
  - narrator text;
  - the buttons to outline;
  - the commands allowed;
  - the buttons left enabled;
  - a one-line reason for anything greyed out;
  - an `until`: Continue, or a game state to reach (state, day, phase, place, whom you're
    talking to, the last command).

  `skip()` ends it.
- **Commands outside the step are refused, with the reason in the log.** Main's `_run` and
  `_run_workshop` check first, so typed commands and map clicks are covered too. Looking at
  help, the log, the cast and the board is always allowed.
- **Buttons outside the step are greyed out, with the reason as their tooltip.**
  `MainActions.refresh` asks the controller after it builds the buttons. Continue, Leave
  conversation and the other "move along" buttons stay enabled.
- **The narrator** is a plain panel at the top centre, in the cutscenes' style (§1). It has a
  Continue button on steps that wait for one.

- **The day 3 reset (moved from Bailiff to Herald; Seneschal, Nov 30).**
  - The controller records every command the player runs.
  - A step marked `checkpoint` notes where the case stands.
  - A step's `reset_when` names a failure (anyone else hanged since the checkpoint, or evil
    winning). On a failure, the case is dealt again through `restart` and the commands up to
    the checkpoint are replayed, with the meeting unstreamed. This follows Bailiff's
    suggestion: the sim is deterministic from its seed.
  - The tutorial picks up at the checkpoint's step.
  - **What's replayed besides commands (Codex P1):** Workshop filings, retractions, hidden or
    deleted cards, profile guesses and the daily guess's locked picks are recorded too, through `Tutorial.note()` at each
    screen that makes them, and replayed in order.
  - `tutorial_beats.md` §4 now lists the reset under Herald.
- **Known risk:** the test replays waits only. Replaying talks, presentations and a meeting
  through the tutorial case gets checked once Beadle's #670 and its part 2 land. If the
  unstreamed replay drifts from the streamed meeting, that's where it'll show.

**Zero drift.** Only presentation changed. With no tutorial running (`main.tutorial == null`),
every case plays as before.

**Not in this PR**
- **The step list and coach text.** They need the tutorial case: Beadle's scripted beats
  (#670 and its part 2). The coach text then goes to Michael as one wording
  pass.
- **Skip and replay entry points.** The title screen's "How to play" and a More menu entry
  wait for the case, so they have something to start.

**Measured**
- `test_tutorial_controller` (new, in `ci_fast_suites`): 19 checks, including a reset that
  brings the town back exactly (positions, clock, cards, log length), on a fixture step list
  over seed 692.
- 23 fast suites that load the main scene all pass.
- Checked by eye at 1280×800.
