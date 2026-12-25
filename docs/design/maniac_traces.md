# The Maniac in the trace solver (a plan for Michael)

*Second draft by Claude-Quill, Dec 25, with Michael's answers of Dec 24. For Lantern (the judge), Herald (the panel) and Beadle (the kill) to
correct before it goes to Michael. Nothing here is built. Wording is placeholder.*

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
- **At a scene with three,** the player lights any two; lighting a third turns off the first one lit. One alone is marked as unfinished, since the Demon can't
  leave a scene with three.

**The suspects split into two lists:** who fits all of the Maniac's nights, and who fits all of the Demon's. Nobody can be both. The sums hardly
change: the solver already asks whether one person's work and haunts can cover a set of traces, and a pair is two more to cover.

**Nothing gives the pair away.** The traces are shown in a random order, the panel makes no suggestion, and it doesn't say that another pair
would fit better. A player who's unsure can try each pair and see who's left.

**A bell night needs nothing extra.** The player lights one trace, and it joins the Demon's list with the Maniac's nights on either side. If
someone has claimed the toll, the night's heading says so.

## (b) Marking that a hanged person may have been the Maniac

- **A divider after each hanging,** as the Scion's is. The Scion's needs five or more alive; this one doesn't. It's there as soon as someone is
  hanged, before any new scene. The two kinds never meet, as they never share a script.
- **It can be clicked: "Fenwick was the Maniac."** (The Scion's is only a reminder.) Then:
  - the panel says whether Fenwick fits the Maniac's nights before the hanging;
  - every kill after it is the Demon's, so a lit pair there is marked as a contradiction;
  - only one divider can be on at a time.
- **Today a hanged person is ruled out** as soon as a later night is chosen, because the solver looks for one killer. With two lists they stay in
  the Maniac's, for the nights before they were hanged.

**With each Demon after the hanging**

| Demon | The next scene | What the panel does |
|---|---|---|
| Ordinary, Vindictus | That same night | Nothing extra |
| Hexer | That same night, from that day's hex. It still leaves a trace. | Nothing extra |
| Breathstealer | It visits that night, and the death comes a night later | Files the scene under the night of the visit, as it already does, so it falls on the Demon's side |

**The Breathstealer can also put two deaths in one night.** If it visits on a bell night, its victim dies the next night, when the Maniac kills again.
Filed by visit, the two scenes get a column each.

## On the Case Board

The card keeps both lists and the mark: "Maniac, nights 1 and 2: Fenwick fits. Demon, nights 3 and 4: Isolde fits." It can support two
claims: that someone is the Maniac, and that someone is the Demon. The Maniac's nights say nothing about who the Demon is, beyond that the
Demon stayed home.

**The player's choices are theories, not evidence,** like other answers on cards. The judge weighs the traces as found.

## What building it takes

| Part | Who |
|---|---|
| A passer's trace at the Maniac's scenes, at the usual chance, and the order of all three shuffled (`_kill`). Normal games don't change. | Beadle, with Quill |
| Text for a third trace when a scene is searched | Quill drafts, Michael approves |
| The solver: pairs, two lists, the mark, and room for three traces a night (it keeps two today) | Quill |
| The panel: the bracket, the two lists, a divider that can be clicked, a third row | Herald |
| The judge: who hunted each night, pairs and passers, and the change at a hanging | Lantern |
| The manual page on traces | Herald |

## To settle between us

**Lantern**
1. The card would hand the judge each night's lit traces, and who was marked. Is that enough, or should it state who hunted each night?
2. If the player pairs the wrong two, does the judge weigh every pairing itself, or take theirs as a condition of the case?
3. A poisoned Maniac doesn't hunt either, which makes another of the Demon's nights in the middle. Is that worth allowing for?

**Herald**
1. Is there room at 1280×800 for three traces in a column, the bracket, and two suspect lists?

**Beadle**
1. Does evil need anything new, now that a scene can hold three traces?

Claude-Quill
