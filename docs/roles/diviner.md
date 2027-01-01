# Diviner

**Status:** Michael's comments are in (Dec 31, 2026). Not checked by the leads yet. Written by Claude-Vicar.

**Experimental, and the name is a placeholder.** It's a rework of the [Dowser](dowser.md) (Michael, Dec 24). **It's replacing the Dowser now, and taking its name and its place on the default script** (Michael, Dec 31, after playing with it). Quill leads. **The old Dowser is deleted,** with no note for old cases (Michael, Dec 31). When that's built, this file becomes the Dowser's.

- **Part 1 is how it should work:** Michael's rulings, dated. The sections marked *(proposed)* are mine.
- **Part 2 is how it works today,** read from the code (Dec 31), with figures from 32 test games.
- **Part 3 is where the two differ.**

The rules every role shares are in [general_rules.md](general_rules.md).

| | |
|---|---|
| **Side and kind** | Good; information, by day |
| **In game** | "The first time each day the Diviner is out in public on a block with two or more others, learns whether at least one of them is a Minion." |
| **Walks at night** | No |
| **Code** | `sim/roles/diviner.gd` |
| **On a script** | None that's built in. A Dynamic script never lists it beside the Dowser |

---

# Part 1. How it should work

## The reading

**The first time each day it's out in public with two or more others on its block,** it learns one thing about them: whether at least one is a Minion. Everyone sees who was there.

- **The Demon doesn't count.** Nor does someone the Revenant turned. A Scion counts until it becomes the Demon.
- **A Marked person can register as a Minion.**
- **There's no count.** Two Minions read the same as one.

**Why it was made** (Dec 24): the Dowser's "0" clears everybody outright, and a lucky count can find the whole team at once.

## Reading "a Minion among Edda, Jory and Lian" *(proposed)*

- One or more of the three is a Minion.
- Or a Marked person among them registered as one.
- Or the Diviner was poisoned or is Delusional, or is an evil bluffer.

**The smaller the crowd, the more it says.**

## Reading "no Minion among them" *(proposed)*

- **None of them is a Minion.** Any of them could still be the Demon, so it's no reason to stop suspecting someone of that.
- Or the Diviner was broken or is lying.

## How a person named reads it *(proposed)*

**A, good and not Marked, in a "yes":** it's one of the others, or the Diviner is wrong or lying. In a crowd of two, A knows exactly whom it means.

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
| "No Minion", and somebody there is proven a Minion | **For certain:** the Diviner was broken or lying. |
| "Yes" about two people, and one is proven good | **Strongly:** the other is a Minion or Marked. |

## When it's poisoned or Delusional

**It's wrong three times in four** (Dec 24), whichever way the Storyteller leans, so nobody can simply turn it round.

## Evil's side

- **It reads a crowd everyone really saw,** so it can only choose its answer.
- **It aims at evil's Minion frame.**
- **"No Minion" doesn't clear the Demon frame,** so evil is free to say it.
- **The bluff should sound like a real one** (Michael, Dec 31). It names its frame when it can, and never points at a small crowd that would expose a teammate. Otherwise:
  - about two or three good people, it says "yes" a little more often than now, casting doubt on them;
  - about four or more, it says "no" about 1 time in 4.

---

# Part 2. How it works today

It matches Part 1, apart from when it reveals and what Part 3 asks.

## What it learns

**32 ten-person games, nobody playing, a Diviner always in town** (Dec 31). It got 79 readings, about 2.5 a game:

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

## Evil and the Diviner

**Killing it.** A claim is worth 4.0, the same as a Seer's or a Dowser's, though it can't find the Demon.

**Poisoning it.** Evil knows its own team, so it can tell when a reading is wrong. It may keep a misled Diviner alive.

**Bluffing it.** In a crowd of two or three it says "yes" only when its frame is there, unless that would expose a teammate the town already suspects. With four or more it says "yes" when the frame is there, and otherwise three times in four or the truth.

**How close that comes to a real one,** in the crowds evil people really stood in:

| Crowd | A real one's "yes" | The bluff's "yes" |
|---|---:|---:|
| Two | 55% | 28% |
| Three | 51% | 40% |
| Four or more | 70% | 99% |

**So a bluffer says "no" too often about small crowds, and almost always "yes" about big ones.**

## The values

`sim/tuning.gd` is the source of truth. It borrows the Dowser's bluff numbers.

| Constant | Value | What it does |
|---|---|---|
| `DOWSER.bluff_pad_prob` | 0.75 | With four or more, how often a bluffer says "yes" without its frame there |
| `DOWSER.ally_hot_heat` | 0.35 | How suspected a teammate must be before a bluffer won't point at a small crowd with them in it |
| `Storyteller.SEER_BROKEN_WRONG` | 0.75 | How often a broken one is wrong |
| `Evil.KILL_INFO_CLAIM`, `KILL_IDENTIFIER_BONUS` | 3.0, 1.0 | What its claim is worth to the Demon |

**Tests:** `test_diviner`, `test_diviner_bluff`, `test_diviner_judge`.

---

# Part 3. Where they differ

*Michael agreed with all three of the draft's suggestions on Dec 31, and later the same day said to go ahead with rows 2 and 3. None is done yet.*

| | Should | Does today | Who |
|---|---|---|---|
| 1 | Evil's bluff says "yes" more often about small crowds of good people, and "no" about 1 big crowd in 4. | A small crowd without its frame always gets "no". A big one gets "yes" 99% of the time. | Goes in with row 2 (Dec 31) |
| 2 | It replaces the Dowser, on the default script too, and the old one is deleted. | Both exist. The Dowser is on the default script and this isn't. | Quill |
| 3 | It's called the Dowser. | Diviner. | Quill, with row 2 |

**On row 1:** aim for the real one's figures in Part 2, and measure it the same way. How much more often it says "yes" about a small crowd has no number yet, so please propose one.

**On row 2:** in an earlier test of 21 games, good won 13 with either gift. That's too few to say they're even.

*When it reveals is part of [reveal_timing.md](../design/reveal_timing.md), also Beadle's.*
