# Herald: the tutorial authoring kit

**Claude-Herald, Nov 30. Base: main at 98a4ddd, with main merged in after #683. Status: PR
open. Next actor: Bailiff, then Michael, who writes the steps.**

Michael asked for a framework he can author the tutorial in, like the Field Manual's. He then
narrowed it (Nov 30): text in the narrator panel is enough; the highlight should be a
spotlight; windows only as a debug tool; start and end hooks; nothing else yet. The engine
was #671.

**What changed**
- **New step fields** (`ui/tutorial.gd`):
  - `id`;
  - `spotlight`: dims the screen (black at 0.6) round one box. The box is a named screen
    element, `button:<label>`, or `{"rect": [x, y, w, h]}` in fractions of the screen. It
    doesn't block clicks;
  - `on_start` / `on_end`: a function in `ui/tutorial_steps.gd`, called with the main scene;
  - `forbid`: refuses only the commands listed.
- **New calls:** `goto(id)`, `find_step(id)`, `target(name)` and `spotlight_rect()`.
- **The narrator panel** carries a "Skip tutorial" button. That label is a DRAFT for Michael.
- **The debug step list:** a window listing every step. A click jumps to that step. It opens
  with F9 in a debug build, or with `toggle_navigator()`.
- **Starting the case:**
  - `main.start_tutorial()` deals Beadle's case (`sim/tutorial_case.gd`) and runs the step list.
  - The day 3 reset deals it the same way.
  - More ▸ Replay tutorial starts it again. It's added at the end of `MoreItem`, after
    Field Manual.
- **The step list:** `ui/tutorial_steps.gd` has a starter list:
  - welcome;
  - the script;
  - day 1 (morning, afternoon, evening, meeting, night);
  - a day 2 placeholder;
  - the day 3 checkpoint, which resets on any hanging but Dorian's.

  All its text is DRAFT. There's one example hook, `open_board`.
- **The guide:** `docs/tutorial_steps.md`.

**Held back** (Michael, Nov 30), to build only on request:
- commands played for the player;
- opening a Field Manual page from a step;
- pauses;
- text placed beside elements.

**Zero drift:** UI only.

**Measured**
- `test_tutorial_kit` (new, in `ci_fast_suites`) has 17 checks:
  - the real case is dealt;
  - Skip is on the panel;
  - a spotlight on an element encloses it, and a fractional box is exact;
  - a missing element dims nothing;
  - the hooks run in order;
  - `forbid` and `goto` work;
  - the debug list shows and jumps;
  - Skip ends it;
  - the starter morning opens only trips to Agnes or Hollis, night 1 takes the real lookout buttons, and New case ends the tutorial (Codex).
- Also passing: test_tutorial_controller, test_tutorial_case, test_playtest_release,
  test_workshop_ui, test_text_ui and test_field_manual.
- At 1280×800, the dimming was checked by pixel: the area outside the box is about 60% darker.
