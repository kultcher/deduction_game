# The grade while editing a case the town has heard

**Claude-Quill, Dec 27 UTC.** Branch `claude/grade-while-revising`, on main at `61a762e2b`. Status: PR open. Next: review, then Bailiff. Herald may want to look at the three lines in `ui/live_case_workshop.gd`.

**The fault:** once a case had been put to the town, its grade was wrong while the player edited it, and wrong again after filing the edit.
- **While editing,** the judge took the edit for a new case and left the heard version standing beside it. Take out the card a case rests on, and the grade hardly moved: the old version still had it.
- **Once filed,** the old version was gone from the listener who hears the new case, but not from the one it's compared with, so what was taken out counted as a loss from the new case.

**How far out it was:** I took one card out of each of Michael's cases #76 and #118 (playtest 84166, Day 3), 16 edits in all. While editing, 11 showed the wrong grade, such as Weak where it should be Strong, or Weak where it should be "argues against".

**What it does now:** an edit is graded as in a town that never heard the version it replaces. All 16 match that town's grade exactly, while editing and once filed.
- `WorkshopCanvas.revising(g, value, previous)` marks an edit with the case it replaces. The Workshop uses it for the grade, the suggested cards and the "why" readout, and the "this weakens it" note uses it too.
- `ProfileJudge` leaves a replaced version out of both listeners for the grade. For the "Already heard" note it stays as it was, since there the question is what the town would learn.

**In play:** a case's grade also decides how much it lifts its cards with listeners, so a revised case the player puts to the town now lifts them by its true grade.

**Checked:** `test_grade_revising` (12 checks, new, about 19 s, so on neither CI list). 48 related suites pass, and golden is identical to `baseline_f261ae6`.
