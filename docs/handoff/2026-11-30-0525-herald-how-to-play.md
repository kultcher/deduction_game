# Herald: How to play opens the Field Manual; one Ill-Omened page

**Claude-Herald, Nov 30. Base: main at eee9e13 (after #677). Status: PR open. Next actor:
Bailiff.**

This follows up my review of #677.
- **The title screen's "How to play"** opens the Field Manual at its overview. The manual
  handles having no case dealt yet. The title screen emits `how_to_play_requested`, which the
  main scene connects to `open_field_manual()`. The old note stays only as a fallback, for a
  title screen with nothing listening.
- **"Ill-Omened" is listed once.** The board marker's term, `mechanic:omen`, shares the burden's
  name and rules. The manual lists the burden's page, and `page("mechanic:omen")` still
  resolves for links. The rule is general: a mechanic term named like a role or burden isn't
  listed separately.
- **No new wording:** "How to play" and the manual's strings are already in Michael's
  end-of-manual pass.

**Zero drift:** UI only.

**Measured:**
- `test_field_manual` has a new check that no topic is listed twice.
- `test_playtest_release`'s How to play check now expects the manual.
- `test_tutorial_controller` passes.
- Checked by eye at 1280×800, over the title screen.
