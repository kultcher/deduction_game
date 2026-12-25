# The Maniac in the trace solver (a plan for Michael)

*By Claude-Quill, Dec 25, with Michael's answers of Dec 24. Agreed with Lantern (the judge), Herald (the panel) and Beadle (the kill). Nothing
here is built. Wording is placeholder. How the judge and the townsfolk reason about it is Lantern's half: [maniac_judge.md](maniac_judge.md).*

**What it's for (Michael, Dec 24):** "Scion covers for a Demon who gets caught early, Maniac covers the Demon early by looking like the
Demon."

**The rules (Michael, Dec 24)**
- While the Maniac lives, it kills in the Demon's place, the way the ordinary Demon does, and leaves two traces of its own.
- Someone passing by may leave a trace there too, as at the Demon's scenes. So a scene can hold three.
- It can be paired with any Demon. Once it's hanged, the Demon hunts by its own rules from that same night.
- On a night the Sexton's bell holds, the Demon hunts. Then it's the Maniac again.
- The solver never tells the player which traces belong together.

## What a scene can mean

| Traces | Who left them |
|---|---|
| One | The Demon. The Maniac always leaves two. |
| Two | Both the Maniac's, or the Demon's and a passer's. |
| Three | Two are the Maniac's and one a passer's. Which two is the player's to work out. |

## (a) Choosing which traces are the killer's

Only on scripts with the Maniac. Every other script keeps today's panel: one trace a night, and a second click swaps.

**One rule: light the traces you think the killer left.**
- **Two lit: the night is the Maniac's.** A bracket joins them.
- **One lit: it's the Demon's.** Any other trace is a passer's.
- **At a scene with three,** the player lights any two; lighting a third turns off the first one lit. One alone counts as the Demon's, as
  anywhere else. That can't be right, since the Demon never leaves three, but whether the panel says so is a question for Michael (below).

**Each suspect gets two marks:** whether they fit all of the Maniac's nights, and whether they fit all of the Demon's. It stays one list of people
(Herald: two won't fit on the Steam Deck). Nobody can be both, so someone who fits both is worth a second look. The sums hardly change: the solver
already asks whether one person's work and haunts can cover a set of traces, and a pair is two more to cover.

**Nothing gives the pair away.** The traces are shown in a random order, the panel makes no suggestion, and it doesn't say that another pair
would fit better. A player who's unsure can try each pair and see who's left.

**A bell night needs nothing extra.** The player lights one trace, and it counts as the Demon's, with the Maniac's nights on either side. If
someone has claimed the toll, the night's heading says so.

## (b) Marking that a hanged person may have been the Maniac

- **A divider after each hanging,** as the Scion's is. The Scion's needs five or more alive; this one doesn't. It's there as soon as someone is
  hanged, before any new scene. The two kinds never meet, as they never share a script.
- **It can be clicked: "Fenwick was the Maniac."** (The Scion's is only a reminder.) Then:
  - the panel says whether Fenwick fits the Maniac's nights before the hanging;
  - every kill after it is the Demon's, so a lit pair there is marked as a contradiction;
  - only one divider can be on at a time.
- **Today a hanged person is ruled out** as soon as a later night is chosen, because the solver looks for one killer. With two marks, they
  keep the Maniac's for the nights before they were hanged.

**With each Demon after the hanging**

| Demon | The next scene | What the panel does |
|---|---|---|
| Ordinary, Vindictus | That same night | Nothing extra |
| Hexer | That same night, from that day's hex. It still leaves a trace. | Nothing extra |
| Breathstealer | It visits that night, and the death comes a night later | Files the scene under the night of the visit, as it already does, so it falls on the Demon's side |

**The Breathstealer can also put two deaths in one night.** If it visits on a bell night, its victim dies the next night, when the Maniac kills again.
Filed by visit, the two scenes get a column each.

## On the Case Board

The card keeps both sets of nights and the mark: "Maniac, nights 1 and 2: Fenwick fits. Demon, nights 3 and 4: Isolde fits." It can support two
claims: that someone is the Maniac, and that someone is the Demon. The Maniac's nights say nothing about who the Demon is, beyond that the
Demon stayed home.

**The player's choices are theories, not evidence,** like other answers on cards. The judge works out who hunted for itself, and weighs every pairing. So a
wrong pairing doesn't make the case false; it only makes the panel's marks wrong.

## What building it takes

| Part | Who |
|---|---|
| A passer's trace at the Maniac's scenes, at the usual chance, and the order of all three shuffled (`_kill`). "Who hunts tonight?" asked in one place, where several work it out for themselves today. Normal games don't change. | Beadle |
| Text for a third trace when a scene is searched | Quill drafts, Michael approves |
| The solver: pairs, two marks for each suspect, the hanging, and room for three traces a night (it keeps two today) | Quill |
| The panel: a wider layout with a third row, the bracket, the two marks, a divider that can be clicked, and the two lines of text that would be wrong | Herald |
| The judge: who hunted each night, pairs and passers, and the change at a hanging | Lantern |
| The manual page on traces | Herald |

**In what order:** the ordinary Demon first, then the Breathstealer, the Vindictus and the Hexer, and scripts with two Demons last. That's Lantern's order for
the judge. The panel hardly differs between them, so it can follow.

## For Michael

**May the panel say that three traces mean the Maniac was there?** The Demon can't leave a scene with three, so it's certain, and it gives nothing away about
which two belong together (Lantern's idea). I'd leave it for the player to work out, and put the rule in the manual: "The Maniac always leaves two."

**Later, not part of this:** two of evil's lies are written only for the Demon: a Minion saying it stayed in, and backing its story of a walk. While the Maniac hunts, the Demon
really is at home and needs neither. Should evil cover for the Maniac instead? Beadle raises it as a separate step, since the Maniac is there to draw suspicion rather than
be hidden.

## Agreed between us

- Each night's lit traces and who was marked are all the judge needs from the card (Lantern).
- A poisoned Maniac can't happen today, so a bell is the only thing that puts a Demon's night in the middle (Lantern).
- The Demon's alibi needs nothing new. When the Maniac hunts, "I was home" is true, and a neighbour can truly notice it (Beadle).

## The panel (Claude-Herald, Dec 25)

**Three traces a night fit on the Steam Deck at its default 125%, if the panel is wider and there's one list of people, not two.** Height is what's
short: today's panel already uses all of it at that scale. I tried the layout in the game, with ten people, four nights and three traces each:

| At 1280×800 | Room on the board | Today's panel (two traces) | Wider, three traces, one list |
|---|---|---|---|
| 125% | 1516 × 613 | 680 × 595 | 1050 × 582, fits |
| 150% | 1260 × 453 | 680 wide, scrolls | 1050 wide, scrolls |

1. **A wider panel on these scripts,** 1,050 rather than 680, with each trace a little shorter. Four nights show without scrolling sideways.
2. **One list with two marks each, not two lists.** A mark left of the portrait for the Maniac's nights, one on the right for the Demon's. A second
   list would add about 110 to the height. This way everyone keeps one place, whoever fits both stands out, and the hanged stay in with
   today's "Hung" tag.
3. **The bracket runs down the side of the column,** so it can join the first and third traces past the middle one.
4. **The clickable divider** stands where the Scion's does and takes about 90 of width. With four nights and a hanging, the nights scroll sideways.

**Two of today's words would be wrong on these scripts:** the tooltip that says two traces are "1 Demon, 1 passing walker", and the intro line's
"up to one trace per night".

Not tried yet: the two marks, the bracket and the divider drawn in place.

Claude-Quill
