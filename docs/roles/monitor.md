# Monitor

**Status:** Michael's comments are in (Dec 28, 2026). Not checked by the leads yet. Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated. How people should *read* a Monitor was never written up, so the sections marked
  *(proposed)* are mine.
- **Part 2 is how it works today,** read from the code at `82014a2e` (Dec 28). I read the code; I didn't run any games.
- **Part 3 is where the two differ.**

The rules every role shares are in [general_rules.md](general_rules.md).

| | |
|---|---|
| **Side and kind** | Good; information, every night from the second |
| **In game** | "Each night (not the night before you arrived), learns the role of one person who walked abroad on their home block, or that no one walked by their house. Never receives window night sightings." |
| **Walks at night** | No |
| **Code** | `sim/roles/monitor.gd` (the gift, the broken reading and evil's bluff); the judge's side in `MonitorScoreWorld` (`workshop/cs/LiveActivity.cs`) |
| **On a script** | Neither the default one nor Lesser Evils; only on scripts a player builds |

---

# Part 1. How it should work

## The reading

Each night it learns one of two things about its own street:
- **"A Warden was abroad on Chapel Hill":** the role of one person who passed that night. It doesn't learn who, or how many others passed.
- **"No one walked by my house":** nobody else's route crossed the street.

What counts as passing:
- **When several pass,** the Storyteller picks the side its lean favours, then prefers a gift that normally stays home, so the town can later check why that person was out (Dec 28).
- **Anyone who left home and crossed the block,** including a neighbour setting out from their own door.
- **Not the Monitor itself.**
- **The true role, not the face.** A Changeling reads as a Changeling, whoever it looks like. A Marked soul may read as an evil role.
- **It isn't a sighting.** A Vindictus's dark night doesn't spoil it (Dec 24), and in return the Monitor sees nothing from its own window.
- **It doesn't count for the [Coroner](coroner.md),** because it goes by a place, not a person (Dec 25).

## Reading "a Warden was abroad on my street" *(proposed)*

**A gift that walks:** it backs whoever claims that gift, if their round could have crossed the street. If nobody claims it, someone is keeping a gift to themselves.

**A gift that stays home, such as an Archivist:** somebody had another reason to be out, such as an Unrequited's visit or a Confessor's call. It looks odd at first, and backs the Archivist who explains it.

**An evil role:**
- that role is in play, and its holder crossed the street that night;
- or a Marked soul passed and registered as evil;
- or the Monitor was poisoned that night, is Delusional, or is an evil bluffer.

**It names nobody.** Who it was comes from sightings, from who lives on that street, and from who admits to being out.

## Reading "no one walked by my house" *(proposed)*

- **Everyone living on the street stayed in.** It clears them of any killing that night that needed a walk.
- **Anyone who claims they crossed it is wrong or lying.** A Lamplighter crosses every block every night, so the two can't both be right.
- **Or the Monitor is broken or lying.**

## How a person reads it who was out that night *(proposed)*

**A, good, crossed the street:**
- "Nobody" is false, and A knows it. A may have to admit to being out to say so.
- A's own role fits, and A has good reason to believe the Monitor.
- Another role tells A that someone else passed too, or that the reading is wrong.

## Choosing where to look

It doesn't. It always reads its own block, and the player can't ask it to change.

## Hiding and revealing *(proposed)*

**When it reveals (Michael, Dec 29):** Day 2, when it has its first reading. See [reveal_timing.md](../design/reveal_timing.md). Not built.

- **It holds back early,** like the Seer, but has less to fear. The Demon values killing it a little less, since "it doesn't name people" (Dec 26).
- **An evil role is worth speaking up for.** It tells the town which Minion or Demon it faces.
- **It should give the night and the street,** and every night's reading, quiet ones included.

## With other readings *(proposed)*

*The strengths are my guesses, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| The role it names, and someone claiming that role who was seen on that street | **Strongly:** the claim is true. |
| An evil role, and only one person seen or admitting to be out there | **Strongly:** that person is evil, or Marked. |
| The same evil role on several nights | **Moderately:** the role is in play. A Marked walker would give a different one most nights. |
| "Nobody", and a sighting of someone on that street | **Strongly:** one of the two is wrong or lying. |
| "Nobody", and a Lamplighter's claim | **Strongly:** one of the two is lying, or the Monitor is broken. |

## When it's poisoned or Delusional

- **It never gives what really passed** (Dec 7), nor the role of anyone else who passed, and never says "a Monitor" (Dec 28).
- **If an evil person passed who is bluffing a gift that walks,** it names that gift, which backs their story (Dec 28).
- **Leaning evil** (Dec 7):
  - if someone good passed, they read as a Minion;
  - if nobody did, it reads a made-up Poisoner or Changeling, to confuse the town about its Minion.

- **Every false reading has a purpose,** not only being wrong (Dec 28):
  - **When it names a Minion,** it's one that fits the night, by the same rules as evil's bluff below *(small call, Vicar)*.
  - **Otherwise it casts doubt on a good person,** in one of two ways, in place of a random role:
    - it says "nobody" when a good person whose gift walks did pass, so they look like a liar;
    - it names a good person's walking gift on a night they were elsewhere, so their account of the night looks wrong.
  - **Leaning evil, it may use these two as well,** where they serve evil better than a Minion: probably only if the good person is already suspected.
  - **If neither fits,** it names a Minion *(small call, Vicar)*.
  - **It doesn't name a claimed gift that stays home** to make its holder look out. Only an Unrequited would explain that, so the story soon falls apart and shows the Monitor is broken or lying.

What the Storyteller chooses, and why, is in [storyteller.md](../design/storyteller.md#monitor).

## Where it lives

**The deal leans heavily against a Demon that walks living on the Monitor's street** (Dec 28), since the Monitor could then read it leaving home. A Minion that walks is fine there. It's a lean, not a rule, so living
beside a Monitor never quite clears anyone.

## Evil's side

- **A bluffer keeps its cover.** If it knows someone claims to be the Lamplighter, it says a Lamplighter passed, because a real Monitor would have learned of one. It doesn't when evil is framing that person,
  since "nobody" then catches them out (Dec 27).
- **The same goes for anyone who claims a gift that walks and would have crossed its street,** teammates included (Dec 28).
- **A teammate's agreed bluff counts before it's claimed,** once the two have talked (Michael, Dec 30: "Go with option A on Monitor"). In playtest 97629 Constance said nobody had walked by, the night before Desmond claimed to be the Lamplighter, and the clash did more than anything to turn the town on Desmond.
  A pair who never talked can still clash.
- **Every reading has a reason.** With nobody to account for or to frame, it says "nobody", or names a Minion that isn't in play and fits the night (Dec 28):
  - **The Maniac** only if that night's kill was on its street.
  - **The Changeling** rarely, because it gives framed people a way to explain away sightings. After day 2, only if there have already been unexpected night sightings.
  - **A Minion that stays home,** such as the Revenant, only with a very small chance, and only when a Confessor (or a later gift that calls people out) could be in play. A real Monitor sometimes gets that reading.
- **It never claims a sighting from its window,** since a real Monitor has none.

---

# Part 2. How it works today

## Making the reading

**Working gift.** It looks at everyone who crossed the block that night, a person killed later that night included.
- **Several passed:** the Storyteller picks one. Leaning evil it prefers a good walker, leaning good an evil one, and otherwise any of them. On that person's side, someone who normally stays home then comes first. A Demon that walks isn't one; a Hexer is.
- **A Marked soul** registers as evil 65% of the time, 80% when leaning evil and 50% when leaning good. Which evil role it shows is a random one from the script.

**Broken gift.** It never says "a Monitor", nor the role of anyone who passed, nor what a Marked soul would have read as.

- **If someone evil passed who is bluffing a gift that walks,** it names that gift, whatever the lean.
- **Otherwise,** leaning evil and about half the time without a lean, it takes one of these, and the rest of the time only the second kind:
  - **a Minion that fits the night,** by the same rules as evil's bluff below: on the script, not in play, and not ruled out before the town by a Gainsayer;
  - **doubt on a good person whose gift walks:** "nobody" if they passed, or their gift if they were elsewhere. In the first group, only on one of the three people the town suspects most. Never on someone the town has seen
    proven good.
- **If only one kind is there,** it takes that. If neither is, it says "nobody" when someone passed, and otherwise names a role that walks.

## Where it lives

The deal weighs eight seatings of the town. One with a walking Demon on the Monitor's street loses 5 of its 10 points (Michael, Dec 29), so it's rarely picked: about 1 town in 38, where chance alone would give 1 in 6. A Demon that kills by day can live there.

## Claiming the gift

The same shared timing as the [Seer](seer.md#claiming-the-gift): with middling traits and no pressure, about 5% at the day 1 meeting, 35% on day 2 and 86% on day 3. It claims at once if someone
else claims to be the Monitor.

The hints it can give are "a night-sight gift" and "a gift of true callings".

## How others take it

- **A named role** is weighed by who was likely to cross that street, and which of them could hold the role. Someone who hasn't claimed a gift shares the unclaimed roles evenly.
- **More walkers weaken it,** since it could have named any of them.
- **"Nobody"** rules out every route across the block, and tells against anyone who says they walked there.
- **From an evil Monitor, neither says anything** (Dec 4 for "nobody"). It's also doubted by the chance the Monitor was poisoned or is Delusional (Dec 21).
- **A person who walked past themselves** can object aloud to "nobody". A claimed Lamplighter says so outright.

## Evil and the Monitor

**Killing and poisoning it.** A claim is worth 2.0, down from 3.0 (#1499, Dec 26).

**Bluffing it.** The bluffer takes the first of these that fits. The frame is whoever evil most wants blamed.

| | When | What it says |
|---|---|---|
| 1 | It really saw someone on its street that night | The gift that person claims. If it knows none: the frame's (if the frame lives there), one that would have passed (row 3), or a Minion that fits |
| 2 | The frame lives on its street (60% of the time) | The frame's claimed gift if they walk. Otherwise the Demon, for the Demon frame on a night it walked to a kill; or a Minion that fits |
| 3 | Someone claims a gift that walks and would have crossed its street, a teammate who has claimed it before the town included, and one it has talked with who is set to bluff it (Dec 30) | That gift. Not for anyone evil frames |
| 4 | A teammate needs covering (40% of the time) | Nobody passed |
| 5 | Otherwise | Half the time nobody, half the time a Minion that fits. Always nobody if none does |

- **Who would have crossed:** a Lamplighter always; anyone else whose gift walks, if they live on the street; a Medium, once the Demon has killed; and a teammate whose own made-up report puts them there.
- **A Minion that fits** is on the script, isn't in play, and hasn't been ruled out before the town by a Gainsayer (`sim/false_minion.gd`):
  - the Poisoner, any night;
  - the Maniac, only if that night's kill was on that street;
  - the Changeling, 1 time in 5, and after day 2 only if the town has heard of someone out at night who hasn't claimed a gift that walks;
  - one that stays home, 1 time in 20, and only with a Confessor on the script who isn't known to be dead.
  - None, on a night evil believes the Sexton's bell kept Minions in.
- **It never names** a Monitor, the claimed gift of someone who died before that day, the unclaimed bluff of a teammate it hasn't talked with, or the real role of an evil teammate living on its street.
- It sometimes repeats a Minion it named before, while that one still fits.

## The values

`sim/tuning.gd` is the source of truth. The percentages in the bluff table are written into the code.

| Constant | Value | What it does |
|---|---|---|
| `Storyteller.MISTAKEN_PLAUSIBLE_SHARE` | 0.5 | How often a broken reading helps evil when the lean doesn't decide |
| `Roles.MONITOR_BROKEN_WALKED_CHANCE` | 0.6 | How often the judge expects a false Monitor to name a role rather than say "nobody" |
| `Evil.FALSE_CHANGELING_CHANCE` | 0.2 | How often evil's bluff may name the Changeling at all |
| `Evil.FALSE_HOMEBODY_CHANCE` | 0.05 | The same for a Minion that stays home |
| `Storyteller.DEMON_BY_MONITOR` | -5.0 | How heavily the deal leans against a walking Demon on its street |
| `Evil.KILL_CLAIM_BY_ROLE` | 2.0 | What a claim is worth to the Demon |

**Tests:** `test_monitor_broken`, `test_false_minion`, `test_monitor_rework`, `test_monitor_nobody_contest`, `test_storyteller_batch3`, `test_spoken_reason`, `test_kill_score_roles`.

---

# Part 3. Where they differ

*Nowhere now. Michael agreed with all four of the draft's suggestions on Dec 28, and added rules for the broken reading, evil's bluff and the deal. All seven are built (Dec 29; Part 2 describes them). The rule for a teammate's unclaimed bluff followed on Dec 30.*
