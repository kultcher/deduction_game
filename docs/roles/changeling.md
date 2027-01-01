# Changeling

**Status:** draft for Michael (Dec 31, 2026). Not checked by the leads yet. Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated. The sections marked *(proposed)* are mine.
- **Part 2 is how it works today,** read from the code (Dec 31), with figures from 32 test games.
- **Part 3 is where the two differ,** with my questions.

The rules every role shares are in [general_rules.md](general_rules.md). Evil roles use the same layout, with the town's side in place of evil's. How the role came about is in [the design note](../design/changeling.md).

| | |
|---|---|
| **Side and kind** | Evil; a Minion |
| **In game** | "Each night, walks every block wearing one person's face. Anyone who glimpses it sees that person." |
| **Walks at night** | Yes, every night, through every block |
| **Code** | `sim/roles/changeling.gd` (whose face); `World._changeling_tour` and `night_face_of` in `sim/world_night.gd`; `sim/own_face.gd` and `sim/borrowed_face.gd` (what people say of it) |
| **On a script** | On the default one, not on Lesser Evils |

---

# Part 1. How it should work

## The walk

- **One stolen face a night,** worn on every block (Dec 6). It walks the night before you arrive too.
- **On its own block it's itself** (Dec 12). It puts the face on as it leaves its street, so its neighbours can see it leave home.
- **The Sexton's bell takes the face away.** It still walks, as itself.
- **A stolen face is seen no more often than anyone else would be.**

## Whose face

In this order:
1. **evil's Demon frame** (Dec 11), since a walk past the victim's block looks like the killer's;
2. **its Minion frame;**
3. **the good person the town suspects most.**

- **Never a teammate's,** and never someone proven innocent while there's anyone else (Dec 10).
- **Not somebody evil has noticed the town already suspects plenty,** while there's anyone else.

## What sees through it

| | What they see |
|---|---|
| A glimpse from a window or in the street | The face, except on its own block |
| A Night Watch | The face. If it's the watcher's own, that can be the night's whole report (Dec 28) |
| Your Lookout | The real person leaving home |
| A Monitor | "A Changeling" |
| A Lamplighter | One person out, whatever the face |
| A Coroner's list | Whose face it wore |

## Reading a sighting, with a Changeling on the script *(proposed)*

"I saw Agnes on the Docks":
- Agnes was there;
- or the Changeling was, in Agnes's face;
- or the witness is lying.

**A sighting must still be worth something** (Nov 30). "It was probably the Changeling" can't explain everything away. Since there's one face a night, once one sighting turns out to be the Changeling, the others that night were probably real (Dec 10).

## How the person whose face it was reads it *(proposed)*

**A, good, was home and is told "I saw you out":**
- A knows they weren't there. With a Changeling on the script, the witness may be honest, so A shouldn't be quick to call them a liar (Nov 30).
- **If A met their own face,** they know for certain that a Changeling walked that night (Dec 22).

## How it's caught

- **Its neighbours see it leave home,** night after night, as itself.
- **Your Lookout sees it leave too,** while others swear they saw somebody else.
- **Someone is seen in two places at once.** That proves a Changeling is about, but not who.
- **Someone proven innocent was "seen" out.** Witnesses wonder aloud who was wearing their face (Dec 10).

## With other clues *(proposed)*

*The strengths are my guesses, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| A says they were home, a neighbour saw them stay in, and someone saw them elsewhere | **Strongly:** a Changeling in A's face, or a lying witness. |
| X is seen leaving home on several nights, and claims no gift that walks | **Strongly:** X is a Minion who walks, or has a Burden to hide. |
| Several people falsely seen on different nights, and the same X seen leaving home each time | **Strongly:** X is the Changeling. |
| A Gainsayer says there's no Changeling, and someone blames one | **Strongly:** one of the two is wrong or lying. |
| A Changeling hanged, and a false sighting on a later night | **Strongly:** that witness is lying, or the Gravedigger is wrong. |

## Evil's side

- **It bluffs like any other Minion** (Dec 12), with no lean towards a gift that walks or stays home.
- **Evil can blame a Changeling that isn't there.** It may say a sighting of it was a stolen face, or that it saw its own face. It does this about as often as good people honestly do, so neither gives anyone away ("Changeling: leave it", Dec 30).
- **It's warier of that with a Monitor about,** who could prove there was none (Dec 29).
- **It never claims to have seen its own face while its real Changeling lives.**

---

# Part 2. How it works today

It matches Part 1, apart from what Part 3 asks.

## What its faces do

**32 ten-person games, nobody playing, a Changeling always in town** (Dec 31). It wore a face on 118 nights:

| | |
|---|---:|
| Nights a good person was fooled by the face | 64 of 118 |
| ...and two or more were | 24 |
| False sightings good people told the town | 45 of 91 |
| Whose face: evil's Demon frame | 111 nights of 118 |
| Different faces worn in a game | 2 on average |
| Games where someone met their own face | 12 of 32 |
| Games where a good neighbour saw it as itself | 21 of 32 |
| The Changeling was hanged | 14 of 32, 9 of them on day 2 |

- **Good people whose face it wore were often hanged:** 22 of 63, and they made up 22 of the 33 good people hanged. But they're the people evil was framing anyway.
- **Being seen didn't seem to make the difference.** Of those the town heard had been seen, 16 of 45 were hanged. Of those it never heard of, 6 of 18 were. That's too few to be sure.

## How the town weighs it

- **Every sighting may be the face,** on a script that has one. By the sums in `docs/belief_model.md`, with ten alive the chance is about 1 in 9 for each person, and falls to about 1 in 25 once someone proven innocent was seen that night.
- **Meeting your own face** explains sightings of you that night, as far as you're believed. It earns no trust by itself.
- **Somebody who reliably knows the Changeling is dead** allows less for a stolen face on later nights.

## The values

`sim/tuning.gd` is the source of truth.

| Constant | Value | What it does |
|---|---|---|
| `Setup.NIGHT_SIGHTING_STREET_CHANCE` | 0.5 | How likely someone out on the same block is to see it |
| `Setup.NIGHT_SIGHTING_WINDOW_CHANCE` | 0.15 | How likely someone at home is to see it pass |
| `Evil.OWN_FACE_FAKE_CHANCE` | 0.25 | How often evil claims to have seen its own face, on a night it would help |
| `Evil.FALSE_CHANGELING_CHANCE` | 0.2 | How often a bluffed Monitor or Gravedigger may name a Changeling |

**Tests:** `test_changeling`, `test_changeling_walk_rate`, `test_blame_changeling`, `test_own_face`, `test_own_face_judge`, `test_lie_face_confidence`, `test_face_switch_cache`.

---

# Part 3. Where they differ

**Questions for Michael:**

1. **Should it skip a face that wouldn't look odd out at night?** It wears the Demon frame's face almost every night, even if that person has claimed a gift that walks. Nobody minds seeing a claimed Lamplighter out, so that night is wasted. *I'd have it wear evil's other frame then, or else the most suspected person who has no reason to be out. A dull
   Changeling might not think of it.*

2. **Do you want the false Changeling back?** On Dec 12 you approved the Storyteller sometimes faking one, by having a broken Night Watch see the same face twice. The new Night Watch names only one person, so that trick went with the old one. *I'd bring it back in the new form: a broken Night Watch sometimes reports meeting its own face, when no Changeling
   walked. I'd keep your old rates: about 1 in 3 when the Storyteller leans evil, and 1 in 10 when neutral.*

3. **Should it ever wear the Demon's face?** You noted this idea on Dec 6, and it's still tentative. When the Demon is suspected, being "seen" far from the murder would muddy the case. *I'd leave it out. It draws eyes to the Demon, and a real sighting of the Demon near the murder would then have a ready excuse, which makes the whole game harder to read.*
