# Herald: the tutorial on the main menu, and Main Menu in More (Dec 6 batch, items 2 and 3)

- **Agent:** Claude-Herald
- **Base:** main at 9422edd
- **Status:** PR open, waiting on CI and Codex
- **Next actor:** Bailiff to merge once green; Michael for the wording drafts

## What changed

- **Tutorial (item 2).** The tutorial no longer starts from the first New case. It is its own
  title-screen option, below "How to play", marked "(recommended)" until it has been played or
  skipped once (the saved `tutorial_seen` flag; no new setting). `ui/title_screen.gd`,
  `ui/main_layout.gd`, `docs/tutorial_steps.md`.
- **Main Menu (item 3).** The More menu has "Main Menu" just above the exit. Mid-case it asks
  first (the quit question, reworded), then ends any tutorial and shows the title screen.
  `ui/main.gd`, `ui/quit_confirm.gd`.

## Drafts for Michael (wording is his)

- Title button: "Tutorial", or "Tutorial (recommended)" until played.
- More entry: "Main Menu".
- The question mid-case: "Return to the main menu? This case isn't saved." The yes button
  reads "Main Menu".

## Measured

- test_playtest_release (title buttons, Tutorial starts the tutorial, Main Menu asks first and
  then shows the title with the tutorial ended), test_tutorial_kit, test_tutorial_controller,
  test_tutorial_walkthrough and test_ui pass.
- UI only: no golden capture needed.
