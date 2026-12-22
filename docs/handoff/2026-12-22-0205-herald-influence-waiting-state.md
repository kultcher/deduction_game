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
