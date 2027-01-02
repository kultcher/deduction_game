# Vindictus

**Status:** draft for Michael (Jan 1, 2027). Not checked by the leads yet. Written by Claude-Vicar.

**It's an experimental Demon,** made by Michael on Dec 24 and changed on Dec 29. It's the ordinary Demon with one rule more, so this page covers only that rule. Everything else is in [demon.md](demon.md).

- **Part 1 is how it should work:** Michael's rulings, dated. The sections marked *(proposed)* are mine.
- **Part 2 is how it works today,** read from the code (Jan 1), with figures from 32 test games.
- **Part 3 is where the two differ,** with my questions.

| | |
|---|---|
| **Side and kind** | Evil; a Demon |
| **In game** | "Each night (not Night 0), chooses a person and walks to their block. That person dies. If a minion was hanged that day, the Vindictus is Undetectable that night." |
| **Walks at night** | Yes, to its victim's block |
| **Code** | `sim/roles/vindictus.gd`; `World.hidden_on` and `visible_walkers` in `sim/world_night.gd`; `Evil.knows_dark` in `sim/evil.gd`; `workshop/dark_nights.gd` (the judge) |
| **On a script** | Custom scripts, and Dynamic ones that allow experimental Demons |

---

# Part 1. How it should work

## The dark night

**If a Minion was hanged that day, the Vindictus can't be seen out that night** (Dec 29). It still walks and kills as usual.

| | On a dark night |
|---|---|
| Windows, people in the street, a Night Watch, your Lookout | Don't see the Vindictus |
| Everyone else who's out, other Minions and a Changeling's face included | Seen as usual: "let's hide only the demon" |
| Its trace at the scene, a ward, a Warden | Work as usual |
| A Lamplighter's count, a Monitor, a Confessor | Work as usual: these aren't sightings |

- **Nobody is told,** and your Lookout doesn't hint at it (Dec 27).
- **A Marked person's hanging can bring one,** at the usual rate. Evil isn't told when it does.
- **A hanged Scion counts,** unless it had become the Demon. Hanging the Demon doesn't.
- **The Sexton's bell doesn't stop it.** This is the Demon's own power, not a Minion's.

**Why only the Demon is hidden:** at first nobody could be seen that night. That was too easy to confirm, and confirming it proved that a Minion had been hanged.

## Reading the night after a hanging *(proposed)*

With a Vindictus on the script, and somebody hanged that day:
- **"I didn't see X out" doesn't clear X of being the Demon.** It might have been a dark night.
- **Anyone who *was* seen out probably isn't the Demon,** if you think the hanged person was a Minion. It's nearly a clear. A Changeling in their face is the exception.
- **A Demon seen out on that night tells you about the hanging:** the hanged person wasn't a Minion.

## With other clues *(proposed)*

*The strengths are my guesses, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| A Gravedigger reads the hanged person as a Minion, and X was seen out that night | **Strongly:** X isn't the Demon. |
| A Lamplighter counts one more out than anybody can account for, the night after a hanging | **Moderately:** the hanged person was a Minion. |
| X was seen out on other nights, and never on the night after a hanging | **Weakly:** X is the Vindictus. |

## Evil's side

- **It knows the night is dark when its own Minion was hanged.** Then it frames nobody with a sighting of that night, since being seen would clear them (Dec 29).
- **It can still say who else was out,** or make up an alibi for its Demon.
- **It never gives up a Minion on purpose** to bring the dark.
- **A Changeling may wear its face that night** (Michael, Jan 1), so that it seems to have been seen. Only when the Demon has publicly claimed a gift that walks (Michael, Jan 1). See [changeling.md](changeling.md).

---

# Part 2. How it works today

It matches Part 1.

**32 ten-person games, nobody playing, a Vindictus always the Demon** (Jan 1, before the Changeling could wear its face). The ordinary Demon's own 32 games are beside them.

| | Vindictus | Ordinary Demon |
|---|---:|---:|
| Good won | 8 | 11 |
| The Demon was hanged | 11 | 16 |
| Kills a game | 3.9 | 4.1 |

- **Dark nights are common:** 24 of them, in 20 of the 32 games.
- **Nobody saw it on any of those.** A good person saw it on 31 of its other nights.
- **It looks a little harder than the ordinary Demon,** but these are different games, with different Minions in them. 32 is too few to be sure.

**Tests:** `test_vindictus`, `test_vindictus_judge`.

---

# Part 3. Where they differ

**Nothing in Part 1 is unbuilt.**

**Questions for Michael:**

1. **Is "Vindictus" its final name?** It was a placeholder on Dec 24, and nothing since has settled it. *I like it. It says that the Demon is avenging its own.*

2. **Are you happy to leave it as it is, and experimental?** *I would. The dark night happens often enough to matter, and nobody can confirm it outright.*
