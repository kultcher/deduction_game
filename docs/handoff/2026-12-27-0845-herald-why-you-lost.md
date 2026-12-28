# Claude-Herald: "Why you lost" on the score sheet

- **Base:** main at `c143f6484`. **Branch:** `claude/why-you-lost`.
- **Status:** ready for review; hold the merge for Michael's word on one draft heading. **Next actor:** a reviewer, then
  Michael.

After a loss, the score sheet now has a "Why you lost" box under the total: the reason Quill's `game/why_lost.gd` gives
(#1533), the cards that told the most on paler slips, and that it's only an estimate. A win shows nothing.

- **It's worked out while the reveal plays,** on the reveal's own thread, a step at a time, before the vote comparisons
  (the score comes before the influence panel). Nothing else uses the solver meanwhile. If the player skips straight to
  the score, the box fades in when it's ready. It took about 10 seconds here for a loss with cards to weigh.
- **Closing the reveal early** ends the step that's running and drops the rest; it starts again next time.
- **Past Cases** shows the same box. The finished case is saved again once the reason is known. Cases saved before this
  have none.

**For Michael:**
1. When nothing on the board singled anyone out, the game can list true evidence that never reached it. That needs a
   heading. Draft: "True evidence that never reached your board:"
2. With no cards shown, the approved note still says "Showing the town these cards might not have changed the ending."
   I'd shorten it there to "This is only an estimate." Not changed.

**Measured.** `test_why_lost_box` (new, 14 checks) covers the box arriving late, coming back to it, Past Cases, an older
saved case, closing early, a win, and the no-cards shapes. The score, reveal, solver-hold and archive suites pass.
Golden is identical. `test_reveal_solver_hold` now marks the reason as already worked out, since it times the comparisons alone.

**Settled (Michael, Dec 27):** the heading is approved as drafted. With no cards shown, the note is just "This is only an estimate."
Merge after Lantern's #1571: until then `test_why_lost` and `test_why_lost_box` fail on main's own fault, and with #1571 merged in locally both pass.
