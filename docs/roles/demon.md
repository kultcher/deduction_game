# Demon

**Status:** draft for Michael (Jan 1, 2027). Not checked by the leads yet. Written by Claude-Vicar.

This is the ordinary Demon. The others (Vindictus, Breathstealer and Hexer) follow it wherever their own rules don't say otherwise: "the general demon priority should be roughly the same for all demons, unless their specific mechanics demand otherwise" (Michael, Dec 23).

- **Part 1 is how it should work:** Michael's rulings, dated. The sections marked *(proposed)* are mine.
- **Part 2 is how it works today,** read from the code (Jan 1), with figures from 32 test games.
- **Part 3 is where the two differ,** with my question.

The rules every role shares are in [general_rules.md](general_rules.md). How it works with the Poisoner is in [poisoner.md](poisoner.md).

| | |
|---|---|
| **Side and kind** | Evil; the Demon. Good wins by hanging it, unless a [Scion](scion.md) takes over |
| **In game** | "Each night (not Night 0), chooses a person and walks to their block. That person dies." |
| **Walks at night** | Yes, to its victim's block |
| **Code** | `Evil.choose_kill_target`, `kill_parts` and `fake_quiet_target` in `sim/evil.gd`; `World.resolve_night` in `sim/world_night.gd` |
| **On a script** | The default one, and Lesser Evils |

---

# Part 1. How it should work

## The kill

- **One person a night,** from the night after you arrive.
- **It walks there and back,** so it can be seen on its own street, on the way and at the victim's block.
- **It leaves a trace** at the scene.
- **Your ward, a Warden's guard or a Veteran's first attack stops it.** It knows that the kill failed, and not why.
- **It never kills its own side.** The town treats a murder as strong proof that the victim was good, though not certain.
- **Readings come before the kill,** so a victim's last reading only reaches the town through a Medium.

## Whom it wants dead

**Most of all, someone with a gift that keeps telling the town things:**

| What they claim | How much it wants them |
|---|---|
| Seer, Augur, Dowser, Confessor, Night Watch | Most: these can point at it |
| Another information gift, or the Warden | A lot |
| Lamplighter, Psychologist, Monitor, Magistrate, or a Sexton who hasn't rung | Somewhat less (Nov 20; Dec 26) |
| A first-night gift already told | No more than anyone else |
| A gift that's used up | Less than anyone else (Dec 22) |

- **An Augur it can work out comes before everyone** (Dec 23).
- **What it hears in private counts as much as what's said in public** (Dec 23). Where the two differ, it goes by the private one (Dec 24).
- **Someone who speaks against evil** draws it a little. So does someone who lives alone.
- **Someone seen out at night who hasn't claimed** may have a walking gift (Dec 20).
- **A Clerk's pair is a lead** (Dec 26).
- **Having shared a reading that points at evil doesn't count** (Dec 22): a murder would make the town believe it more.

## Whom it spares

- **The person it's framing as the Demon,** and, half as much, the one it's framing as a Minion (Dec 12).
- **Whoever was just poisoned,** and anyone the Poisoner is keeping misled (Dec 22 and 24).
- **Someone it takes for Delusional** (Dec 20).
- **A known Ill-Omened,** and anyone with a Burden the town already suspects: they're better hanged (Nov 22; Dec 6).
- **A Veteran who hasn't been attacked,** unless the Poisoner breaks the gift first.
- **Someone you've promised to ward,** or a door where it failed before, while something could still be protecting it.

## What makes it less predictable

- **A temper for each case:** *vengeful* wants people it distrusts, *cunning* wants people on its frame's block, and *hungry* is partly random.
- **About 3 nights in 100 it passes over its first three choices.**
- **It weighs what a death would prove** (Dec 10). Of its likeliest victims, it avoids one whose murder would make the town surer of it.

## Faking a quiet night

**Once a game at most,** it may walk to a dead person's home and kill nobody (Dec 20 and 22), so that an evil Warden can claim a save, or an evil Veteran an attack. It doesn't when evil wouldn't claim the save (Dec 31).

## By day

- **It's the most careful of evil's side.** It keeps to one story, blends in, and never claims a gift that someone else holds on purpose.
- **Without a Scion, nobody on its side votes to hang it.**

## How the town reads a murder *(proposed)*

"Lian was killed in the night":
- **Lian was good,** almost for certain, so what they said was honest. It could still be wrong, if they were poisoned or Delusional.
- **The Demon walked to Lian's block,** so it matters who was seen there.
- **The victim may say why:** the Demon goes for the gifts it fears. But it may also have wanted somebody quiet.

## With other clues *(proposed)*

*The strengths are my guesses, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| X was seen on the victim's block that night, and claims no gift that walks | **Strongly:** X is the Demon, or a Minion who walks. |
| X was watched all night and stayed in, and someone was killed | **Strongly:** X isn't the Demon. |
| X is out on several nights, on different victims' blocks | **Strongly:** X is the Demon. |
| A claimed Seer is still alive after three nights | **Weakly:** they're evil, or poisoned, or being framed. |
| Nobody died | **Moderately:** a ward, a Warden or a Veteran stopped it. It might have been faked. |

---

# Part 2. How it works today

It matches Part 1, apart from what Part 3 asks.

## Whom it killed

**32 ten-person games, nobody playing** (Jan 1, with the new reveal timing in). It killed 130 people, about 4 a game. That includes kills by a Scion who took over.

| Night | Kills | The victim had claimed before the town |
|---|---:|---:|
| First | 28 | 7 |
| Second | 28 | 13 |
| Third | 27 | 21 |
| Fourth | 22 | 19 |
| Fifth and later | 25 | 25 |

- **The Seer dies most,** 16 times, and 10 of those on the third night. The new timing has most Seers come out on day 3.
- **Then the Lamplighter** (14), Rumormonger and Medium (12 each), and Psychologist (11).
- **Eight attacks failed:** five on a Veteran, and three at a Warden's door.
- **It never faked a quiet night.** See Part 3.

## Being seen

- **A good person saw it on 33 of its 110 nights,** in 22 of 32 games.
- **The town heard of it on 22 of those.**
- **That alone didn't hang it.** It hanged in 8 of the 18 games where the town had heard, and in 8 of the 14 where it hadn't. It usually has a story: in 18 of the 32 games it bluffed a gift that walks.
- **It was hanged in 16 games,** and a Scion took over in 9 of those.
- **Good won 11 of 32.**

## The values

`sim/tuning.gd` is the source of truth.

| Constant | Value | What it does |
|---|---|---|
| `Evil.KILL_INFO_CLAIM` | 3.0 | What a claimed information gift is worth |
| `Evil.KILL_IDENTIFIER_BONUS` | 1.0 | More for one that can point at evil |
| `Evil.KILL_CLAIM_BY_ROLE` | 2.0 to 3.0 | Gifts worth something else |
| `Evil.KILL_GIFT_SPENT` | -2.0 | A gift that's used up |
| `Evil.KILL_KEEP_SCAPEGOAT` | -4.0 | The person it's framing as the Demon. Half for its Minion frame |
| `Evil.KILL_KEEP_POISONED` | -8.0 | Someone kept poisoned |
| `Evil.KILL_BETTER_HANGED` | -3.0 | Someone with a Burden, times how much the town suspects them. Michael finds it a bit strong (Dec 7) |
| `Evil.KILL_FAILED_PENALTY` | -10.0 | A door where it failed |
| `Evil.KILL_PROOF_MAX` | 3.0 | The most that "what it would prove" can take off |
| `Evil.KILL_UNPREDICTABLE_CHANCE` | 0.03 | Passing over its first three choices |
| `Evil.FAKE_QUIET_CHANCE` | 0.4 | Faking a quiet night, on each night it could |

---

# Part 3. Where they differ

**Nothing in Part 1 is unbuilt.** The Changeling wearing the Demon's face is in [changeling.md](changeling.md), and how it judges a good person's false claim is in [good_lies.md](../design/good_lies.md).

**Question for Michael:**

1. **Is it all right that a faked quiet night almost never happens?** There were none in these 32 games. It needs an evil Warden or Veteran bluffer, nobody good claiming that gift, somebody already dead, five or more alive, nobody evil badly needs dead, and, since Dec 31, a save that evil would claim. *I'd leave it. A quiet night is a strong clue for you, and if this were common, you
   couldn't trust one. I haven't measured how many of the 32 games gave it a chance.*
