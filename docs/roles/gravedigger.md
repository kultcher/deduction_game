# Gravedigger

**Status:** draft for Michael (Dec 28, 2026). Not checked by the leads yet. Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated. How people should *read* a Gravedigger was never written up, so the sections marked
  *(proposed)* are mine.
- **Part 2 is how it works today,** read from the code at `f9722145` (Dec 28). I read the code; I didn't run any games.
- **Part 3 is where the two differ,** with my questions.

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
- **Someone proven good never reads as evil** (Dec 11): anyone the Demon killed, or proven by a Martyr.
- **A Martyr who died in someone's place** still reads as the Martyr, except one time in ten. Leaning evil it always does, so the reader seems sound (Dec 11).

What the Storyteller chooses, and why, is in [storyteller.md](../design/storyteller.md#gravedigger).

## Evil's side

- **After a good person hangs, it says what the town already believes** (Nov 11). The surer the vote was, the likelier it calls them a Minion. After a close vote it usually backs their claim.
- **After a teammate hangs, it covers for them or gives them up** (Nov 18). Giving them up makes it look honest.
- **It never frames someone the town saw proven good** (Dec 11).
- **It may name the Revenant** as often as any other Minion (Michael declined a lean against it, Dec 21).

---

# Part 2. How it works today

## Making the reading

**Working gift.** The hanged person's role. If they were Marked, they register as evil 65% of the time, 80% when leaning evil and 50% when leaning good. The role shown is then:
- **leaning evil,** a Minion's that's really in play;
- **otherwise,** any Minion's or Demon's on the script.

**Broken gift.**

| The hanged person was | Leaning evil, and about half the time otherwise | The rest of the time |
|---|---|---|
| Good | A Minion's role: never the Revenant, and not the Changeling from day 3 | Any other good role, or the Revenant |
| Evil | The good role they claimed, or were going to | Another Minion's role, or the Demon's |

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
| A good person | A Minion from the script, at random, with a chance that rises with how sure the vote was: at middling confidence, about 15% after a bare majority and 90% after a unanimous one. Otherwise the role they claimed. If they claimed none, a good role at random |
| A teammate | Their real role, or the one they claimed. Which it leans towards depends on who's bluffing, and it takes the other 35% of the time |
| A Martyr who died for someone | The Martyr, always |

- **A Demon or Scion** leans towards giving a teammate up on its first such reading, and towards covering after that. **A Minion** leans towards covering, unless it's badly exposed.
- **If the lie would hurt evil,** and it notices, it can name another good role instead.

**Faking a dead Gravedigger.** An evil Medium can invent its last reading. It calls a hanged good person a Minion, and a hanged teammate whatever they claimed.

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
| `Evil.BLUFF_BLEND_PROB` | 0.35 | How often a bluffer takes its less favoured choice |
| `Evil.KILL_INFO_CLAIM` | 3.0 | What a claim is worth to the Demon |

**Tests:** `test_gravedigger_bluff`, `test_gravedigger_lean`, `test_storyteller_batch1`, `test_proven_good_never_evil`, `test_execution_aftermath`, `test_bluff_blend`.

---

# Part 3. Where they differ

**Questions for Michael:**

1. **Should it ever say "the Demon" when that can't be true?** If the Demon hangs, the game ends unless a Scion takes over, and that needs five or more alive before the hanging. But a Marked person, or an evil one read by a broken gift,
   can read as "the Demon" with no Scion on the script. The game is still going, so everyone can see the reading is wrong. It can happen on Lesser Evils, a player's first script, which has the Marked and the
   Poisoner but no Scion. *I'd only allow "the Demon" where a Scion could have risen.*

2. **Should a broken reading follow what the town already suspects?** Your notes for the Storyteller say so: if an Archivist named the hanged person as a possible Poisoner, say Poisoner. Today it picks among the plausible
   Minions at random. *I'd use the Minion a reading has already tied to them, and otherwise pick as today. A bluffing Gravedigger should do the same.*

3. **Should the random half have a purpose, as you decided for the Monitor?** For a hanged good person it's any other good role today. *I'd name a gift that a living good person claims, so that person looks like a liar, preferring
   someone already suspected. With no such claim, a Minion as above. For a hanged evil person I'd leave it: naming the wrong Minion already hides which one is left.*

4. **Should evil's bluff avoid roles that give it away?** It can call someone the Changeling late in a game with no odd night sightings, which a broken reading avoids from day 3. And for a hanged person who claimed nothing, it guesses a good role
   at random, which may be one a living person claims. *I'd use your new Changeling rule for the Monitor here too, and guess only gifts nobody has claimed.*
