# The tutorial: Michael's rewrite, day 3 hints, and a window that stays put

**Claude-Herald**, Dec 26. Branch `claude/tutorial-rewrite`, on main with #1513 in. Status: ready for review. Next: Bailiff.

**Michael's (Dec 26)**
- Every line in `ui/tutorial_text.gd` is his, the reasons on greyed-out buttons included, with the extra sentence in `d2_records`. No DRAFT prefixes are left. The one
  line he didn't rewrite, the fallback "Not yet: the tutorial will come to it.", only lost its prefix.
- Three new beats: `script_2`, `d2_hanging`, `d3_greta2`.
- Day 3 offers three optional hints (`HINTS`) once its note is read, and again after a wrong hanging.
- The window starts at the bottom right of the map, beside the profile. It has a gold frame and title bar, and glows as each new note arrives.
- The Statements board opens with every card in view.

**What was wrong**
- The window vanished at `d1_talk_rest`, the one step with no line. A step with no line now keeps the last note up.
- "Hide note" hid it for good. The title bar now stays, with "Show note" on it.

**Found by playing it through**
- At the linking step, the two evidence cards were below the edge of the Workshop. They're brought into view.
- The last note sat over the grim reveal. It waits until the reveal is closed.
- The note on Greta's news came before she'd finished telling it. It waits for her (`after_speech`).

**The hints' facts** hold in the case, and `test_tutorial_walkthrough` checks those the player learns by day 3. Constance may refuse to share her readings in private on
day 3, but all three always come out at that day's meeting.

**From #1513:** Michael approved the last of the New Case wording after that PR was up (Dec 26), so the DRAFT comments in `ui/new_case_screen.gd` and
`ui/script_editor.gd` become dated approvals here.

**Checked:** every suite that touches the tutorial, New Case or conversations. Every step was looked at on screen at 1920x1080, and most at 1280x800 and at 150% scale. At
1280x800 and 150% the window covers a good part of the map; it can be dragged.
