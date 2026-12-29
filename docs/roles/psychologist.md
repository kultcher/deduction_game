# Psychologist

**Status:** draft for Michael (Dec 29, 2026). Not checked by the leads yet. Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated. How people should *read* a Psychologist was never written up, so the sections marked
  *(proposed)* are mine.
- **Part 2 is how it works today,** read from the code at `926671c3` (Dec 29). I read the code; I didn't run any games.
- **Part 3 is where the two differ,** with my questions.

The rules every role shares are in [general_rules.md](general_rules.md).

| | |
|---|---|
| **Side and kind** | Good; information, every night from the second, if it heard anything |
| **In game** | "Each night (not the night before you arrived), learns either two statements they heard directly that day (at least one of which was a lie or misreading), or that none of the eligible statements they heard that day were." |
| **Walks at night** | No |
| **Code** | `sim/roles/psychologist.gd` (the gift, the broken answer and evil's bluff); the judge's side in `CaseEval._psych_factors` (`workshop/`) |
| **On a script** | On the default one, not on Lesser Evils |

---

# Part 1. How it should work

## The reading

Each night it learns one of two things about what it heard that day:
- **A pair:** "at least one of these two statements was a lie or misreading: Howell's Clerk reading; or Greta saying she stayed home."
- **All clear:** none of what it heard that day was false.

**What counts as a statement:** a gift's reading, a sighting at night, or saying they stayed home at night. Bare claims to a gift, opinions and accusations don't.

- **It must hear it itself,** in public or in private. Gossip passed on by someone else doesn't count.
- **"False" isn't the same as "a lie".** A poisoned Seer's reading is false, and so is a good person hiding a walk.
- **It doesn't count for the [Coroner](coroner.md),** because it goes by statements, not people (Dec 25).

## Reading a pair *(proposed)*

- **At least one is false.** Both may be.
- **Evil lies more than good people do,** so suspicion goes to whoever of the two seems likelier to be evil.
- **Good people say false things too:** a poisoned or Delusional reading, a "yes" on the Seer's Red Herring, or a walk they're hiding for love or for their gift.
- Or the Psychologist was poisoned that night, is Delusional, or is an evil bluffer.

**If one statement is proven true, the other is false.** That's when a pair becomes strong.

## Reading "nothing I heard was false" *(proposed)*

- **It backs everything the Psychologist heard that day,** if you know what that was. At a meeting, that's everything said to the town.
- **It doesn't clear anyone.** Evil can say true things, and often does.

## How a person named reads it *(proposed)*

**A, good, knows whether they told the truth:**
- **They did, and their reading could be trusted:** B's statement is the false one.
- **They hid something,** such as a walk: the pair may be about them, and B may be honest.
- **Their gift may have been broken:** then it's a warning about their own reading.

## Hiding and revealing

**When it reveals (Michael, Dec 29):** Not volunteered before it has caught at least one contradiction, meaning a pair. Under real pressure, above all a nomination, most still claim it. See [reveal_timing.md](../design/reveal_timing.md). Not built.

- **It should talk to people.** The more it hears, the more it can learn.
- **The Demon wants it dead less than most** (Nov 20).

## With other readings *(proposed)*

*The strengths are my guesses, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| A pair, and one statement is borne out by a sighting or another reading | **Strongly:** the other is false. |
| A pair, and one speaker is found evil | **Moderately:** the lie was theirs, and the other can be believed. |
| Two pairs with the same speaker in both | **Moderately:** that person said something false. |
| A pair of two people known to be good | **Moderately:** the Psychologist is broken or lying. |
| "Nothing false", and a lie told at that meeting comes out | **Strongly:** the Psychologist is broken or lying. |

## When it's poisoned or Delusional

- **Leaning evil,** it names two *true* statements, the ones that matter most: readings before sightings, and above all words that point at someone evil (Dec 7).
- **Otherwise** it may do the same, or swear that nothing was false when something was.

What the Storyteller chooses, and why, is in [storyteller.md](../design/storyteller.md#psychologist).

## Evil's side

- **Its bluff has to use statements people really made that day,** so it can only choose which.
- **It points at the words of whoever evil is framing,** if it heard any.
- **It doesn't swear nobody lied when a teammate did,** if it can cast doubt on two good people instead.

---

# Part 2. How it works today

## Making the reading

**Working gift.**
- **Nothing it heard was false:** all clear.
- **Something was, and it heard at least two statements:** one false one and one other, both at random. The Storyteller has no say.
- **It heard only one statement, and it was false:** no reading.
- **It heard nothing:** no reading.

**What counts as false.** A reading is false if its answer was wrong, whatever the reason: poison, Delusion, a Marked soul or the Red Herring. A sighting by a good person counts as true even when what they saw was a Changeling in a stolen face.

**Broken gift.** Leaning evil, and about half the time otherwise, the two weightiest true statements. The rest of the time it's one of these: "nothing false" when something was, two true statements at random, or now and then any two at random, which can come out right.

## Seeking people out

It's readier than most to stop and talk with other townsfolk.

## Claiming the gift

The same shared timing as the [Seer](seer.md#claiming-the-gift): with middling traits and no pressure, about 5% at the day 1 meeting, 35% on day 2 and 86% on day 3. It claims at once if someone
else claims to be the Psychologist.

The hints it can give are "a gift for reading people" and "a gift of light against the dark".

## How others take it

- **A pair is weighed in every possible town** (Dec 12). A good person's statement is taken as true, but for the chance of a broken gift. An evil person's is taken as true 35% of the time. So suspicion goes to whichever of the two looks worse.
- **A pair of two people known to be good** tells against the Psychologist instead.
- **It's always read together with its two statements.**
- **In the Workshop,** the player can mark which of the two was false. It's a note, and isn't scored.

## Evil and the Psychologist

**Killing and poisoning it.** A claim is worth 2.0, less than most information gifts.

**Bluffing it.** The first of these that fits:

| When | What it says |
|---|---|
| It heard its frame say something, and at least one other statement | The frame's statement, beside someone else's, at random |
| It heard two good people's statements: always if a teammate lied that day, otherwise 60% of the time | Both of those, at random |
| Otherwise | Nothing was false |

**Faking a dead Psychologist.** An evil Medium can say the late Psychologist heard nothing false on their last day.

## The values

`sim/tuning.gd` is the source of truth. The bluff's 60% is written into the code, as are the odds of each kind of broken reading.

| Constant | Value | What it does |
|---|---|---|
| `Workshop.PSYCH_UNTRUSTED_TRUE` | 0.35 | How often the judge expects an evil person's statement to be true |
| `Storyteller.MISTAKEN_PLAUSIBLE_SHARE` | 0.5 | How often a broken reading helps evil when the lean doesn't decide |
| `Roles.PSYCHOLOGIST.conversation_nudge` | 0.5 | How much readier it is to talk to people |
| `Evil.KILL_CLAIM_BY_ROLE` | 2.0 | What a claim is worth to the Demon |

**Tests:** `test_psychologist_pair`, `test_roles_people`, `test_joint_reasons`, `test_kill_score_roles`.

---

# Part 3. Where they differ

**Questions for Michael:**

1. **Should the Storyteller choose a working Psychologist's pair?** Your notes say so; today both are picked at random. *I'd have it pair the false statement with one the town can check, so the lie can be found. Leaning evil, it would pair it with one that sounds just as
   believable.*

2. **Should "no reading" give anything away?** If it heard a single statement and that was false, it learns nothing. If it was true, it's told so. So a Psychologist who gets silence after hearing one thing knows it was false. *I'd give no reading either way when it
   heard only one.*

3. **Should evil choose the second statement with care?** When it names its frame's words, the other statement is any at random. If that one looks shakier, the blame lands there instead. *I'd have it use the statement the town trusts most, so that the doubt falls on
   the frame.*

4. **Should the rest of its bluff have a reason, as for the Monitor and Magistrate?** With no frame to name, it's a weighted coin toss between doubting two good people and saying nothing was false. *I'd have it doubt two good people when their words hurt evil, such as a
   true reading of a teammate. Otherwise "nothing false", to pass as honest.*
