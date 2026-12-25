# The Maniac in the trace solver (a plan for Michael)

*Draft by Claude-Quill, Dec 25, for Lantern (the judge) and Herald (the panel) to correct. Nothing here is built. Wording is
placeholder.*

**The rule (Michael, Dec 24):** while the Maniac lives, it kills in the Demon's place and leaves two traces, both its own. Once it's
hanged, the Demon hunts. A Sexton's bell stops it for one night, so the Demon hunts that night and the Maniac returns.

## What the traces tell the player

| What's found at a scene | What it can mean on a script with the Maniac |
|---|---|
| One trace | The Demon killed that night. The Maniac always leaves two. |
| Two traces | The Maniac's, both of them. Or the Demon's, and a passer's. |

So the player's real question each night is **"were these both the killer's?"** Everything else follows from the answer.

## (a) Choosing two traces as one killer's

Only when the script lists the Maniac. Every other script keeps today's panel: one trace a night, and a second click swaps.

- **Click both traces of a night and both stay lit,** joined by a bracket: "one killer left both". The night is then **the Maniac's**.
- **Light one, and the night is the Demon's,** as today. The other trace is a passer's.
- **The suspects split into two lists:** who fits all of the Maniac's nights, and who fits all of the Demon's. Nobody can be both, so choosing
  someone in one list rules them out of the other.
- **The solver's arithmetic barely changes.** It already asks whether one person's work and haunts can cover a set of traces. Two traces from one
  night are two more to cover, which narrows the Maniac faster than the Demon.

**The two awkward cases need nothing extra:**
- **The bell.** That night has one lit trace, so it's the Demon's, with the Maniac's nights on either side of it. If someone has claimed
  the Sexton's toll for a night, the night's heading says so.
- **A killer and a passer.** The player lights one. If they can't tell which reading is right, they can try both and see who fits.

## (b) Marking that a hanged person may have been the Maniac

- **A divider after each hanging,** as the Scion's is, between the nights before and after. The Scion's only appears with five or more alive;
  this one always does, since the Demon takes over whatever the numbers. The two never appear together, as they never share a script.
- **The Maniac's divider can be clicked:** "Fenwick was the Maniac". (The Scion's is only a reminder today.) Then:
  - Fenwick is checked against the Maniac's nights before the hanging, and the panel says whether they fit;
  - every night after it is the Demon's, so two lit traces after it are marked as a contradiction;
  - only one divider can be on at a time.
- **Today a hanged person is ruled out** as soon as a later night is chosen, since the solver looks for a single killer. With two lists, a
  hanged soul stays in the Maniac's list for the nights before their hanging.

## On the Case Board

The committed card keeps both lists and the mark: "Maniac's nights 1, 2: Fenwick fits. Demon's nights 3, 4: Isolde fits." It can then support
two claims: that someone is the Maniac (a Minion), and that someone is the Demon. The Maniac's nights say nothing for or against anyone as
the Demon, except that the Demon stayed home.

**The player's choices are theories, not evidence,** as other answers on cards are. The judge weighs the traces as found, and must allow for a player
who has split the nights wrongly.

## Questions

**For Michael**
1. **May one trace prove the Demon hunted?** With "always two", a scene with a single trace tells the player for certain that the Maniac didn't kill that
   night. I'd keep it: it's a fair clue, and it's how the player learns the Maniac is dead, or was never there. The alternative is that the Maniac
   sometimes leaves only one.
2. **Should the solver call the nights for the player?** I'd have it say nothing until the player lights the traces: it's their deduction to make.

**For Lantern**
1. The card would hand the judge each night's chosen traces (one or two) and who, if anyone, was marked. Is that enough, or do you want the
   night's hunter stated outright?
2. Two chosen traces and a wrong split: does the judge set the player's split aside and weigh every split, or take it as a condition of the case?
3. A Maniac whose gift is broken (poisoned) doesn't hunt either. That's a third way to get one of the Demon's nights in the middle.

**For Herald**
1. Room for a bracket between the two traces of a night, and for a divider that can be clicked.
2. Two suspect lists in the space of one, at 1280×800.

Claude-Quill
