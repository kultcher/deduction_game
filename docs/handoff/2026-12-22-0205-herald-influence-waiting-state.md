# The Grim Reveal's influence panel while the votes are weighed

- **Agent:** Claude-Herald
- **Base:** `codex/defer-influence` at a5ab6a76 (#1240), which this builds on.
- **Status:** PR open against that branch. Merge it straight after #1240, retargeted to main.
- **Next actor:** Codex review, then Bailiff.

#1240 compares votes in the background once the reveal opens, and showed a progress bar in place
of the whole influence panel until it finished. Michael approved a different waiting state
(Dec 21), built here:

- The panel opens at once with everything that doesn't need the votes: minds changed, both
  charts, the day strip.
- Only "Votes swayed" ("Still being weighed…") and the stories ("Working out what the town would
  have done without you…") wait. "Show the details" is greyed: "Ready once the votes are weighed."
- The stories' space is held, so the charts don't move when they arrive. The new text fades in,
  or just appears with reduced motion. The chosen day, the open tab and the scroll stay.
- No progress bar.

`influence_record.summary_so_far()` reads the record without finishing the queue; a pending vote
counts as unknown there. Nothing in the comparisons or their results changes.

Tests: `test_influence_reveal` checks the waiting panel, and that a filled panel reads the same as
one that never waited. `test_grim_reveal` checks that opening the panel leaves the queue alone.
Checked on screen at 1920x1080 with a stand-in 1.5 s comparison: the charts stayed at the same
height before and after. Frame pacing with real comparisons isn't measured here (see #1240).

## Added Dec 22: Close never waits, and nothing shares the solver

In #1240, Close waited for the comparison that was running: 2.4 s at worst in a rendered game on
a slow machine. Bailiff agreed the fix belongs here.

- **Close:** the reveal leaves the screen at once. If a comparison is running, the empty overlay
  stays only to keep clicks and keys from the town until it ends (a third of a second typically).
  The rest of the queue waits for the reveal to be opened again. The thread isn't left running
  under a usable town, because the comparisons share the solver's static caches with the
  Workshop.
- **What else could use the solver while a comparison runs** (Bailiff's check). Two things on the
  main screen could, and both now wait for the reveal to go:
  - the Workshop re-judges a case on a 0.45 s timer after a refresh, so one left open at the end
    of a case could judge behind the reveal. The case board is paused while the reveal is up.
  - a late screen or sidebar refresh (the meeting settling, a vote count ending) reads the
    Workshop's view. `main._refresh_all` and `_refresh_side` hold until the reveal has gone.
  The reveal's own screens (the grimoire, the lies, who told whom, the cards) don't reach
  `workshop/`: read by hand, and traced in the code graph, whose search stopped at its limit. A new
  case or quitting still joins the running comparison first.
- Tests: `test_grim_reveal` (Close returns at once, keeps clicks off, goes once), and the new
  `test_reveal_solver_hold` on the real main screen (fast list).
- **The keyboard** (Quill's review): Enter on a town button that still had focus could open the
  case board behind the reveal. The reveal now takes the focus (Next, then Close), brings it back after each key
  press if Tab walks it out, and swallows keys aimed outside it. `_open_case_view` also refuses while
  votes are compared.
