# Sexton

**Status:** Michael's comments are in (Dec 31, 2026). Not checked by the leads yet. Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated. How people should *read* a Sexton was only partly written up, so the sections marked *(proposed)* are mine.
- **Part 2 is how it works today,** read from the code (Dec 31), with figures from 32 test games.
- **Part 3 is where the two differ.**

The rules every role shares are in [general_rules.md](general_rules.md).

| | |
|---|---|
| **Side and kind** | Good; protection, once per case |
| **In game** | "Once per case (not night 0), at the start of night, may toll the church bell and walk through every parish: all minion abilities are suppressed until the next night." |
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
- **Evil goes by what it's told.** Once it has heard of a toll, it believes its Minions' gifts were stopped.
- **It's little reason to kill,** and less once the bell has rung.

---

# Part 2. How it works today

## Choosing the night

Each night it's likelier or not by three things, and nothing else:
- **a hanging that day** makes it much likelier;
- **each death** makes it a little likelier;
- **four or fewer alive** makes it much likelier.

On the first night, with nobody dead, it's about 3 in 10. After a first hanging it's about 3 in 4. It doesn't weigh which Minions there could be, who's likely to hang tomorrow, or whose reading matters.

**32 ten-person games, nobody playing, a Sexton always in town** (Dec 31):

| | |
|---|---:|
| It tolled | 23 of 32 |
| On the first, second and third night | 7, 9, 7 |
| Later than that | 0 |
| It died before tolling | 9 (the Demon killed 8) |
| It tolled with a living Poisoner | 11 |
| It tolled the night before a Revenant's hanging, and stopped the curse | 4 |
| It tolled the night before the Demon hanged with a Scion alive, and won the case | 2 |

- **It never waits.** Every Sexton that lived to the third night had tolled by then.
- **The good outcomes were luck.** Ten games hanged a Revenant, and the bell was ringing for four of them.

## Telling of it

As in Part 1. While the bell holds, trust in you, pressure or a nomination can bring it out early. The town can't plan around the bell, because it only hears of it once it's over.

## Claiming the gift

It holds back hard while the bell holds, then comes out readily from the second morning after.

## Evil and the Sexton

**Killing it.** A claim is worth 2.0, less than most information gifts, and nothing once evil has heard the bell has rung.

**Bluffing it.** It picks a night by the same weighing as a real one, so that neither the night nor the silence gives it away. It doesn't look at where it really was that night, or at what its team did.

## The values

`sim/tuning.gd` is the source of truth. The weight of a hanging (0.35) and the starting reluctance (-0.2) are written into the code.

| Constant | Value | What it does |
|---|---|---|
| `Roles.SEXTON.toll_few_left` | 0.35 | How much four or fewer alive pushes it to toll |
| `Roles.SEXTON.toll_per_dead` | 0.1 | How much each death does |
| `Roles.SEXTON.claim_wait` | 2.5 | How hard it holds back while the bell holds |
| `Roles.SEXTON.claim_after_toll` | 1.4 | How readily it comes out afterwards |
| `Evil.KILL_CLAIM_BY_ROLE` | 2.0 | What a claim is worth to the Demon |

**Tests:** `test_sexton_fake_toll`, `test_sexton_silence`, `test_sexton_toll_tour`.

---

# Part 3. Where they differ

*Michael agreed with all three of the draft's suggestions on Dec 31. None is built.*

| | Should | Does today | Who |
|---|---|---|---|
| 1 | It saves the bell for the night before a likely hanging that a Scion or Revenant could spoil, or for a night with a reading worth keeping clean from a Poisoner. A dull one rings as now. | It goes by hangings, deaths and how few are left. Everyone who lived to the third night had rung by then. | Beadle |
| 2 | While the bell holds, it can confide in one person it trusts, when a hanging that matters is coming that day. | It keeps quiet unless asked by someone it trusts, or pressed. | Beadle, with Herald for the line, which Michael approves |
| 3 | Evil's fake toll explains a walk somebody saw, or covers a night its Poisoner struck. | Any night a real one might ring. | Beadle |

**For Beadle:**
- **Row 1 goes by what the Sexton could know:** the script, who the town suspects, and what it's been told. It never knows which Minions are in play.
- **The town doubts a Sexton that never tolls.** If a real one waits longer, that doubt has to start later too, and so does evil's fake. Lantern owns the doubt.

*When it reveals is part of [reveal_timing.md](../design/reveal_timing.md), also Beadle's.*
