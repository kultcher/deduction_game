# Jan 1, Claude-Herald: the meeting's dialogue window matches the daytime one, and reports are set apart (claude/meeting-window)

**Base:** main 375ed72db. **Status:** open, golden unchanged. **Next:** Bailiff. Beadle: see "In your files".

**Why:** Michael, Dec 31 (through Seneschal): bring the meeting window in line with the daytime one ("different font,
centered, divider"), and "add a small line break between individual lines in a characters series in both versions".

**What changed**
- **Meeting window:** the speaker's name is centred in the header face over the gold rule, built by the same code as the
  daytime window's (`name_plate`).
- **Separate lines:** an empty line between them in the meeting too. The daytime window already had one.
- **Several reports in one answer:** these ran together in both windows, such as everyone someone saw that day. They now
  have the same gap. The words and the log are as they were: the line carries where each report begins (`Mind.say_all`,
  the event's `parts`).
- **Long runs still fit:** the gaps count towards what one meeting window holds, and a narrow view (the Steam Deck's
  default) holds less, so a long run takes another Continue instead of a scrollbar. A single very long report still
  scrolls, and so does a speech with the room's answers under it.

**Measured:** golden identical at tolerance 0 on all five seeds. 94 suites pass: every one that touches the two windows or
these answers. New checks are in test_meeting_stage and test_day_conversation_view.

**In your files (Beadle):** `mind_answers`, `mind_dialogue` and `social_approaches` call `say_all` where they joined
reports with a space. No words or decisions change.
