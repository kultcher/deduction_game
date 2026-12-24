# Confessor

**Status:** first draft, for Michael's comments (Dec 23, 2026). Lantern has checked the judge's lines, and Beadle
evil's side.
Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated. How people should *read* it was never written up for
  the Confessor, so those sections are **my proposal**, following the Seer and the Dowser.
- **Part 2 is how it works today,** read from the code at `30534c57` (Dec 23).
- **Part 3 is where the two differ.** Nothing there has been settled in either direction unless it says so.

The rules every role shares are in [general_rules.md](general_rules.md). The rework behind this gift is in
[confessor_rework.md](../archive/design/confessor_rework.md).

| | |
|---|---|
| **Side and kind** | Good; information, by night |
| **In game** | "Each night, summons one living person to confess at their workplace or one of their haunts, and learns whether their spirit is good. The summoned remembers nothing and believes they stayed home. Evil souls leave the Confessor no memory of who came, only of where." |
| **Walks at night** | Yes, every night from the first |
| **Code** | `sim/roles/confessor.gd` (the gift), `sim/confessor_excuse.gd` ("perhaps the Confessor called me"); the judge's side in `Solver.confessor_*` (`workshop/solver.gd`) |
| **On a script** | Not on the default one, so it only turns up on other scripts. |

---

# Part 1. How it should work

*Michael, Nov 28, unless another date is given.*

## The reading

Each night from the first, the Confessor summons one person. The two meet at the person's **workplace or one of their two
haunts, a third of the time each**.

- **If they're good,** the Confessor learns that.
- **If they're evil,** it forgets who came. It still knows *where* it heard the confession.
- **A Marked good person** can be forgotten too.
- **The person summoned remembers nothing.** They go in a trance, believe they stayed home, and honestly say so. This is what
  lets evil bluff the gift: otherwise anyone named could confirm or deny it.
- **Someone who walks anyway goes to the summons first,** then carries on with their usual walk. That includes evil on its
  night's work, and it's true of true walkers too (Dec 23).

**A summons costs the town something.** An innocent person is seen out and honestly denies it. Only the Confessor can
explain that, which gives a hidden Confessor a reason to come forward.

## Reading "I heard A's confession, and A is good" *(proposed)*

- A is good, and was out that night at the place named, whatever A says.
- Or the Confessor was poisoned or is Delusional, and A is *evil*. A broken Confessor never remembers a good person.
- Or the Confessor is an evil bluffer, vouching for a teammate, or for someone the town trusts so that it blends in.

A Marked person doesn't spoil this one: being remembered at all means they didn't register as evil.

## Reading "I can't remember who came" *(proposed)*

- Someone evil was summoned to that place.
- Or a Marked good person was, and registered as evil.
- Or the Confessor was poisoned or is Delusional, and the person was good.
- Or the Confessor is an evil bluffer, pointing at a place its target uses.

It points at the people who work at that place or are often there. By itself it's mild. It gets stronger with a sighting of
one of them out near there that night.

## How a person named reads it *(proposed)*

**A, good, named as good:** the reading is right about A, so the Confessor's gift was working, or they're a bluffer blending in.
A remembers being home, but nobody remembers a summons, so A doesn't take "you were out" for a lie. A should trust the
Confessor more.

**A, good, tied to the place in a "can't remember":**
1. Someone else who uses that place is evil.
2. One of them is Marked.
3. The Confessor is poisoned or Delusional, and it may have been A who came.
4. The Confessor is an evil bluffer.

## "Perhaps the Confessor called me"

Anyone seen out can say it, if a Confessor is on the script (Nov 22). For a good person who's sure they were home, it's an
honest guess. For evil, it's a lie that hides its night's work. The real Confessor can confirm or deny it.

## Choosing whom to summon

- **In the moment.** The Confessor doesn't know whom it will summon until it happens, so it can't announce a plan, and the
  player can't ask it to call someone.
- **Never the same person two nights running.** Later is fine.

## Hiding and revealing

- **It holds back early,** and more than it first did (Nov 29).
- **It comes forward for someone it called** when they're in real danger, more readily as the days pass (Nov 29).

## With other readings *(proposed)*

| Together | Suggests |
|---|---|
| "A is good", and someone saw A out near that place that night | **Moderately:** the Confessor is real. But a Minion could be covering for its Demon's walk. |
| "A is good", and a neighbour watched A stay in that night | **Strongly:** the Confessor is lying. |
| "Can't remember" at a place, and one person who uses it was seen out near there | **Moderately:** they're evil or Marked, if they deny being out. |
| Two "can't remember" readings whose places share one person | **Moderately:** that person is evil or Marked. |
| "A is good", and an evil reading on A | One of the two is broken or lying, or A is Marked and only registered once. |

## When it's poisoned or Delusional

**It's turned round** (Dec 7: "basically invert the readings"): a good person is forgotten, and an evil one may be remembered
as good. It's only ever wrong about their *goodness*, never about whom it met or where (Dec 21).

It never clears evil's Demon frame (Dec 12). It can't: a broken Confessor forgets every good person.

What the Storyteller chooses, and why, is in [storyteller.md](../design/storyteller.md#confessor).

## Evil's side

- **A Minion bluffer leans toward vouching for its Demon** (Nov 18), **but blends in some of the time** (Dec 24), so its first
  name doesn't give the Demon away. A Demon or Scion leans the other way, toward vouching for a good person the town already
  trusts (Nov 18).
- **No evil bluff clears the Demon frame** (Dec 12).
- **Evil can keep a Confessor poisoned** instead of killing it (Dec 23).

---

# Part 2. How it works today

## Making the reading

Each night from the first, before the Demon's kill lands:

1. **Whom:** a random living person it hasn't called yet. Once it has called everyone, it's anyone but last night's. Suspicion
   plays no part.
2. **Where:** their workplace a third of the time, otherwise one of their two haunts, evenly.
3. **Both walk there,** and either can be seen on the way. The person summoned sees nobody, unless they were out on their own
   errand as well. The Confessor doesn't also report seeing the person it called (Dec 23; #1307).
4. **A Marked soul** is forgotten 65% of the time, 80% when the Storyteller leans evil, 50% when it leans good.

**If the gift is broken:**

| Who was called | Leaning evil | Otherwise |
|---|---|---|
| Someone good | Forgotten | Forgotten |
| Someone evil who has claimed a role | Remembered as good | Remembered as good 60% of the time |
| Someone evil who hasn't claimed one | Remembered as good | Forgotten, which is what a working gift would say |

Poison that lands that night breaks that night's reading.

## Claiming the gift

The same shared timing as the [Seer](seer.md#claiming-the-gift). With middling traits and no pressure, the chance it
claims is about 5% at the day 1 meeting, 35% on day 2 and 86% on day 3. Its first reading comes on the first night, so
it has nothing to tell on day 1.

**Coming forward for someone it called.** This happens when the accused says "perhaps the Confessor called me" and a hidden
Confessor did call them. It weighs how much danger they're in against its usual reluctance, the Demon's attention, and an
extra early cost of its own.

| Day | How often it came forward (40 test deals each) |
|---|---|
| 2 | A Minion bluffer leans toward vouching for its Demon, but blends in some of the time (Dec 24). | Decided, not built yet. Its first made-up reading always clears the Demon, and its next always clears another teammate if there is one, unless it holds the reading back. Suggested rate: the existing `BLUFF_BLEND_PROB`, about one time in three. | Beadle |
| 2, with someone else firmly on the block | 1 |
| 3 | 37 |
| 4 | 40 |

*Measured Nov 29.* A hidden Confessor never comes forward only to say it *didn't* call someone. Once it has claimed in public,
it always answers, one of four ways: "I called them", "it was someone else", "someone came there, but I can't say
who", or "whoever came to me came somewhere else".

## How others take it

- **"A is good"** says A isn't evil, and puts A out at that place that night.
- **"Can't remember"** counts against people by how strongly each is tied to the place. A workplace or a haunt the listener
  knows counts in full. If the listener doesn't know someone's haunts, a little of the doubt falls on them too.
- **It's weighed together with that night's sightings** (Dec 23; #1320). Real Confessors are suspected less for it: about 33%
  likely to be evil, down from 40%, across 16 ten-person games.
- **A broken gift only gets the soul wrong.** The judge doubts that the meeting happened only if the Confessor is evil. So a
  poisoned "A is good" still puts A out that night.
- **Trust doesn't change it.** Whom the Confessor called, and where, counts in full however little the listener trusts them.
- **A summons explains a sighting,** for good and evil alike. How well depends on how many of the living haven't claimed
  another gift; once everyone has, it explains nothing (Dec 21; #1238). If someone has claimed the Confessor, or told of a
  reading, and was alive that night, it counts at the full chance that the script dealt one.
- **A Confessor who names you isn't lying about you,** even if you're sure you were home (Dec 23; #1307).
- **An evil Confessor can be caught** by a neighbour who watched the person it named stay in (Dec 23; #1337).
- **A reading thought broken** [counts as saying nothing](general_rules.md#how-far-people-trust-what-they-learn). The judge
  assumes a Marked soul registers 65% of the time.
- **Hinting at its gift,** a Confessor speaks of reading people, or of a searching gift.
- **The case board doesn't fill in a haunt** from a reading. The place is in the reading's text for a sharp player to note.

## Evil and the Confessor

**Killing it.** A claim is worth 4.0 to the Demon, the same as a Seer's: 3.0 for an information gift and 1.0 for one that can
identify evil.

**Sparing it.** Evil prefers someone who has claimed a gift that walks as its Demon frame, which includes a Confessor, and the
Demon avoids killing its frame.

**Poisoning it.** The same 4.0 applies, plus some luck.

**Taking it for Delusional, or keeping it poisoned.** Evil does neither. It doesn't check a Confessor's readings against what
it knows.

**Bluffing it** (`generate_bluff_reading`). It takes the first of these that fits, and names each person only once:

| Who is bluffing | What it says |
|---|---|
| A Minion | Its Demon is good |
| The Demon or a Scion | 65% of the time, the good person the town trusts most is good |
| Anyone | A teammate is good |
| Anyone | Half the time, it can't remember. Otherwise a random good person is good, but never whoever evil is framing. |

- **The place** is one of the named person's own. For "can't remember", it's one of the places used by whoever evil is
  framing.
- **It answers "perhaps the Confessor called me" too,** once it has claimed in public. It confirms a teammate. It denies anyone
  else, by naming whoever its made-up reading names that night, or by saying whoever came went somewhere else.
- **It has a cover for its own walks:** asked about a night it was out, it can say it was hearing a confession.
- **Then it checks itself,** as a Seer bluffer does, and can hold a reading back.
- **An evil Lamplighter** may shape its count to back a teammate bluffing the Confessor.

**Using the excuse.** An evil person seen out on its night's work may say it was home and blame a summons, if the sighting was
on the block of its own workplace or haunts. It doesn't if everyone who claimed the Confessor had died before that night.
- **At a nomination,** it does so only if nothing else in its defence covers the walk and it has given no other account of
  that night. Blaming a Changeling comes first, where that fits. Someone bluffing the Confessor doesn't use the excuse.
- **Confronted with the sighting,** it picks evenly among the answers that fit: the witness is lying, a Changeling wore its
  face, or the Confessor called it.

**Faking a dead Confessor.** An evil Medium can invent a late Confessor's reading. If the Demon has been named, 60% of the time
it clears the Demon. Otherwise it "couldn't remember", at a place used by whoever evil is framing.

## The values

`sim/tuning.gd` is the source of truth. These are as of `30534c57`. The 60% for a broken reading, the bluffer's 50% and the
Medium's 60% are written into the code, not in `tuning.gd`.

| Constant | Value | What it does |
|---|---|---|
| `Roles.CONFESSOR_SUMMON_WORKPLACE` | 1/3 | How often they meet at the workplace |
| `Roles.CONFESSOR.early_vouch_cost` | 0.6 | How much a hidden Confessor holds back: in full to day 2, half on day 3 |
| `Setup.MARKED_CHECK_CHANCE` | 0.65 | A Marked soul registering, for the judge and under a neutral lean |
| `Storyteller.MARKED_CHECK_EVIL`, `MARKED_CHECK_GOOD` | 0.8, 0.5 | The same when the Storyteller leans |
| `Evil.BLUFF_BLEND_PROB` | 0.35 | How often a Demon or Scion bluffer skips vouching for a trusted good person |
| `Evil.KILL_INFO_CLAIM`, `KILL_IDENTIFIER_BONUS` | 3.0, 1.0 | What its claim is worth to the Demon and Poisoner |

**Tests:** `test_confessor_rework`, `test_confessor_summons`, `test_confessor_excuse`.

---

# Part 3. Where they differ

| | Should | Does today | Who |
|---|---|---|---|
| 1 | Evil can keep a Confessor poisoned (Dec 23). | Decided, not built yet. Evil can tell from some readings only. A good person named good shows the gift works. A teammate named good shows it's broken. "Can't remember" is only a hint: if no teammate uses that place, the person was good, so the gift is broken or they're Marked. If a teammate does, it tells evil nothing. | Beadle |
| 2 | A Minion bluffer *tries* to vouch for its Demon (Nov 18). | Its first made-up reading always clears the Demon, and its next always clears another teammate if there is one, unless it holds the reading back. A player who learns this can treat a doubtful Confessor's first name as the Demon. **I'd let a Minion blend in some of the time,** as the Demon and the Scion do. | Michael |
| 3 | Not ruled | When the Storyteller isn't leaning evil, a broken Confessor always "forgets" an evil person who hasn't claimed a role, so its reading is right. I'd use the same 60% whether they've claimed or not. | Michael |
| 4 | Not ruled | It summons at random among the people it hasn't called. A Seer goes for the people it most suspects. I'd leave this: a summons isn't really the Confessor's choice, and it keeps a strong gift in check. | Michael |
| 5 | A bluffer keeps to its own story | It confirms a teammate's excuse without checking its own reading for that night. So it can say it heard Odette's confession, then that it called Merrin the same night. | Beadle, fixing |
| 6 | The same | With a "can't remember" reading, it says whoever came went somewhere else, even when its reading names that very place. A real Confessor would say someone did come there. | Beadle, fixing |
