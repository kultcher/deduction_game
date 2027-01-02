# Chronicler

**Status:** Michael's comments are in (Dec 28, 2026). Not checked by the leads yet. Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated. How people should *read* a Chronicler was never written up, so the sections marked
  *(proposed)* are mine, following the Archivist and the Rumormonger.
- **Part 2 is how it works today,** read from the code at `971c4792` (Dec 28). I read the code; I didn't run any games.
- **Part 3 is where the two differ.**

The rules every role shares are in [general_rules.md](general_rules.md). The Burdens themselves are in [burdens.md](../design/burdens.md).

| | |
|---|---|
| **Side and kind** | Good; information, once, on night 2 |
| **In game** | "On Night 2, learns three people. At the start of the case, one of those people was an ordinary townsfolk, one carried a burden, and the other was a minion." |
| **Walks at night** | No |
| **Code** | `sim/roles/chronicler.gd` (the gift and evil's bluff); the judge's side in `ContentChronicler` (`workshop/cs/SolverKernel.cs`) |
| **On a script** | Not on the default one or Lesser Evils, so it only turns up on Dynamic and custom scripts |

---

# Part 1. How it should work

## The reading

On night 2 it learns three people: "At the start of the case, among Agnes, Bart and Constance, one was an ordinary townsperson, one carried a Burden, and one was a Minion."
It doesn't learn which is which.

- **It's about how the case began.** The three may be dead by now, and a Scion that has since become the Demon still counts as the Minion (Dec 27).
- **None of the three was the Demon** when the case began.
- **It never carries a Burden itself,** so it's never Delusional. Only poison on night 2 can break its gift.
- **The Martyr is rare** among the three, and so is anyone already proven good before the town, about a tenth as likely as anyone else. That holds for broken readings too (Dec 10).

## Reading "one ordinary, one Burdened, one Minion, among A, B and C" *(proposed)*

- One of them is a Minion. The other two are good.
- **None of them is the Demon,** unless a Scion has risen. That's as useful as finding the Minion.
- **The Burden is on one of the three.** There's only one in a case, so anyone else who claims a Burden is lying, or the Chronicler is wrong.
- Or the Chronicler was poisoned on night 2.
- Or it's an evil bluffer, putting someone innocent among the three.

**It's a puzzle that others finish.** Each place that's filled narrows the other two. Once the Burdened one is known, the Minion is one of two.

## How a person named reads it *(proposed)*

**A, good, knows which place is theirs,** unless they might be Delusional.
- **A carries a known Burden:** one of B and C is the Minion, and the other is ordinary.
- **A carries none, as far as they know:** one of B and C carries the Burden, and the other is the Minion. If Delusional is on the script, A may be the Burdened one without knowing it.

Either way, A knows that one of the other two is evil, if they trust the Chronicler.

## Choosing whom to read

It doesn't, and the player can't ask it to.

## Hiding and revealing

**When it reveals (Michael, Dec 29):** Not volunteered before it has its reading. Under real pressure, above all a nomination, most still claim it. See [reveal_timing.md](../design/reveal_timing.md). Built in `sim/reveal_timing.gd`.

- **Before night 2 it hides hard** (Nov 29). It has nothing to tell yet, and a claim would only draw the Demon. It may still confide in a friend it trusts.
- **From day 3 it has little to lose.** Its one reading is in, so it should tell the town as readily as a first-night gift (Nov 29).

## With other readings *(proposed)*

*The strengths are my guesses, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| A claimed a Burden **before** hearing the reading | **Moderately:** A is the Burdened one, so B or C is the Minion. |
| A claims one only **after** hearing it | **Mildly:** the Minion could say so too. |
| Two of the three claim a Burden | **Strongly:** one of them is the Minion, and the third is ordinary. |
| Someone outside the three claims any Burden | **Strongly:** they're lying, or the Chronicler is wrong or lying. |
| A is proven good | **Moderately:** the Minion is B or C. |
| A is hanged, and a Gravedigger finds a Minion | **Strongly:** B and C are both good. |
| A [Rumormonger](rumormonger.md)'s pair shares one name with the three | **Strongly:** that person is the Burdened one, if both readings are sound. |
| An [Archivist](archivist.md)'s pair shares one name with the three | **Moderately:** that person is the Minion. A Marked person could cause it too, as the Burdened one. |
| A Seer's "yes" on one of the three | **Mildly:** the "yes" is the Red Herring or the Mark, or a Scion has risen. |

## When it's poisoned

- **It never fits:** the three aren't one of each.
- **Leaning evil, it names three good people who carry no Burden,** the most suspected first (Dec 7). There are two exceptions:
  - evil bluffing a Burden takes a place, so its claim seems borne out;
  - the Demon takes a place if the town trusts them.

**A working reading is chosen too** (Dec 28). Leaning evil, the Storyteller picks a Minion who could claim a Burden as well, beside the ordinary person the town suspects most. The
true Burdened person has to be there anyway.

What the Storyteller chooses, and why, is in [storyteller.md](../design/storyteller.md#chronicler).

## Evil's side

- **A bluffer puts evil's Minion frame among the three,** beside two others who are good. It's never the Demon frame, because the reading would clear them of being the Demon, and no evil bluff does that
  (Dec 12 and 28).
- **The three fit the Burdens people already know about** (Dec 28). One of them is a good person who has claimed a Burden before the town, or the Ill-Omened, whom evil always knows. A dull liar can
  still miss it.
- **An idea to test, not cleared** (Michael, Dec 28): depending on how many are alive, a bluffing or poisoned Chronicler names **the Demon** beside a Burden holder and either a real Minion or the
  town's top suspect. That "could plausibly protect the demon", since the reading says none of the three is the Demon. It may backfire: if the Chronicler is caught, its three point at the
  Demon. A poisoned one already does something like it, when the town trusts the Demon.

---

# Part 2. How it works today

## Making the reading

**Working gift.** It names a Minion, the Burdened person and an ordinary good person, by how the case began. The Storyteller chooses the Minion and the ordinary person together, by its lean on night 2
(built Dec 28):
- **Leaning evil,** a Minion already claiming a Burden, or failing that a living one who could still claim one, beside the ordinary person the town suspects most.
- **Leaning good,** the other way round: a Minion with no such claim to make, beside the ordinary person the town trusts most.
- **Otherwise,** and about a third of the time even when it leans, anyone, evenly.

"Could still claim one" goes by what's known that night: the Burden is on the script, nobody has claimed it or told the town that nobody holds it, and it fits (Unrequited needs a Minion who walks with
no walking gift to explain it; Ill-Omened needs the real one dead). The rule on the Martyr and anyone proven good still comes first.

**Poisoned.** Leaning evil, and about half the time otherwise, the Storyteller picks the three as Part 1 says. The rest of the time it's three people at random, none of them a Minion. The Demon can be one of them.

The order of the three is shuffled, so it gives nothing away.

## Claiming the gift

- **Before its reading,** it holds back more than any other information gift, on days 1 and 2. In private it's as guarded as a Seer.
- **From day 3** it claims as readily as a first-night gift: with middling traits and no pressure, about 99% of the time at the day 3 meeting, as for the
  [Surveyor](surveyor.md#claiming-the-gift).

The hint it can give is "a gift of official business", shared with the Archivist, Clerk and Registrar.

## How others take it

- **The judge asks whether the case could have begun that way:** one of the three was a Minion, one a good Burden holder, and one good with no Burden. So it clears all three of having been the Demon.
- **A risen Scion** still fits, if someone evil has been hanged since who could have been the first Demon (Dec 27).
- **It's checked against the same past as everyone else's readings** of how the case began (#1571).
- **It counts as accusing all three.** Someone named can answer "it's another of us", if they suspect one of the others at least as much as they do the Chronicler.
- **In the Workshop,** the player picks which of the three was the Minion.

## Evil and the Chronicler

**Killing and poisoning it.** A claim is worth 3.0 up to night 2, like most information gifts. After that it's worth nothing, and a spent gift takes 2.0 off as well (Michael, Dec 22). So one who has claimed by then is
less likely to be killed than someone who has claimed nothing.

**Bluffing it.** The reading is made up on night 2, or made for that night if evil takes up the bluff later. The three are:
- **Evil's Minion frame,** however few are alive, and never its Demon frame (Dec 28).
- **Someone good who is known for a Burden:** the Ill-Omened if it's in play, whom evil always knows, or whoever has claimed one before the town (Dec 28). A dull liar can miss this: it's thought of 30% of the time
  with no Insight, and 90% with the most.
- **Good people at random** for the rest.

**Faking a dead Chronicler.** From night 2 on, an evil Medium can invent a late Chronicler's reading, by the same rules.

## The values

`sim/tuning.gd` is the source of truth.

| Constant | Value | What it does |
|---|---|---|
| `Reveal.WAIT` | 0.9 | How much any gift that waits holds back before its first reading |
| `Roles.ONE_SHOT_GIFT_CLAIM` | 0.3 | How much readier it is to claim after it |
| `Storyteller.MISTAKEN_PLAUSIBLE_SHARE` | 0.5 | How often a poisoned reading helps evil when the lean doesn't decide |
| `Storyteller.PROVES_ITSELF_WEIGHT` | 0.1 | How often the Martyr, or someone proven good, is left in as a choice |
| `Evil.KILL_GIFT_SPENT` | -2.0 | What a spent gift takes off |

**Tests:** `test_chronicler_bluff` (evil's), `test_roles_official`, `test_chronicler_trio` (the working reading), `test_storyteller_batch5` (the poisoned one), `test_storyteller_self_proving` (the Martyr), `test_risen_scion`, `test_group_defence`.

---

# Part 3. Where they differ

*Michael answered all three of the draft's questions on Dec 28, and all of it is built.*

**Built** (Michael, Dec 28; Beadle): evil's bluff always uses the Minion frame, for a dead Chronicler too, and includes somebody good who is known for a Burden.

**Built** (Michael, Dec 28; Quill): the Storyteller chooses a working Chronicler's three.

Nothing is left to build here.
