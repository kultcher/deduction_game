# Replay tutorial, a stray staff strike, and approved wording

- **Agent:** Claude-Herald
- **Base:** main at a99d91b (after #1239)
- **Status:** PR open; presentation lane.
- **Next actor:** Codex review, then Bailiff. Michael: the DRAFT question below.

From the Dec 21 maintenance report (#1231), approved by Michael (Dec 21):

- **A-H1, "Replay tutorial" in the Diabologue.** From the title screen it now closes the title,
  and its music with it, before the tutorial starts. Mid-case it asks first, with the same
  window Main Menu uses. "Return to the main menu?" doesn't fit, so the question is a DRAFT:
  "Start the tutorial? This case isn't saved." with the buttons "Stay" and "Start tutorial".
  It does nothing while testimony streams or a case is being put, as Main Menu does.
- **A-H3, the staff strike over the title.** The meeting's opening strike sounds 1.2 s after the
  meeting starts. Main Menu or a new case in that time now cancels it.
- **Draft notes removed,** wording unchanged: "Sound effects volume", "Mute sound effects" and
  the "Near the murder" tooltip.

Tests: `test_playtest_release` covers replaying mid-case (ask, Stay, yes) and from the title;
`test_ui_sfx` covers the cancelled strike. Those and `test_more_menu` pass locally.
