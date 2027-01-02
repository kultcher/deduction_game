# Changeling

**Status:** Michael's comments are in (Jan 1, 2027). Not checked by the leads yet. Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated. The sections marked *(proposed)* are mine.
- **Part 2 is how it works today,** read from the code (Dec 31), with figures from 32 test games.
- **Part 3 is where the two differ.**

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

- **It skips a face that wouldn't look odd out at night,** such as a claimed Lamplighter's (Michael, Jan 1). It wears evil's other frame then, or else the most suspected person with no reason to be out. A dull Changeling might not think of it.
- **Never a teammate's,** apart from the Demon's (below), and never someone proven innocent while there's anyone else (Dec 10).
- **Not somebody evil has noticed the town already suspects plenty,** while there's anyone else.

**The Demon's face, rarely** (Michael, Jan 1). It isn't "a hard no", but it happens only:
- **when the Demon claims a gift that walks at night,** so that being seen out has an excuse. About 1 game in 20;
- **on a Vindictus's dark night,** which is rare in itself. The Demon can't be seen that night, so anyone who was seen can't be the Demon. Wearing its face clears it. *(The reason is mine.)*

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

It matches Part 1, apart from what Part 3 still asks.

## Whose face (rows 1 to 3, built Jan 2, 2027)

- **A face that wouldn't look odd** is somebody it knows to have claimed a gift that walks, on a night that gift could be out, or an Unrequited love that still visits. It goes past them to evil's other frame, then to the most suspected person left. If nobody would
  look odd, it chooses as before.
- **Thinking of it goes by Insight.** At 0.6 or more it always does, and below that less often the duller it is. That's settled once for each person, so it doesn't change its mind from night to night.
- **The Demon's face** comes up once a game at most: on the first night after the Demon has claimed, before the town, a gift that walks. The chance is 1 in 20, for that one night.
- **On a Vindictus's dark night evil knows of,** it wears the Demon's face if the Demon is among the three people the town suspects most, and it thinks of it. **Only if the Demon has publicly claimed a gift that walks that night** (Beadle, Jan 2; **waiting for Michael,** who described the dark night without that limit). With no such claim the Demon says it was home, and a sighting of its face then makes it look a liar.
- **A Demon who meets itself says nothing of it.** Otherwise it would tell the town it had seen its own face, and give its own Changeling away.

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
| `Evil.DEMON_FACE_CHANCE` | 0.05 | How often it wears the Demon's face for a night, in a game where the Demon claims a gift that walks |
| `Evil.FALSE_CHANGELING_CHANCE` | 0.2 | How often a bluffed Monitor or Gravedigger may name a Changeling |

**Tests:** `test_changeling`, `test_changeling_face`, `test_changeling_walk_rate`, `test_blame_changeling`, `test_own_face`, `test_own_face_judge`, `test_lie_face_confidence`, `test_face_switch_cache`.

---

# Part 3. Where they differ

*Michael answered the draft's three questions on Jan 1.*

| | Should | Does today | Who |
|---|---|---|---|
| 1 | It skips a face that wouldn't look odd out at night, for evil's other frame, or else the most suspected person with no reason to be out. A dull one might not think of it. | **Built Jan 2.** | Verger, under Beadle |
| 2 | It wears the Demon's face in about 1 game in 20, and only when the Demon claims a gift that walks. | **Built Jan 2.** | Verger. Lantern: the judge needs no change (Jan 1) |
| 3 | It may wear the Demon's face on a Vindictus's dark night. | **Built Jan 2,** only when the Demon has claimed a gift that walks. That limit waits for Michael. | Verger, with Lantern as above |
| 4 | A broken Night Watch sometimes says it met its own face when no Changeling walked: about 1 in 3 when the Storyteller leans evil, and 1 in 10 when neutral. | Never. The false Changeling of Dec 12 went with the old Night Watch. | Quill |

**How I'd read the details** *(proposed, for whoever builds it)*:
- **Row 2's 1 in 20** is of the games where it could happen, a starting point for testing. It's for one night, not the whole game.
- **Row 3 only on a dark night evil knows about,** when its own Minion was hanged. Evil isn't told when a Marked person's hanging brings one. It's most worth doing when the town suspects the Demon.
- **Row 4 keeps the old limits:** only with a Changeling on the script and none alive, never when watching the murder block, and never when the Storyteller leans good. The rates are of a broken watch's nights that fit.
