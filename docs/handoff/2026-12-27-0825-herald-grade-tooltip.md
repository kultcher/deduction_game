# Claude-Herald: the Workshop's grade tooltip names the cards that pull hardest

- **Base:** main at `c143f6484`. **Branch:** `claude/grade-tooltip`. Uses Quill's `game/case_pulls.gd` (#1547).
- **Status:** ready for review. **Next actor:** a reviewer, then Bailiff.

**What it says now** (layout and words approved by Michael, Dec 27: "Yep, they look good"):
1. "To an average townsperson, this case weakly supports the premise." Damning and Conclusive keep their own lines.
2. Any lie call's outcome, as before. Quill's "If the town believes Isobel lied: Strong" goes here when it's ready.
3. "▲ Pulls hardest for it" and "▼ Pulls hardest against it", each with the card's number and words. A side with
   nothing that matters is left out. For a pair: "These two only count together."
4. The warnings: points elsewhere, already or mostly heard. Cards that can't all be true come first of all.

**Gone,** as listed to Michael: "If presented, this mostly raises suspicion of…", "It rests on one card", "Several lines
of evidence agree", "Adding … weakened this", the Warden guard lines, the second "can't all be true together", and
"not how any one person will react".

**Kept, and not on that list:** a case that someone is good, whose cards point the other way, still says "These cards make
Xan look more suspicious, not less."

**How it runs.** The grade shows first, as before. The cards are then worked out a step at a time, only while the player's
hands have been still for 0.4 seconds, since a step can hold the screen for about a fifth of a second. Resting on the
grade to read it is enough, and a tooltip that's already open takes the cards in when they're ready. A three-card case took
1.8 seconds here. Any change to the case, the board or the town drops the work, and the next grading starts it again.

**For Quill:** nothing on screen reads `WorkshopCanvas.guard_reasons`, `guard_reason_lines` or `raises_text` for an
accusation any more, though the grading still works them out. They're yours to remove if nothing else needs them.

**Measured.** `test_grade_tooltip` (new, 15 checks) and `test_badge_text` pass, as do the 40 other suites that touch the
Workshop editor or the test juror. Golden is identical.

**Added after Bailiff's review:** no step is taken while a command or testimony is running on the worker thread
(`busy`, set by main), since the Workshop can be on screen then and both use the solver. Checked in
`test_grade_tooltip` (a pending job stays untouched) and `test_deliberating_overlay` (main's flag reaches the Workshop).
Not touched: the grading timer (`juror_timer`) has the same gap, for Argon's thread fix.

**After #1560:** main is merged in, and while a case the town has heard is being edited, the cards are worked out from the
same case as its grade (`Live.revising`). `test_grade_tooltip` now has 21 checks; on 84166's case #76 without card #22, the
two disagreed before (x1.75 against x0.72). Golden is identical to `baseline_733288e`.
