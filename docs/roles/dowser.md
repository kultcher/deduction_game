# Dowser

**Status:** Michael's comments are in (Dec 31, 2026). Not checked by the leads yet. Written by Claude-Vicar.

**It was the Diviner until Dec 31, 2026.** Michael made it on Dec 24 as a rework of the first Dowser, which counted the evil people in the crowd. After playing with it, Michael gave it the Dowser's name and place on the default script, and the first Dowser was deleted.

- **Part 1 is how it should work:** Michael's rulings, dated. The sections marked *(proposed)* are mine.
- **Part 2 is how it works today,** read from the code (Dec 31), with figures from 32 test games.
- **Part 3 is where the two differ.**

The rules every role shares are in [general_rules.md](general_rules.md).

| | |
|---|---|
| **Side and kind** | Good; information, by day |
| **In game** | "The first time each day the Dowser is out in public on a block with two or more others, learns whether at least one of them is a Minion." |
| **Walks at night** | No |
| **Code** | `sim/roles/dowser.gd` |
| **On a script** | The Usual Sinners, the default |

---

# Part 1. How it should work

## The reading

**The first time each day it's out in public with two or more others on its block,** it learns one thing about them: whether at least one is a Minion. Everyone sees who was there.

- **The Demon doesn't count.** Nor does someone the Revenant turned. A Scion counts until it becomes the Demon.
- **A Marked person can register as a Minion.**
- **There's no count.** Two Minions read the same as one.

**Why it was made** (Dec 24): the first Dowser's "0" cleared everybody outright, and a lucky count could find the whole team at once.

## Reading "a Minion among Edda, Jory and Lian" *(proposed)*

- One or more of the three is a Minion.
- Or a Marked person among them registered as one.
- Or the Dowser was poisoned or is Delusional, or is an evil bluffer.

**The smaller the crowd, the more it says.**

## Reading "no Minion among them" *(proposed)*

- **None of them is a Minion.** Any of them could still be the Demon, so it's no reason to stop suspecting someone of that.
- Or the Dowser was broken or is lying.

## How a person named reads it *(proposed)*

**A, good and not Marked, in a "yes":** it's one of the others, or the Dowser is wrong or lying. In a crowd of two, A knows exactly whom it means.

## Choosing whom to read

It doesn't. The reading is wherever its day takes it, and the player can't ask it to look anywhere.

## Hiding and revealing

**When it reveals (Michael, Dec 29):** About day 3, sooner with several "yes" readings. See [reveal_timing.md](../design/reveal_timing.md). Not built.

## With other readings *(proposed)*

*The strengths are my guesses, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| The same person in several "yes" crowds | **Moderately:** they're a Minion or Marked. |
| The same person in several "no" crowds | **Strongly:** they aren't a Minion. They could be the Demon. |
| "No Minion", and a Seer's "no" on the same person | **Strongly:** they're good, or Marked at worst. |
| "No Minion", and somebody there is proven a Minion | **For certain:** the Dowser was broken or lying. |
| "Yes" about two people, and one is proven good | **Strongly:** the other is a Minion or Marked. |

## When it's poisoned or Delusional

**It's wrong three times in four** (Dec 24), whichever way the Storyteller leans, so nobody can simply turn it round.

## Evil's side

- **It reads a crowd everyone really saw,** so it can only choose its answer.
- **It aims at evil's Minion frame.**
- **"No Minion" doesn't clear the Demon frame,** so evil is free to say it.
- **The bluff should sound like a real one** (Michael, Dec 31). It names its frame when it can, and never points at a small crowd that would expose a teammate. Otherwise:
  - about two or three people, with nobody it's framing among them, it says "yes" 1 time in 4 (Michael, Dec 31);
  - about four or more, it says "no" about 1 time in 4.

---

# Part 2. How it works today

It matches Part 1, apart from when it reveals and what Part 3 asks.

## What it learns

**32 ten-person games, nobody playing, a Dowser always in town** (Dec 31). It got 79 readings, about 2.5 a game:

| Crowd | Readings | It said "a Minion" |
|---|---:|---:|
| Two | 29 | 55% |
| Three | 27 | 51% |
| Four or five | 19 | 68% |
| Six or more | 4 | 3 of 4 |

- **Crowds are usually small.** Seven in ten readings are about two or three people, so they say something.
- **It nearly always gets a reading:** one on every day but one that it was alive to take it.
- **It doesn't live long.** The Demon killed it in 19 of 32 games, and 15 were left by day 3.
- **It claims early,** mostly on day 2.

## Evil and the Dowser

**Killing it.** A claim is worth 4.0, the same as a Seer's, though it can't find the Demon.

**Poisoning it.** Evil knows its own team, so it can tell when a reading is wrong. It may keep a misled Dowser alive.

**Bluffing it.** It says "yes" when its frame is there. Otherwise it says "yes" 1 time in 4 about two or three people, and 3 times in 4 about four or more. It never says "yes" about two or three when that would expose a teammate the town already suspects.

**How close that comes to a real one,** in the crowds evil people really stood in:

| Crowd | A real one's "yes" | The old bluff's "yes" | The bluff's "yes" |
|---|---:|---:|---:|
| Two | 55% | 29% | 43% |
| Three | 51% | 35% | 48% |
| Four or more | 70% | 95% | 92% |

*The bluff's figures are worked out for 421 crowds that evil people stood in, in about 35 ten-person games with nobody playing (Dec 31). They leave out evil's check on its own lies, which can change an answer.*

**Small crowds now sound close to a real one. Big ones still get "yes" too often,** because evil's frame is in 2 big crowds in 3, and it always names its frame.

## The values

`sim/tuning.gd` is the source of truth. 

| Constant | Value | What it does |
|---|---|---|
| `DOWSER.bluff_small_yes` | 0.25 | With two or three, how often a bluffer says "yes" without its frame there |
| `DOWSER.bluff_pad_prob` | 0.75 | With four or more, how often a bluffer says "yes" without its frame there |
| `DOWSER.ally_hot_heat` | 0.35 | How suspected a teammate must be before a bluffer won't point at a small crowd with them in it |
| `Storyteller.SEER_BROKEN_WRONG` | 0.75 | How often a broken one is wrong |
| `Evil.KILL_INFO_CLAIM`, `KILL_IDENTIFIER_BONUS` | 3.0, 1.0 | What its claim is worth to the Demon |

**Tests:** `test_dowser`, `test_dowser_bluff`, `test_dowser_judge`.

---

# Part 3. Where they differ

*Michael agreed with the draft's suggestions on Dec 31, and all are built: the gift has the first Dowser's name and place, and its bluff sounds more like a real one.*

**Still open:** a bluffer says "yes" about 92% of big crowds, against about 70% for a real one. Bringing it down would mean sometimes saying "no" with its frame there.

*When it reveals is part of [reveal_timing.md](../design/reveal_timing.md), also Beadle's.*
