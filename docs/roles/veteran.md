# Veteran

**Status:** Michael's comments are in (Dec 31, 2026). Not checked by the leads yet. Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated. How people should *read* a Veteran was only partly written up, so the sections marked *(proposed)* are mine.
- **Part 2 is how it works today,** read from the code (Dec 31), with figures from 32 test games.
- **Part 3 is where the two differ.**

The rules every role shares are in [general_rules.md](general_rules.md).

| | |
|---|---|
| **Side and kind** | Good; protection for itself, once per case |
| **In game** | "The first time the Veteran would be killed by an attacker, they survive. If they still live, they learn which block the attacker came from." |
| **Walks at night** | No |
| **Code** | `sim/roles/veteran.gd` (the gift, and evil's bluff); `World._veteran_survives` in `sim/world_night.gd`; the Demon's side in `sim/evil.gd` and `sim/evil_teamwork.gd` |
| **On a script** | On the default one, not on Lesser Evils |

---

# Part 1. How it should work

## The gift

- **The first attack fails,** and the Veteran learns which block the attacker lives on (Dec 8). The second kills.
- **The attacker is whoever hunted that night:** the Demon, a Maniac in its place, or a Hexer from where it sleeps.
- **A Warden's guard or your ward comes first** (Dec 6). If either stops the Demon, the Veteran keeps its own save.
- **Everyone else sees only a quiet night.**

## Reading "the Demon came for me, and it came from the Docks"

- **Somebody living on the Docks is the Demon,** or was hunting for it.
- **It can't be a mistake** (Dec 29). A poisoned or Delusional Veteran would have died. So it's true, or the speaker is lying.
- **It explains the quiet night,** so a Warden's save that night can't also be right.
- **Said through a Medium, it can still be mistaken,** since the Medium may be the broken one.

## A Veteran who dies *(proposed)*

A claimed Veteran killed by the Demon had either been attacked before, or lost its gift to poison, Delusion or an Ill-Omened hanging. If nobody heard of an earlier attack, it's a hint that a Poisoner is about.

## A Veteran nobody attacks *(proposed)*

**It means little.** The Demon has good reason to leave a known one alone, so surviving isn't suspicious the way it is for a Seer.

## Hiding and revealing

**When it reveals (Michael, Dec 29):** As late as possible, or it baits. See [reveal_timing.md](../design/reveal_timing.md). Not built.

**Surviving an attack always brings it out** (Michael, Dec 31: "100%, should always come out the night after surviving an attack"). It tells the town at the next meeting. The Demon already knows the attack failed, so hiding gains nothing.
- **It beats a promise to tell the player first** (Michael, Dec 31).
- **Someone silenced still can't speak.**

**Baiting** (Michael, Dec 24): a confident Veteran may claim a gift the Demon wants dead, so that the Demon wastes an attack on it. See [good_lies.md](../design/good_lies.md#5-baiting). Not built.

## With other readings *(proposed)*

*The strengths are my guesses, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| An attack from the Docks, and someone from the Docks seen near the Veteran's home that night | **Strongly:** that person is the Demon. |
| An attack from the Docks, and a suspect who lives elsewhere | **Strongly:** the suspect isn't the Demon, if the Veteran is honest. |
| An attack, and a Warden's save the same night | **Strongly:** one of the two is wrong or lying. |
| An attack, and somebody killed the same night | **Strongly:** the Veteran is lying, unless two hunters could be out. |
| Two people claim the Veteran | **Strongly:** at least one is lying, though it may be a good person's safety lie. |

## When it's poisoned or Delusional

**It dies of the first attack** (Dec 7). The Storyteller has nothing to choose.

## Evil's side

- **The Demon doesn't want to waste an attack on it.** Its Poisoner can break the gift first, and they then kill it the same night.
- **They don't want it alive at the end,** so that comes before other targets (Dec 24).
- **An evil Veteran can claim an attack that never happened** (Dec 22), when the Demon gives up its kill to fake a quiet night. It says the attacker came from its frame's block.
- **It can claim a real quiet night too, when a Warden stopped the Demon** (Michael, Dec 31). Evil knows the attack failed, and the town only sees that nobody died.
  - **It waits for the meeting first.** If anyone says the player's ward worked, it makes nothing up, since a ward that worked is always announced there.
  - **Otherwise it can claim the attack,** even against a real Warden's claim of the save.
  - **It does so 2 times in 5, and once a game at most.**
  - **It keeps quiet when someone claiming the Warden is less suspected than it is.**

---

# Part 2. How it works today

## What happens to it

**32 ten-person games, nobody playing, a Veteran always in town** (Dec 31):

| | |
|---|---:|
| It survived an attack, and told the town of it | 15 of 32 |
| It was killed by the first attack, its gift broken | 6 |
| It was never attacked | 11 |
| It had claimed the gift by the end of day 2 | 15 |
| By the end of day 3 | 28 |

- **All 15 that survived told the town,** so the clue always got out.
- **All six killed at the first attack had already claimed the gift,** and there was a Poisoner in town each time.
- **Of the 15 that survived, the Demon came back and killed 10.**

## Claiming the gift

It hides like other gifts that aren't information: a good deal on day 1, less on day 2, and hardly at all from day 3. **That's far from "as late as possible",** and it costs it: a known Veteran is just whom a Poisoner and Demon want to deal with together.

**After surviving an attack it always tells the town** at the next meeting (Michael, Dec 31; `must_come_out`), already out as the Veteran or not, even if it promised to tell the player first. Someone silenced can't, and tells it once they can speak. Evil's made-up attack comes out at the same meeting, unless it knows it was caught out. In 16 ten-person games played without the player, all 12 who survived an attack told the town the next day.

## Evil and the Veteran

**Working out who it is.** By a claim, or because an attack on someone failed with nobody seen at the door. Once somebody good has claimed the Veteran, evil stops wondering about anyone else.

**Killing it:**

| | How much the Demon wants to |
|---|---|
| It hasn't been attacked | 2.0 less |
| Its gift is broken that night | 0.6 more |
| It has already survived once | 0.3 more |

**Bluffing it.** It tells of one attack a game at most, from its frame's block, never the Demon's or its own. Two kinds of night give it one:
- **The Demon faked a quiet night for it.**
- **A Warden really turned the Demon away** (Michael, Dec 31). At its turn in the next meeting it claims the attack 2 times in 5, coming out as the Veteran if it hasn't. Evil can tell it was a Warden, because it only bluffs the Veteran when none is in play.

It doesn't claim a stopped attack if the player's ward stopped the Demon, if a good person has claimed the Veteran, if someone claiming the Warden is less suspected than it is, or if it was out that night and the town has heard so, or it knows it was caught out. Once it has an attack to tell of, the Demon fakes no quiet night for it.

## The values

`sim/tuning.gd` is the source of truth.

| Constant | Value | What it does |
|---|---|---|
| `Evil.KILL_VETERAN_UNPOISONED` | -2.0 | How far an unspent gift puts the Demon off |
| `Evil.KILL_VETERAN_WITH_POISON` | 0.6 | What it's worth once the gift is broken |
| `Evil.KILL_VETERAN_SPENT` | 0.3 | What it's worth once the gift is spent |
| `Evil.FAKE_QUIET_CHANCE` | 0.4 | How likely the Demon is to fake a quiet night, on each night it could |
| `Roles.VETERAN.bluff_stopped_attack` | 0.4 | How often a bluffer claims an attack a Warden turned away |

**Tests:** `test_veteran_tells_attack`, `test_veteran_home_block`, `test_veteran_not_poisoned`, `test_veteran_stopped_attack`, `test_fake_quiet`.

---

# Part 3. Where they differ

*Michael answered the draft's two questions on Dec 31. Both are built.*

| | Should | Does today | Who |
|---|---|---|---|
| 1 | Having survived an attack, it always tells the town at the next meeting, even if it promised to tell the player first. Someone silenced can't. | **Built** (Jan 1). | Beadle |

The 2 in 5 for a stopped attack is a starting point for testing (Michael, Dec 31).

*When it reveals is part of [reveal_timing.md](../design/reveal_timing.md), also Beadle's.*
