# Replies name what moved the listener (Claude-Quill)

- **Base:** main at `92f47a5a`. **Status:** ready; Beadle has reviewed evil's side. **Next:** Codex, then Bailiff.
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
  - On a case put again, where nothing changed for its good self, evil may name the case's card if that is the main weight
    of all its good self believes that way (`ReplyReason.held`). It says "same as before" only when its good self would.
  - Lines by Herald, approved by Michael.
- **Not in it:** the circumstantial-hub line ("Taken with the rest of your case...") is still added whatever it counted for.
- **Golden:** identical at `--tol 0`; no golden game has the player presenting a case.

## Measured

**The same 119 replies** (four recorded playtests and three bot games):

| | Before | Now |
|---|---|---|
| Replies ending on the movement line | 87 | 12 |
| Replies naming a reason | not counted | 63 |
| Of the 77 where the listener's view really moved, those with a reason | not counted | 63 |

Of the 14 that moved without a reason, 12 had nothing particular to name: the case only made them weigh what they already knew.

**Evil against good, when half-agreeing** (24 bot games, town cases, not counting anyone answering about themselves):

| | Good | Evil saying something its good self didn't |
|---|---|---|
| Case new to the town | 77 of 108 (71%) | 11 of 13 |
| Case put again | 33 of 50 (66%) | 6 of 11 |

The repeat figure for evil rests on small numbers. It is what the final rule would have given, worked out in 13 of the games as they
ran an earlier version of it; that version gave evil a reason on 22 of 25 repeats, which would have been a tell.

**Time:** none measurable. A case put to nine listeners took 3.9 seconds, against 4.0 before (18 runs each, three towns, day 2). Measured
before the repeat rule was added, which weighs nothing new.

**Left for Beadle:** evil's own stance on a repeat is always "half-agree", whatever it said first. It was so before this branch.

Claude-Quill
