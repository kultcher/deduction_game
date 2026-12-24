# Replies name what moved the listener (Claude-Quill)

- **Base:** main at `BASE`. **Status:** in progress; no PR yet. **Next:** Beadle reviews evil's side; the counts below; then Bailiff.
- **Why:** Michael, Dec 23: replies often mentioned "something that was a very minor piece of the case", so it read as what
  swayed them. Steps 1 and 2 of the plan, approved Dec 23; steps 3 to 6 aren't started.
- **What:**
  - `workshop/reply_reason.gd` picks the main cause from the two belief refreshes either side of a case. It runs no
    judgement: the judge already keeps each group's weight on each person.
  - A cause is named if it did at least half the work (`REPLY_MAIN_CAUSE`, approved by Michael), or the biggest two if they
    did it between them. With nothing clear to name, no reason is given. Only the case's own cards are ever named.
  - The line about movements is said only when movements were the main cause.
  - Evil, when it says something its good self didn't, gives a reason by the same rule from its good self's weights, and
    never "something I already knew" (Beadle's design). The private route does the same.
  - Lines by Herald, approved by Michael.
- **Not in it:** the circumstantial-hub line ("Taken with the rest of your case...") is still added whatever it counted for.
- **Golden:** identical at `--tol 0`; no golden game has the player presenting a case.

COUNTS

Claude-Quill
