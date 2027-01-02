# Sexton

**Status:** Michael's comments are in (Dec 31, 2026). Not checked by the leads yet. Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated. How people should *read* a Sexton was only partly written up, so the sections marked *(proposed)* are mine.
- **Part 2 is how it works today,** read from the code (Dec 31), with figures from 32 test games.
- **Part 3 is where the two differ.**

The rules every role shares are in [general_rules.md](general_rules.md).

| | |
|---|---|
| **Side and kind** | Good; protection, once per case |
| **In game** | "Once per case (not Night 0), at the start of a night, may choose to use their ability. If they do, they walk every block that night. Minions lose all abilities until the next night." |
| **Walks at night** | Only on the night it tolls, through every block |
| **Code** | `sim/roles/sexton.gd` (the toll, telling of it, and evil's bluff); `World.is_minion_suppressed` in `sim/world_base.gd` |
| **On a script** | On the default one, not on Lesser Evils |

---

# Part 1. How it should work

## The bell

**Once per case, from the first night after you arrive, it tolls at the start of the night.** Minions' gifts stop for that night and all the next day, hanging included:

| Minion | What the bell stops |
|---|---|
| **Poisoner** | Nobody is poisoned that night |
| **Changeling** | It walks with its own face |
| **Revenant** | Hanged the next day, it leaves no curse. Someone it has already turned stays evil: only finding the totem frees them (Michael, Jan 1) |
| **Scion** | If the Demon hangs the next day, no Scion rises and the case is won |
| **Maniac** | It doesn't hunt, so the Demon does |

- **It doesn't stop a Demon,** the Vindictus's hiding included.
- **Nobody hears it.** Neither the town nor evil knows, unless the Sexton says so.
- **The Sexton never knows whether it worked** (Nov 21, Dec 7).

## Choosing the night

**It saves the bell for when it matters** (Michael, Dec 31). It leans towards two moments:
- **the night before a likely hanging,** when the town has settled on someone and a Scion or Revenant could be about;
- **a night when somebody it trusts has a reading worth keeping clean,** and there could be a Poisoner.

It still feels some hurry, since the Demon may kill it first. A dull one rings as now.

## Reading "I tolled the bell on the second night" *(proposed)*

If you believe it:
- **Readings from that night weren't poisoned.** A wrong one comes from a Delusion, a Marked soul, a Red Herring or a lie.
- **A face seen that night was its owner's,** not a Changeling's.
- **It explains why the Sexton was out,** on any block, that night and no other.

If something happened that the bell should have stopped, such as a curse the next day, the Sexton is lying or its gift was broken.

## A Sexton that never tolls

**The town grows doubtful of it** (Nov 30). A real one usually tolls within a few nights.

## Hiding and revealing

**When it reveals (Michael, Dec 29):** Once it has walked. It doesn't volunteer the gift before then. See [reveal_timing.md](../design/reveal_timing.md). Not built.

- **It keeps the toll quiet while the bell holds.** Asked where it was, it won't say, but it never lies.
- **It can confide in one person it trusts while the bell holds** (Michael, Dec 31), when a hanging that matters is coming that day, so the bell can be used. It doesn't tell the whole town, since evil would hear.
- **From the morning after that it's open about it.** Pressed hard, it tells early.

## With other readings *(proposed)*

*The strengths are my guesses, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| A toll, and a reading from that night that's proven wrong | **Moderately:** its teller is Delusional or lying. |
| A toll, and a curse or a Scion rising the next day | **Strongly:** the Sexton is lying or broken. |
| A toll, and somebody seen in two places that night | **Strongly:** someone is lying, since no Changeling wore a face. |
| A toll, and a sighting of the Sexton that night | **Moderately:** the Sexton is telling the truth. |
| A toll, and a sighting of the Sexton on another night | **Moderately:** against it, unless it has another reason to be out. |

## When it's poisoned or Delusional

**It tolls and walks for nothing,** and tells of it in good faith (Dec 7). The Storyteller has nothing to choose. The town may trust readings it shouldn't.

## Evil's side

- **An evil Sexton fakes a toll** (Nov 30), told in the same words and at the same time as a real one.
- **The fake toll does a job** (Michael, Dec 31): a night when it was seen out, so that the toll explains the walk, or one when its Poisoner struck, so that the town trusts the poisoned reading. It keeps to nights a real Sexton might choose.
- **The fake toll stays consistent.** It settles once anyone has heard of it, never falls on a night the bluffer told the town it was home (one nobody has heard of is dropped), and is prepared at once when evil takes the Sexton in place of another gift. A real Sexton turned evil after ringing keeps its real toll and fakes no second.
- **Evil goes by what it's told.** Once it has heard of a toll, it believes its Minions' gifts were stopped.
- **It's little reason to kill,** and less once the bell has rung.

---

# Part 2. How it works today

## Choosing the night

**A dull one,** and any on a script with no Scion, Revenant or Poisoner, goes by three things each night:
- **a hanging that day** makes it much likelier;
- **each death** makes it a little likelier;
- **four or fewer alive** makes it much likelier.

On the first night, with nobody dead, that's about 3 in 10. After a first hanging it's about 3 in 4.

**A sharp one waits for a night that matters** (built Jan 1, 2027). It rarely rings with no reason to. Each death still hurries it, and so does a small town. What moves it:
- **somebody the town has been talking against, whom it suspects too,** when a Scion or Revenant is possible: they may hang tomorrow. The town's talk alone isn't enough, since somebody hangs on most days;
- **somebody it trusts who has a reading to come that night,** when a Poisoner is possible: anyone who reads every night, a Chronicler on the second night, or a Gravedigger after a hanging.

It goes by the script, its own suspicions and what it's been told, never by which Minions are in play.

**28 ten-person games, nobody playing, where the Sexton was never allowed to ring** (Jan 1, 2027). The chances are worked out from what each night held, as if every Sexton were of that kind:

| | Dull (as before) | Sharp |
|---|---:|---:|
| It rings before it dies or the game ends | 78% | 63% |
| It rings on the first night | 34% | 15% |
| The bell matters for the next day's hanging | 32% of rings | 40% |
| Somebody it trusts reads that night | 32% of rings | 52% |

A sharp one chooses better and dies with the bell unrung more often. Either way the bell saves a hanging in about 1 game in 4.

**Before the change,** 32 ten-person games, nobody playing, a Sexton always in town** (Dec 31):

| | |
|---|---:|
| It tolled | 23 of 32 |
| On the first, second and third night | 7, 9, 7 |
| Later than that | 0 |
| It died before tolling | 9 (the Demon killed 8) |
| It tolled with a living Poisoner | 11 |
| It tolled the night before a Revenant's hanging, and stopped the curse | 4 |
| It tolled the night before the Demon hanged with a Scion alive, and won the case | 2 |

- **It never waited.** Every Sexton that lived to the third night had tolled by then.
- **The good outcomes were luck.** Ten games hanged a Revenant, and the bell was ringing for four of them.

## Telling of it

As in Part 1. While the bell holds, trust in you, pressure or a nomination can bring it out early. The town can't plan around the bell, because it only hears of it once it's over.

**Confiding while it holds** (built Jan 1, 2027). On the day after ringing, it tells one person in all, if a Scion or Revenant is possible and somebody the town talks against, whom it suspects too, still looks likely to hang:
- **a friend it trusts a good deal,** the next time they talk, unless it has promised to tell you first. The friend keeps it quiet until the bell has worn off;
- **or you,** if it trusts you as much and you ask about its gift. That uses up its one confidence.
- **If the friend is evil,** evil believes the bell rang.
- **It can't tell a bell that failed,** so a poisoned or Delusional one confides all the same.
- **Evil's fake Sexton does the same by the same test,** in the same words. It never confides in a teammate.

**Once the bell has worn off, asking about its gift gets you the bell** (Michael, Jan 1). It takes the trust a reading would, unless it has told you or the town already. It uses its line for the town, and you get a card. Before, it only said that its gift
gives no readings. A bell rung with a broken gift is told of in the same way, and so is evil's fake toll.

In ordinary talk with neighbours, a bell rung with a broken gift is told of as readily as a working one, at the same time, since the Sexton can't tell which it was (Michael, Dec 7).
- **Between townsfolk it's very rare.** In 19 ten-person games with nobody playing (Jan 1, 2027), no Sexton told anyone. It needs a likely hanging, a friend it trusts enough, and a talk with them that same day, and people rarely talk more than once a day.
  How often it tells you isn't measured.

## Claiming the gift

It holds back hard while the bell holds, then comes out readily from the second morning after.

## Evil and the Sexton

**Killing it.** A claim is worth 2.0, less than most information gifts, and nothing once evil has heard the bell has rung.

**Bluffing it** (built Jan 1, 2027). It never walks for the bell. It only says it did:
- **once the town has heard that it was out on some night,** its toll is set to that night, and explains the walk. That can move a toll it has settled on but not told of yet, never one it has told;
- **otherwise it leans towards a night its Poisoner struck somebody who claims a gift with a reading to come that night,** so that the town trusts the reading. It never does that for the first night, which a clever real Sexton seldom rings (Michael, Jan 1: "Hold back first night");
- **with neither,** it waits under the same hurry as a real one. A dull bluffer picks as a dull Sexton does.

**20 matched ten-person games, nobody playing, one evil soul made to bluff the Sexton** (Jan 1, 2027), with and without the change:
- **The night moved in 2 of 20.** In one it explained a walk the town had heard of; in the other it covered a poisoned reader.
- **The walk usually comes out too late.** It tells of the toll by the third or fourth day, and most sightings reach it that day or after.
- **Nothing else changed much:** 12 were hanged and good won 14 either way, and good people suspected the bluffer about as much.
- **7 of the 20 bluffers were sharp.** They often named the first night to cover a reader, which a sharp real Sexton rarely would, so Michael had that stopped (Jan 1).

**15 games with a sharp bluffer, after that** (Jan 1, 2027): 6 still named the first night. Four did it to explain a walk that had got back to them, and two by chance, as a real one might.

## The values

`sim/tuning.gd` is the source of truth. The weight of a hanging (0.35) and the starting reluctance (-0.2) are written into the code.

| Constant | Value | What it does |
|---|---|---|
| `Roles.SEXTON.toll_few_left` | 0.35 | How much four or fewer alive pushes it to toll |
| `Roles.SEXTON.toll_per_dead` | 0.1 | How much each death does |
| `Roles.SEXTON.toll_waits` | 0.6 | How hard a sharp one holds on with nothing to ring for |
| `Roles.SEXTON.toll_hanging` | 0.8 | How much a hanging to come pushes it; for evil, its Poisoner's victim |
| `Roles.SEXTON.toll_reading` | 0.45 | How much a trusted reader does |
| `Roles.SEXTON.toll_suspects`, `toll_talked_of`, `toll_trust` | 0.3, 0.3, 0.6 | How much suspicion, talk and trust those take |
| `Social.SEED_TRUST_MIN` | 0.7 | How far it must trust a friend, or you, to confide while the bell holds (shared with other secrets) |
| `Roles.SEXTON.toll_sharp_share`, `toll_hanging_nights`, `toll_reading_nights` | 0.45, 0.25, 0.3 | How often the town supposes a Sexton waits, and has each reason |
| `Roles.SEXTON.toll_sure_at_most` | 0.9 | The surest the town gets that a real one has rung |
| `Roles.SEXTON.claim_wait` | 2.5 | How hard it holds back while the bell holds |
| `Roles.SEXTON.claim_after_toll` | 1.4 | How readily it comes out afterwards |
| `Evil.KILL_CLAIM_BY_ROLE` | 2.0 | What a claim is worth to the Demon |

**Tests:** `test_sexton_bell`, `test_sexton_confides`, `test_sexton_fake_toll`, `test_sexton_silence`, `test_sexton_toll_tour`.

---

# Part 3. Where they differ

*Michael agreed with all three of the draft's suggestions on Dec 31. All three were built on Jan 1, 2027.*

Nothing is open.

**For Beadle:**
- **Row 1 goes by what the Sexton could know:** the script, who the town suspects, and what it's been told. It never knows which Minions are in play.
- **The town doubts a Sexton that never tolls.** If a real one waits longer, that doubt has to start later too, and so does evil's fake. Lantern owns the doubt.

*When it reveals is part of [reveal_timing.md](../design/reveal_timing.md), also Beadle's.*
