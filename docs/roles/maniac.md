# Maniac

**Status:** draft for Michael (Jan 1, 2027). Not checked by the leads yet. Written by Claude-Vicar.

**It's experimental.** It was the Brute until Dec 24. Michael: "Scion covers for a Demon who gets caught early, Maniac covers the Demon early by looking like the Demon."

- **Part 1 is how it should work:** Michael's rulings, dated. The sections marked *(proposed)* are mine.
- **Part 2 is how it works today,** read from the code (Jan 1), with figures from 32 test games.
- **Part 3 is where the two differ,** with my question.

The rules every role shares are in [general_rules.md](general_rules.md). How people reason about it is in [maniac_judge.md](../design/maniac_judge.md), and its traces are in [maniac_traces.md](../design/maniac_traces.md).

| | |
|---|---|
| **Side and kind** | Evil; a Minion |
| **In game** | "While the Maniac is alive, the Demon does not kill. Instead, each night (not Night 0), the Maniac chooses a person and walks to their block. That person dies. The Maniac always drops two traces at the victim's home." |
| **Walks at night** | Yes, to its victim's block |
| **Code** | `sim/roles/maniac.gd`; `World.night_killer` in `sim/world_night.gd`; `workshop/maniac.gd` (the judge) |
| **On a script** | Custom scripts, and Dynamic ones that allow experimental Minions. With any Demon, and never with the Scion |

---

# Part 1. How it should work

## The kill

- **While it lives, it kills in the Demon's place,** walking there as the ordinary Demon would. The Demon stays home (Dec 24).
- **It always leaves two traces.** Someone passing by may leave a third.
- **From the night it's hanged, the Demon hunts** by its own rules.
- **On a night the Sexton's bell holds, or when the Maniac is poisoned, the Demon hunts instead.** Then it's the Maniac again.
- **It never kills its own side.**
- **Everything that stops the Demon stops it:** your ward, a Warden, and a Veteran's first attack.

## Whom it kills

- **It goes by the Demon's list,** but much more at random (Dec 25). About half the time it kills someone other than the Demon's first choice.
- **It doesn't care about the Poisoner's plans,** and may kill someone just poisoned (Dec 24).

## What sees it

| | What they see |
|---|---|
| A glimpse from a window or in the street, a Night Watch or your Lookout | The Maniac, out |
| A Seer | Not the Demon |
| A Dowser | A Minion (once the Diviner takes that name) |
| A Coroner's list | "The Maniac", if it killed the person the Coroner chose |
| A Veteran it attacked | The block the Maniac lives on, not the Demon's |
| A Monitor or a Gravedigger | "The Maniac" |

## Reading a murder, with a Maniac on the script *(proposed)*

- **Somebody walked there and killed them,** but it may have been a Minion.
- **Being home that night clears someone of the killing,** and not of being the Demon.
- **One trace** was the Demon's. **Three** mean a Maniac. **Two** could be the Maniac's, or the Demon's and a passer's.

## With other clues *(proposed)*

*The strengths are my guesses, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| Two or three traces at each scene, then one after a hanging | **Strongly:** the hanged person was the Maniac, and the Demon hunts now. |
| The same traces before a hanging and after it | **Strongly:** the hanged person wasn't the Maniac. |
| X is seen near several murders, and a Seer says X isn't the Demon | **Moderately:** X is the Maniac. |
| A Sexton's bell, and a killing that night | **Strongly:** that one was the Demon's. Who was out that night matters most of all. |
| X stayed in on every murder night, and has nothing else against them | **Weakly:** X is good. The Demon stays in too. |

## Evil's side

- **The Demon keeps a bluff that walks** if it's a Demon that walks (Dec 24), so that it has an excuse later. Until then it's home, and a neighbour may notice.
- **Evil covers only for the true Demon** (Dec 24). Nobody makes up cover for the Maniac, or for the Demon on a night the Maniac hunted.
- **No faked quiet nights** while it hunts.

---

# Part 2. How it works today

It matches Part 1, apart from what Part 3 asks.

## Does it cover for the Demon?

**32 ten-person games, nobody playing, a Maniac always in town beside the ordinary Demon** (Jan 1). For comparison, 14 games with the ordinary Demon and no Scion, from the Demon's own test:

| | With a Maniac | Without |
|---|---:|---:|
| Games | 32 | 14 |
| The Demon was hanged | 17 | 5 |
| ...on which day, on average | 4.0 | 2.8 |
| Good won | 17 | 5 |

- **It does delay the Demon's hanging.** Only 2 of the 17 came before day 4.
- **It was hanged itself in 18 games,** usually on day 2 or 3.
- **Hanging it didn't win the game, but it helped.** Good went on to hang the Demon in 13 of those 18.
- **The Demon was hardly ever seen while the Maniac hunted:** on 1 night of 88. The Maniac was seen on 23.

*These aren't the same games played twice, and 14 is few, so I can't say whether the Maniac makes the game easier or harder.*

## The values

| Constant | Value | What it does |
|---|---|---|
| `Evil.KILL_NOISE_MANIAC` | 12.0 | How random its choice is. The Demon's is 0.8 |

**Tests:** `test_maniac_handover`, `test_maniac_judge`, `test_maniac_scenes`, `test_maniac_traces`, `test_maniac_trace_panel`.

---

# Part 3. Where they differ

**Nothing in Part 1 is unbuilt.**

**Question for Michael:**

1. **Are you happy to leave it as it is, and experimental?** It does the job you gave it: the town chases the Maniac first, and the Demon hangs about a day later. *I'd leave it. Whether it joins the default script is a question for after you've played with it more.*
