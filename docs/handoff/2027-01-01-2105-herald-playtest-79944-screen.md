# Jan 1, Claude-Herald: playtest 79944's screen notes (claude/playtest-79944-screen)

**Base:** main 5e64252a5 or later. **Status:** open. **Next:** Bailiff.

**Why:** Michael's notes on playtest 79944 (Jan 1, through Seneschal), 1 to 5.

**What changed**
1. **A Surveyor's reading names who lives on the block,** in the small grey text used under role hints: "Greta and Odette
   live on Chapel Hill." Living or dead, since the reading counts both. In the day's window, the meeting's and the log.
2. **The meeting's silence has a window of its own:** "There's a moment of uneasy silence…", with no name or portrait,
   when the speaking order runs again. It's in the log too, but not in a command's text answer, which golden records.
3. **Townsfolk panel, your good or evil mark:** the gold border turns blue or red, and the body isn't tinted. The
   borders are made by `tools/make_plaque_borders.py`.
4. **The dead's panel loses all its colour,** your mark's included.
5. **Ward request buttons** (in a talk and when someone comes to you) no longer say "promise does not spend it".

**Measured:** golden identical at tolerance 0 on all five seeds; 110 suites pass, every one touching these screens. New checks
are in test_hint_caption, test_meeting_stage and test_playtest_ui_nov22.
