# Gravedigger

**Status:** Michael's comments are in (Dec 28, 2026). Not checked by the leads yet. Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated. How people should *read* a Gravedigger was never written up, so the sections marked
  *(proposed)* are mine.
- **Part 2 is how it works today,** read from the code at `f9722145` (Dec 28). I read the code; I didn't run any games.
- **Part 3 is where the two differ.**

The rules every role shares are in [general_rules.md](general_rules.md).

| | |
|---|---|
| **Side and kind** | Good; information, on the night after each hanging |
| **In game** | "Each night after an execution, learns the true role of the executed." |
| **Walks at night** | No |
| **Code** | `sim/roles/gravedigger.gd` (the gift, the broken reading and evil's bluff); the judge's side in the role check (`workshop/role_constraints.gd`, `workshop/cs/RoleConstraints.cs`) |
| **On a script** | On the default one, on Lesser Evils and in the tutorial |

---

# Part 1. How it should work

## The reading

The night after a hanging, it learns the hanged person's true role: "I learned that Howell, whom we hanged, was the Poisoner."

- **Only the hanged.** People killed at night say nothing to it.
- **A Martyr hanged in someone's place counts** as that day's hanging.
- **No hanging, no reading.**
- **The true role, whatever they claimed.** A Marked person may read as an evil role.
- **"The Demon" only where a Scion could have risen** (Dec 28): one was on the script, and five or more were alive before the hanging. Otherwise the game would be over, so everyone could tell the reading was wrong.
- **It comes before that night's kill,** so a Gravedigger killed the same night still learned it, and a Medium can pass it on.
- **It doesn't count for the [Coroner](coroner.md),** because the hanging decides whom it reads (Dec 25).

## Reading "A was the Poisoner" *(proposed)*

- **A was the Poisoner.** The town has one Minion fewer to find, and every poisoning since the hanging needs another cause.
- Or A was good and Marked.
- Or the Gravedigger was poisoned that night, is Delusional, or is an evil bluffer.

## Reading "A was the Clerk" *(proposed)*

- **A was good, and really held that gift.** What A told the town is worth believing again, unless A's own gift was broken.
- **Those who pushed for the hanging were wrong.** That's worth a look, but good people are often wrong.
- Or the reading is false, and A may have been evil. An evil Gravedigger covers for a teammate this way.

## What it can't tell

- **Whether A had been turned evil.** Someone cursed by the Revenant keeps their gift, so they read as the role they always had.
- **Which reading of a Marked person is the false one.** "A was the Poisoner" sounds the same either way.

## Hiding and revealing *(proposed)*

**When it reveals (Michael, Dec 29):** Not volunteered before it has read a hanging, though under real pressure, above all a nomination, most still claim it. After that about day 3, sooner for a surprising result, such as someone the town was sure was evil reading as good. See [reveal_timing.md](../design/reveal_timing.md). Built in `sim/reveal_timing.gd`.

- **It has nothing to tell before a hanging,** so claiming early only makes it a target.
- **A reading that names an evil role is worth telling at once.** It shows the town was right, and says which Minion is gone.
- **A good role is harder news,** but it frees the hanged person's own word, so it shouldn't wait long.

## Voting

**It leans a little towards any hanging,** because its gift needs one (Nov 17 and 21). It's a private motive that it never gives as a reason, and it's kept small. A broken Gravedigger has it too, since it can't
know its gift is broken.

## With other readings *(proposed)*

*The strengths are my guesses, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| An Archivist said "A or B is the Poisoner", and A reads as the Poisoner | **Strongly:** both are right, and B is unproven. |
| The same pair, and A reads as good | **Moderately:** B is next, or one of them was Marked. |
| A reads as a gift someone living claims | **Strongly:** the living claimant or the Gravedigger is lying, or the reading is broken. |
| A Coroner calls A evil, and the Gravedigger names a good role | One of the two is broken or lying, or A was Marked. |
| A reads as the Poisoner, and a gift fails later | **Moderately:** it was Delusional, or the reading was false. |

## When it's poisoned or Delusional

- **It never gives the true role** (Dec 6), with one exception below.
- **Leaning evil** (Dec 6):
  - **a good person** reads as a plausible Minion: usually not the Revenant, and not the Changeling once a lack of odd night sightings has likely ruled one out;
  - **an evil person** reads as the good role they claimed.
- **The Minion it names follows what the town already suspects** (Dec 28). If a reading, such as an Archivist's, has already tied that person to a Minion, it names that one.
- **When it names another good role, it makes the dead person look like someone who lied for good reasons** (Dec 28), as good people sometimes do ([good_lies.md](../design/good_lies.md)):
  - **They claimed a low-value gift:** it names a more valuable one, preferring one nobody has claimed. They seem to have been hiding it.
  - **They claimed a high-value gift:** it names the Veteran, or a later role that wants to be targeted. They seem to have been baiting the Demon.
  - **They claimed nothing:** it names a valuable gift nobody has claimed, as if they'd kept it back *(small call, Vicar)*.
  - **If none of these fits,** such as when the Veteran isn't on the script or someone living claims it, it names a Minion *(small call, Vicar)*.
- **Someone proven good never reads as evil** (Dec 11): anyone the Demon killed, or proven by a Martyr.
- **A Martyr who died in someone's place** still reads as the Martyr, except one time in ten. Leaning evil it always does, so the reader seems sound (Dec 11).

What the Storyteller chooses, and why, is in [storyteller.md](../design/storyteller.md#gravedigger).

## Evil's side

- **After a good person hangs, it says what the town already believes** (Nov 11). The surer the vote was, the likelier it calls them a Minion. After a close vote it usually backs their claim.
- **After a teammate hangs, it covers for them or gives them up** (Nov 18). Giving them up makes it look honest.
- **It never frames someone the town saw proven good** (Dec 11).
- **The Minion it names follows what the town already suspects,** as a broken reading's does. It's rarely the Changeling, and after day 2 only if there have been unexpected night sightings (Dec 28).
- **When it has to guess a good role,** it guesses one nobody has claimed (Dec 28).
- **It may name the Revenant** as often as any other Minion (Michael declined a lean against it, Dec 21).

---

# Part 2. How it works today

## Making the reading

**Working gift.** The hanged person's role. If they were Marked, they register as evil 65% of the time, 80% when leaning evil and 50% when leaning good. The role shown is then:
- **leaning evil,** a Minion's that's really in play;
- **otherwise,** any Minion's on the script, or the Demon's where a Scion could have risen: one was on the script, and five or more were alive before the hanging.

**Broken gift.**

| The hanged person was | Leaning evil, and about half the time otherwise | The rest of the time |
|---|---|---|
| Good | The Minion a reading the town heard has already tied to them. Otherwise any but the Revenant, and not the Changeling from day 3 | A good role that makes them look like they lied for good reasons (below) |
| Evil | The good role they claimed, or were going to | Another Minion's role, or the Demon's where a Scion could have risen |

**The good role it names,** by what they'd claimed before the town:

| They claimed | It names |
|---|---|
| A low-value gift | A valuable one nobody else has claimed. If all are claimed, any valuable one |
| A valuable gift | The Veteran, if it's on the script and nobody living claims it |
| Nothing | A valuable gift nobody has claimed |

If none fits, it names a Minion: the tied one, or any plausible one, the Revenant included. It never names the reader's own gift.

Valuable means what a good person would hide from the Demon (`SafetyLie.worth_hiding`), split for now like this:
- **Valuable:** Augur, Chronicler, Confessor, Coroner, Diviner, Dowser, Gravedigger, Lamplighter, Magistrate, Medium, Monitor, Night Watch, Psychologist, Registrar, Seer, Warden.
- **Low-value:** Archivist, Clerk, Gainsayer, Martyr, Rumormonger, Sexton, Surveyor, Veteran.

## Claiming the gift

The same shared timing as the [Seer](seer.md#claiming-the-gift): with middling traits and no pressure, about 5% at the day 1 meeting, 35% on day 2 and 86% on day 3. It claims at once if someone
else claims to be the Gravedigger.

The hints it can give are "a gift of the dead", "a gift of the gallows" and "a gift of true callings".

## How others take it

- **The judge asks whether the roles could be dealt that way,** beside every claim and every other reading. A Marked explanation is weighed at 65%.
- **It must fit a real hanging.** A reading about someone who wasn't hanged that day can't be honest.
- **A Demon who was hanged and replaced by a Scion** still fits "the Demon".
- **The player's standing moves with it.** Someone who believes a reading that proves the player right about a hanging trusts them more. If it shows that a friend of theirs was innocent, they trust the player a
  little less.

## Evil and the Gravedigger

**Killing and poisoning it.** A claim is worth 3.0, like most information gifts. It gets no bonus for naming people, because it reads only the dead. The Poisoner leaves a claimed one alone on a night with no hanging to read.

**Bluffing it.**

| Who hanged | What it says |
|---|---|
| A good person | A Minion, with a chance that rises with how sure the vote was: at middling confidence, about 15% after a bare majority and 90% after a unanimous one. Otherwise the role they claimed. If they claimed none, a good role that nobody has claimed and no teammate means to |
| A teammate | Their real role, or the one they claimed. Which it leans towards depends on who's bluffing, and it takes the other 35% of the time |
| A Martyr who died for someone | The Martyr, always |

- **Which Minion:** the one a reading has already tied to them, if the town or the bluffer has heard one. Otherwise any on the script, except the Changeling, which it may name only 1 time in 5, and after day 2 only if the town has heard of someone out at night who hasn't claimed a gift that walks. Never one a Gainsayer has ruled out before the town (`sim/false_minion.gd`).
- **A Demon or Scion** leans towards giving a teammate up on its first such reading, and towards covering after that. **A Minion** leans towards covering, unless it's badly exposed.
- **If the lie would hurt evil,** and it notices, it can name another good role instead.

**Faking a dead Gravedigger.** An evil Medium can invent its last reading. It calls a hanged good person a Minion, chosen the same way, and a hanged teammate whatever they claimed.

## The values

`sim/tuning.gd` is the source of truth.

| Constant | Value | What it does |
|---|---|---|
| `Setup.MARKED_CHECK_CHANCE` | 0.65 | A Marked person registering, for the judge and under a neutral lean |
| `Storyteller.MARKED_CHECK_EVIL`, `MARKED_CHECK_GOOD` | 0.8, 0.5 | The same when the Storyteller leans |
| `Storyteller.MISTAKEN_PLAUSIBLE_SHARE` | 0.5 | How often a broken reading helps evil when the lean doesn't decide |
| `Storyteller.CHANGELING_IMPLAUSIBLE_FROM_DAY` | 3 | When a broken reading stops calling a good person the Changeling |
| `Storyteller.MARTYR_BROKEN_WRONG` | 0.1 | How often a broken reading gets a proven Martyr wrong |
| `Roles.GRAVEDIGGER.hanging_lean` | 0.08 | Its lean towards any hanging |
| `Evil.GRAVEDIGGER_FRAME_BASE`, `_CONF`, `_SURE` | 0.05, 0.2, 0.75 | The chance evil calls a hanged good person a Minion |
| `Evil.FALSE_CHANGELING_CHANCE` | 0.2 | How often evil's bluff may name the Changeling at all |
| `Evil.BLUFF_BLEND_PROB` | 0.35 | How often a bluffer takes its less favoured choice |
| `Evil.KILL_INFO_CLAIM` | 3.0 | What a claim is worth to the Demon |

**Tests:** `test_false_minion`, `test_gravedigger_bluff`, `test_gravedigger_lean`, `test_storyteller_batch1`, `test_proven_good_never_evil`, `test_execution_aftermath`, `test_bluff_blend`.

---

# Part 3. Where they differ

*Nowhere now. Michael agreed with the draft's four suggestions on Dec 28, and made the third more particular. All four are built (Dec 29; Part 2 describes them).*
