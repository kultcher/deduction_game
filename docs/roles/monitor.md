# Monitor

**Status:** draft for Michael (Dec 28, 2026). Not checked by the leads yet. Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated. How people should *read* a Monitor was never written up, so the sections marked
  *(proposed)* are mine.
- **Part 2 is how it works today,** read from the code at `82014a2e` (Dec 28). I read the code; I didn't run any games.
- **Part 3 is where the two differ,** with my questions.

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

- **It never gives what really passed** (Dec 7).
- **Leaning evil** (Dec 7):
  - if someone passed, they read as a Minion;
  - if nobody did, it reads a made-up Poisoner or Changeling, to confuse the town about its Minion.

What the Storyteller chooses, and why, is in [storyteller.md](../design/storyteller.md#monitor).

## Evil's side

- **A bluffer keeps its cover.** If it knows someone claims to be the Lamplighter, it says a Lamplighter passed, because a real Monitor would have learned of one. It doesn't when evil is framing that person,
  since "nobody" then catches them out (Dec 27).
- **It never claims a sighting from its window,** since a real Monitor has none.

---

# Part 2. How it works today

## Making the reading

**Working gift.** It looks at everyone who crossed the block that night, a person killed later that night included.
- **Several passed:** the Storyteller picks one. Leaning evil it prefers a good walker, leaning good an evil one, and otherwise any of them.
- **A Marked soul** registers as evil 65% of the time, 80% when leaning evil and 50% when leaning good. Which evil role it shows is a random one from the script.

**Broken gift.**

| | Leaning evil, and about half the time otherwise | The rest of the time |
|---|---|---|
| Someone passed | A Minion's role, not the real one | "Nobody", or any other role on the script |
| Nobody passed | A Poisoner or Changeling, if the script has one; otherwise another Minion | Any other role on the script |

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
| 1 | It really saw someone on its street that night | The gift that person claims. If it knows none, the frame's (if the frame lives there), or else a random role |
| 2 | The frame lives on its street (60% of the time) | The frame's claimed gift if they walk, otherwise an evil role |
| 3 | It knows of a claimed Lamplighter | A Lamplighter passed |
| 4 | A teammate needs covering (40% of the time) | Nobody passed |
| 5 | Otherwise | Half the time nobody, half the time a random role |

- **It never names** a Monitor, the claimed gift of someone who died before that day, a teammate's bluff, or the real role of an evil teammate living on its street.
- **A random role** can be any evil one, any gift that walks, or the claimed gift of someone it knows was out. It sometimes repeats a role it named before.

## The values

`sim/tuning.gd` is the source of truth. The percentages in the bluff table are written into the code.

| Constant | Value | What it does |
|---|---|---|
| `Storyteller.MISTAKEN_PLAUSIBLE_SHARE` | 0.5 | How often a broken reading helps evil when the lean doesn't decide |
| `Roles.MONITOR_BROKEN_WALKED_CHANCE` | 0.6 | How often the judge expects a false Monitor to name a role rather than say "nobody" |
| `Evil.KILL_CLAIM_BY_ROLE` | 2.0 | What a claim is worth to the Demon |

**Tests:** `test_monitor_rework`, `test_monitor_nobody_contest`, `test_storyteller_batch3`, `test_spoken_reason`, `test_kill_score_roles`.

---

# Part 3. Where they differ

**Questions for Michael:**

1. **Should a broken Monitor be able to say something it could tell is wrong, or something true?** Two slips, as I read the code:
   - It can learn that "a Monitor" passed. It is the Monitor, so it knows at once that its gift was turned.
   - When several people passed, only one of them is ruled out. It can name another who really did pass, though a broken reading should never be the truth.

   *I'd fix both.*

2. **When an evil person passed a broken Monitor, should it name the gift they're bluffing?** Your notes for the Storyteller suggest it: the reading then backs their story. Today it names a Minion whoever passed, so it can
   tell the town a Minion is about when one really is. *I'd name the bluff when the walker is evil and bluffing a gift that walks, and keep the Minion for good walkers.*

3. **With several walkers, should the Storyteller favour a gift that normally stays home?** Your notes say to, so that the town can later check why that person was out. Today only their side matters. *I'd use it to break ties: the
   lean still picks the side, then an unexpected gift comes first.*

4. **Should evil's bluff have a reason every time?** Two gaps:
   - **Cover.** It accounts for a claimed Lamplighter, but not for a neighbour who claims another gift that walks. "Nobody walked" clashes with them just as surely, a teammate's bluff included.
   - **Random roles.** When nothing else fits, the role is drawn at random. That can name a Minion who really is in play, which helps the town.

   *I'd treat any claimed walker on its street like the Lamplighter, teammates included. Otherwise it would say "nobody", or name a Minion that isn't in play.*
