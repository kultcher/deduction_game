# Magistrate

**Status:** Michael's comments are in (Dec 29, 2026). Not checked by the leads yet. Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated. How people should *read* a Magistrate was never written up, so the sections marked
  *(proposed)* are mine.
- **Part 2 is how it works today,** read from the code at `926671c3` (Dec 29). I read the code; I didn't run any games.
- **Part 3 is where the two differ.**

The rules every role shares are in [general_rules.md](general_rules.md).

| | |
|---|---|
| **Side and kind** | Good; information, on nights after a nomination, from the first full day |
| **In game** | "Each night, learns whether the first townsperson (other than you or the Magistrate) to nominate that day shared an alignment with their nominee." |
| **Walks at night** | No |
| **Code** | `sim/roles/magistrate.gd` (the gift, the broken answer and evil's bluff) |
| **On a script** | On Lesser Evils and in the tutorial, not on the default one |

---

# Part 1. How it should work

## The reading

The night after a meeting, it learns about that day's **first nomination made by a townsperson:** "Agnes and Howell shared an alignment", or "did not".

- **The player's nominations don't count** (Nov 29), and nor do the Magistrate's own.
- **No such nomination, no reading.**
- **It goes by the sides they were on when the nomination was made.** A Revenant's curse at that meeting changes nothing.
- **A Marked person may register as evil,** which can turn the answer either way.
- **It doesn't count for the [Coroner](coroner.md),** because it goes by who nominated (Dec 25).

## Reading "A and B did not share an alignment" *(proposed)*

- **One of them is evil and the other is good.** It doesn't say which.
- Or they're both good, and one is Marked.
- Or the Magistrate was poisoned that night, is Delusional, or is an evil bluffer.

**It ties them together.** Whatever proves one of them settles the other. Hang one and learn their side, and you know both.

## Reading "A and B shared an alignment" *(proposed)*

- **They're both good, or both evil.** Most people are good, so it's usually the first.
- Or one is evil, and the other is good but Marked.
- Or the reading is false.

**An evil person nominating a teammate gets the same answer as two good people.** So it backs a pair only as far as you trust one of them already.

## How a person named reads it *(proposed)*

**A, good and not Marked, knows their own side,** so either answer tells them B's:
- "shared": B is good;
- "did not share": B is evil.

That holds unless B is Marked, or the Magistrate is broken or lying. **No one else gets as much from a Magistrate as the good people it names.**

## Choosing whom to read

It can't. But it can hold back at the start of a meeting and let someone else nominate first, since its own nomination doesn't count.

## Hiding and revealing

**When it reveals (Michael, Dec 29):** Not volunteered before it has at least one reading. Under real pressure, above all a nomination, most still claim it. See [reveal_timing.md](../design/reveal_timing.md). Built in `sim/reveal_timing.gd`.

**The Demon wants it dead less than most** (Dec 26), about as much as a Monitor.

## With other readings *(proposed)*

*The strengths are my guesses, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| "Did not share", and one of the two is hanged and found evil | **Strongly:** the other is good. |
| "Did not share", and one of the two is proven good | **Strongly:** the other is evil. |
| "Shared", and one of the two is proven evil | **Strongly:** so is the other. |
| Two readings with the same person in both | **Moderately:** they link three people's sides together. |
| "Did not share", with the Marked on the script and either of them claiming it | **Weakly:** the claim explains it. |

## When it's poisoned or Delusional

- **It's wrong three times in four** (Dec 7), like the Seer, so nobody can simply turn it round.
- **Leaning evil** (Dec 7), by whom the town trusts:
  - someone trusted and good, with someone evil, "share an alignment";
  - someone trusted and good, nominating someone else good, "do not";
  - someone good whom the town already suspects, nominating someone trusted or evil, "do not".
- **It never clears the person evil is framing as the Demon** (Dec 12).

What the Storyteller chooses, and why, is in [storyteller.md](../design/storyteller.md#magistrate).

## Evil's side

- **Its bluff has to fit a nomination everyone saw,** so all it chooses is the answer.
- **It points at whoever evil is framing,** where it can.
- **With two teammates, it says "shared"** (Dec 29), unless the town is already sure of one of them. Then "did not share" makes the other look good.
- **With two good people and nobody to frame,** it says "did not share" if the town already suspects one of them, to push that along. Otherwise "shared", to pass as honest (Dec 29).
- **A sharp one lets someone else nominate first once a Magistrate has claimed** (Dec 29), unless it's nominating a teammate or needs to save one. A dull one doesn't think of it.
- **Evil can keep a Magistrate poisoned** instead of killing it, once it knows its readings come out wrong (Dec 20).

---

# Part 2. How it works today

## Making the reading

**Working gift.** It takes the day's first nomination by anyone but the player and itself. Each of the two registers as evil if they were evil then. A Marked one registers as evil 65% of the time, 80% when leaning evil and 50% when leaning good.

**Broken gift.** Leaning evil, the answer in Part 1 if one fits. Otherwise it's wrong three times in four. Either way, an answer that would clear the person evil is framing as the Demon is turned round.

## Claiming the gift

The same shared timing as the [Seer](seer.md#claiming-the-gift): with middling traits and no pressure, about 5% at the day 1 meeting, 35% on day 2 and 86% on day 3. It claims at once if someone
else claims to be the Magistrate.

The hints it can give are "a gift of the town's affairs" and "a gift of the gallows".

## How others take it

- **The judge asks whether the two could be on those sides,** as they stood when the nomination was made. A Marked explanation is weighed at 65%.
- **It's the only gift whose reading depends on who nominated whom,** so the record of nominations is read with it.

## Evil and the Magistrate

**Killing and poisoning it.** A claim is worth 2.0, down from 3.0 (Dec 26).

**Checking it.** Evil knows its own team, so it can tell at once whether a reading is true. A wrong one tells it the Magistrate is broken, unless a Marked person could explain it.

**Bluffing it.** It answers by who the two really are:

| The pair | It says |
|---|---|
| One evil, one good | "Shared", which hides the split |
| Both good, and one is evil's frame | "Did not share", to point at them |
| Both evil | "Shared", unless the town is nearly sure of just one of them. Then "did not share" |
| Any other two good people | "Did not share" if one of them is among the town's top three suspects, else "shared" |

If the answer would make evil look worse, and it notices, it can give the other one.

**The day's first nomination.** Once a good Magistrate has claimed, before the town or to evil, an evil person with Insight 0.6 or more doesn't make it. It still nominates a teammate, or anyone when a teammate is on
the block.

**Faking a dead Magistrate.** An evil Medium can invent its last reading: "did not share" if evil's frame is one of the two, and "shared" otherwise.

## The values

`sim/tuning.gd` is the source of truth.

| Constant | Value | What it does |
|---|---|---|
| `Setup.MARKED_CHECK_CHANCE` | 0.65 | A Marked person registering, for the judge and under a neutral lean |
| `Storyteller.MARKED_CHECK_EVIL`, `MARKED_CHECK_GOOD` | 0.8, 0.5 | The same when the Storyteller leans |
| `Storyteller.SEER_BROKEN_WRONG` | 0.75 | How often a broken answer is wrong |
| `Evil.KILL_CLAIM_BY_ROLE` | 2.0 | What a claim is worth to the Demon |
| `Evil.TOWN_NEARLY_SURE` | 0.75 | How sure the town must be of one teammate for "did not share" |

**Tests:** `test_magistrate_evil`, `test_roles_official`, `test_storyteller_batch3`, `test_storyteller_demon_frame`, `test_fabrication_check`, `test_tutorial_case`.

---

# Part 3. Where they differ

*Michael agreed with all three of the draft's suggestions on Dec 29. All three are built (Dec 30).*

| | Should | Does today | Who |
|---|---|---|---|
| 1 | With two teammates, evil's bluff says "shared", unless the town is already sure of one of them. | The same. | Beadle |
| 2 | With two good people and no frame, it says "did not share" if the town suspects one of them, and otherwise "shared". | The same. | Beadle |
| 3 | A sharp evil person avoids making the day's first nomination once a Magistrate has claimed, except against or for a teammate. | The same. | Beadle |

*When it reveals is part of [reveal_timing.md](../design/reveal_timing.md), also Beadle's.*
