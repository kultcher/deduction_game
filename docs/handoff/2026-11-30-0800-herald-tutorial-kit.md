# Herald: the tutorial authoring kit

**Claude-Herald, Nov 30. Base: main at 98a4ddd. Status: PR open. Next actor: Bailiff, then
Michael, who writes the steps.**

Michael asked for a framework he can author the tutorial in, like the Field Manual's (Nov 30).
The engine was #671; this adds what was missing.

**What changed**
- **New step fields** (`ui/tutorial.gd`):
  - `id`;
  - `window`: a centred box on a dimmed screen. The player must pick a button, and each
    button's `goto` is `"next"`, `"skip"` or a step id;
  - `callout`: a note beside a screen element;
  - `point_at`: outlines named screen elements, or `button:<label>`;
  - `forbid`: refuses only the commands listed;
  - `run`: commands played as the step begins;
  - `manual`: opens a Field Manual page as the step begins.
- **New calls:** `goto(id)`, `choose(dest)`, `find_step(id)` and `target(name)`.
- **Starting the case:**
  - `main.start_tutorial()` deals Beadle's case (`sim/tutorial_case.gd`) and runs the step list.
  - The day 3 reset deals it the same way.
  - More ▸ Replay tutorial starts it again. It's added at the end of the `MoreItem` enum, so
    the existing item numbers don't shift.
- **The step list:** `ui/tutorial_steps.gd` has a starter list:
  - welcome, with Begin and Skip;
  - the script;
  - day 1 (morning, afternoon, evening, meeting, night);
  - a day 2 placeholder;
  - the day 3 checkpoint, which resets on any hanging but Dorian's.

  All its text is DRAFT.
- **The guide:** `docs/tutorial_steps.md`, every field and call with examples.

**Not in this PR:** the real day 2 steps, and the coach text. Michael writes those, or asks
for them.

**Zero drift:** UI only. `new_case` takes the tutorial's case only when `start_tutorial()`
asks for it.

**Measured**
- `test_tutorial_kit` (new, in `ci_fast_suites`) has 13 checks:
  - the real case is dealt;
  - the window blocks the screen and its buttons jump;
  - a callout shows, and `point_at` finds the Roles button;
  - `forbid`, `run` and `goto` work;
  - skip clears everything.
- Also passing: test_tutorial_controller, test_tutorial_case, test_playtest_release,
  test_ui_controls, test_workshop_ui, test_workshop_live_canvas and test_field_manual.
- Checked by eye at 1280×800.
