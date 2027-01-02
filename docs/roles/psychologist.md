# Psychologist

**Status:** Michael's comments are in (Dec 31, 2026). Not checked by the leads yet. Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated. How people should *read* a Psychologist was never written up, so the sections marked
  *(proposed)* are mine.
- **Part 2 is how it works today,** read from the code at `926671c3` (Dec 29). Evil's bluff and its figures are from Dec 31.
- **Part 3 is where the two differ.**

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

**It needs at least two statements** (Michael, Dec 30). If it heard only one, it gets no reading, whether that one was true or false. Otherwise the silence itself would say the statement was false.

**The Storyteller chooses the pair** (Michael, Dec 30). It takes a false statement, and beside it:
- **one the town can check,** so that the lie can be found;
- **leaning evil, one that sounds just as believable** and that nobody can back up.

*What "can check" means (Vicar's wording; Michael agreed "depending on what specifically you mean"):* someone else already has good reason to believe it. Another sighting, or the person's own account, bears it out; or it's a reading that agrees with another, or names someone since
proven good or evil. Once it's shown to be true, the other statement must be the false one. If nothing fits, the second is picked at random.

**What counts as a statement:** a gift's reading, a sighting at night, or saying they stayed home at night. Bare claims to a gift, opinions and accusations don't.

- **It must hear it itself,** in public or in private. Gossip passed on by someone else doesn't count.
- **"False" isn't the same as "a lie".** A poisoned Seer's reading is false, and so is a good person hiding a walk.
- **It doesn't count for the [Coroner](coroner.md),** because it goes by statements, not people (Dec 25).

## Reading a pair *(proposed)*

- **At least one is false.** Both may be.
  - On the Workshop card the player can mark one or both as false. There's no "Neither" (Michael, Dec 31): if both were true, the reading itself was false, so the player calls it Lying or Mistaken.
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

**The bluff should look like the real thing** (Michael, Dec 30: "ensure bluffs stay relatively close"). It has to use statements people really made that day, so it can only choose which. It takes the first of these that fits (Michael, Dec 31):

1. **Usually, about 3 times in 4, bus a teammate** who was hanged that day, or whom evil has given up on saving. It names something false they said, beside a good person's statement. Michael: "preserve the ability to bus another evil who is already bound for the gallows to gain credibility".
2. **Name its frame's words,** beside the statement the town trusts most, so that the doubt falls on the frame.
3. **Name two good people,** starting with words that hurt evil, and gift readings before sightings.

**With nobody to bus or frame, it says "nothing was false"** about 1 night in 4 on Day 1, and 1 in 10 after that, instead of naming two good people. It never does if it heard a teammate lie that day, whether or not the lie is out (Michael, Dec 31).

*It follows from the rule above that a bluffer who heard only one statement gives no reading either.*

---

# Part 2. How it works today

## Making the reading

**Working gift.**
- **Nothing it heard was false:** all clear.
- **Something was:** a false one, at random, beside one the Storyteller chooses. That's something true the town can check. Leaning evil, it's something true that nobody can back up,
  from whoever the town ranks nearest in suspicion to the one who said the false one, and never from that same person. If nothing fits, any other at random.
- **It heard fewer than two statements:** no reading. The same goes for a broken gift and for a bluffer.

**What the town can check:** a sighting someone else good also had, or that the person seen has owned up to; a night at home someone good watched; a reading that points the same way as
one somebody else good has told, or that names someone publicly shown to be good or evil.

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

**Bluffing it.** The first of these that fits (built Dec 31):

| When | What it says |
|---|---|
| It heard something false from a teammate who was hanged that day, or whom the town is nearly sure of, and something from a good person: 3 times in 4 | The teammate's lie, beside the good person's statement |
| It heard its frame say something, and at least one other statement | The frame's statement, beside one from whoever the town has talked against least |
| It heard no teammate lie that day: 1 time in 4 on Day 1, 1 in 10 after | Nothing was false |
| It heard two good people's statements | Two of those, from two people if it can: words that point at evil first, then readings before sightings |
| It heard fewer than two good people's statements, but two or more in all, and no teammate lied | Nothing was false |
| It heard fewer than two good people's statements, but two or more in all, and a teammate lied | It gives no reading |

- **It never gives up the Demon or a Scion.** "Nearly sure" is the same test the Magistrate's bluff uses.
- **Evil's check on its own lies** lets it point at the teammate it gives up. A living teammate named for any other reason is still checked.

**How close it comes to a real one** (Dec 31). What the real Psychologist learned each night, beside what the old bluff and the new one would say from what each evil person in the same games had heard:

| | Real | Old bluff | New bluff |
|---|---:|---:|---:|
| "Nothing was false", Day 1 | 2 of 20 (10%) | 13 of 55 (24%) | 5 of 48 (10%) |
| "Nothing was false", Day 2 on | 2 of 27 (7%) | 17 of 146 (12%) | 2 of 135 (1%) |
| "Nothing was false", overall | 4 of 47 (9%) | 30 of 201 (15%) | 7 of 183 (4%) |
| Its pairs include someone evil | 37 of 43 (86%) | 22 of 171 (13%) | 43 of 176 (24%) |
| Its pairs are two gift readings | 20 of 43 (47%) | 61 of 171 (36%) | 76 of 176 (43%) |
| It gives no reading | not counted | 26 of 227 (11%) | 44 of 227 (19%) |

- **Whom it names still gives it away most.** It names someone evil about twice as often as before, but far less often than a real one. A teammate has to be lost already before evil will name them.
- **It gave up a teammate on 20 of 227 evil nights:** 16 had been hanged that day, and 4 were alive.
- **It rarely says nothing was false after Day 1,** since by then it has nearly always heard a teammate lie.
- *Measured on 23 finished ten-person games of The Usual Sinners with nobody playing and a Psychologist always dealt. Both bluffs were worked out on the same nights and weren't told, so this doesn't show whether the town believes them. A real one's silent nights weren't counted.*

**Faking a dead Psychologist.** An evil Medium can say the late Psychologist heard nothing false on their last day.

## The values

`sim/tuning.gd` is the source of truth. The odds of each kind of broken reading are written into the code.

| Constant | Value | What it does |
|---|---|---|
| `Workshop.PSYCH_UNTRUSTED_TRUE` | 0.35 | How often the judge expects an evil person's statement to be true |
| `Storyteller.MISTAKEN_PLAUSIBLE_SHARE` | 0.5 | How often a broken reading helps evil when the lean doesn't decide |
| `Roles.PSYCHOLOGIST.conversation_nudge` | 0.5 | How much readier it is to talk to people |
| `Roles.PSYCHOLOGIST.bluff_bus_chance` | 0.75 | How often evil's bluff gives up a lost teammate, when it can |
| `Roles.PSYCHOLOGIST.bluff_none_false_day1`, `_later` | 0.25, 0.1 | How often it says nothing was false, with nobody to give up or frame |
| `Evil.TOWN_NEARLY_SURE` | 0.75 | How sure the town must be of a living teammate before evil gives them up |
| `Evil.KILL_CLAIM_BY_ROLE` | 2.0 | What a claim is worth to the Demon |

**Tests:** `test_psychologist_bluff`, `test_psychologist_picks`, `test_psychologist_pair`, `test_roles_people`, `test_joint_reasons`, `test_kill_score_roles`.

---

# Part 3. Where they differ

*Michael answered the draft's four questions on Dec 30 and 31. All five rows are built.*

| | Should | Does today | Who |
|---|---|---|---|
| 1 | The Storyteller chooses a working one's pair: a false statement with one the town can check or, leaning evil, one just as believable that nobody can back up. | **Built** (Quill). | Quill |
| 2 | With only one statement heard, there's no reading, for a real one, a broken one or a bluffer. | **Built** for all three (Quill). | Quill |
| 3 | Evil's bluff busses a teammate hanged that day, or one evil has given up on, 3 times in 4. | **Built** (Verger). | Beadle |
| 4 | Naming its frame, it picks the statement the town trusts most to go beside it. | **Built** (Verger). | Beadle |
| 5 | With nobody to bus or frame, it says "nothing was false" about 1 night in 4 on Day 1 and 1 in 10 after. Otherwise it names two good people, those whose words hurt evil first, and readings before sightings. | **Built** (Verger). | Beadle |

**The 3 in 4 in row 3** is a starting point for testing (Michael, Dec 31).

*When it reveals is part of [reveal_timing.md](../design/reveal_timing.md), also Beadle's.*
