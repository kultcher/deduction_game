# Augur

**Status:** Michael has read it, and his comments are in (Dec 23, 2026). Lantern has checked the judge's lines; Beadle hasn't checked
evil's side yet.
Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated. How people should *read* it was never written up for
  the Augur, so those sections are **my proposal**, following the Seer and the Dowser.
- **Part 2 is how it works today,** read from the code at `a257fe8a` (Dec 23).
- **Part 3 is where the two differ.** Nothing there has been settled in either direction.

The rules every role shares are in [general_rules.md](general_rules.md). The rework behind this gift is in
[augur_rework.md](../archive/design/augur_rework.md).

| | |
|---|---|
| **Side and kind** | Good; information, about each day |
| **In game** | "Each night, learns how close they came to evil that day. Hot: the Demon was at the same building as them. The Demon also learns this. Warm: the Demon was on their block, or a Minion was at the same building. Cold: Neither. Its reading of the day is broken if it was poisoned the night before." |
| **Walks at night** | No |
| **Code** | `sim/roles/augur.gd`; the judge's side in `Solver.augur_*` (`workshop/solver.gd`) |
| **On a script** | At most one of the Seer and the Augur. The default script has the Seer, so the Augur only turns up on other scripts. |

---

# Part 1. How it should work

*Michael, Nov 22, unless another date is given.*

## The reading

It covers one place and one part of the day: the **first free part of the day the Augur spent out in town** (Dec 23; it was
the first free part, out or not). It learns the answer that night.

**The gift works at night (Dec 23).** The *learning* is the ability, not where the Augur was that day. So poison that lands
that night breaks that night's reading, as with any other night gift. This replaces the Dec 7 ruling, under which it was
the night before's poison.

- **Hot:** the Demon was in the same building.
- **Warm:** the Demon was elsewhere on that block, or a Minion was in the same building.
- **Cold:** neither.
- **Staying home for its first free part doesn't cost it the reading (Dec 23).** It reads the next free part, even an evening,
  so it always learns something. This replaces the Nov 29 ruling, which kept the lost reading as a real cost of the role.
- **An Augur hanged that evening learns nothing,** nor does one the Revenant's curse turned evil that evening (Dec 23;
  replaces Dec 7). It's dead, or evil, before the gift can work. So a reading a Medium passes on from a hanged Augur's last
  day must be made up.
- **Nobody works one part of the day and then spends the other two at home (Dec 23).** This goes for the whole town. Everyone
  works exactly one part, so there's never a day with no free part.
- **A Marked good person** can register as the Demon, giving a false Hot or Warm.
- **A Scion** counts as a Minion until it has become the Demon (Nov 28).
- **There's no Red Herring.**

**A Hot is dangerous to have.** The Demon learns the same night that an Augur read it Hot that day. It doesn't learn who,
or which part of the day, so it suspects everyone it shared a building with that day. A Warm or a
Cold teaches it nothing, and Minions learn nothing.

## Reading a "Hot" *(proposed)*

- One of the others in that building is the Demon.
- Or a Marked good person there registered as the Demon.
- Or the Augur was poisoned that night, or is Delusional.

The fewer people there, the sharper it is. With one other person, it nearly names the Demon.

## Reading a "Warm" *(proposed)*

- The Demon was elsewhere on the block.
- Or a Minion was in the building.
- Or a Marked good person elsewhere on the block registered as the Demon.
- Or the Augur was poisoned that night, or is Delusional.

It says evil was about, but accuses nobody by itself, and it clears almost nobody. It does mean the *Demon* wasn't in the
building.

## Reading a "Cold" *(proposed)*

- Nobody in the building is the Demon or a Minion.
- Nobody elsewhere on the block is the Demon. They could still be a Minion.
- If anyone there is Marked, they didn't register.
- Or the Augur was poisoned that night, or is Delusional.

## How a person who was there reads it *(proposed)*

**A, good and not Marked, in the building on a "Hot":**
1. One of the others there is the Demon.
2. One of the others there is Marked and registered.
3. The Augur is poisoned or Delusional.
4. The Augur is an evil bluffer.

A should look at the other people who fit before calling the Augur a liar (Nov 29).

**On a "Cold":** A is cleared, and so is everyone else who was in the building.

## Choosing where to read

It doesn't. The reading follows the Augur's ordinary day, and it doesn't go looking for company (Nov 29).

## Hiding and revealing *(proposed)*

As cautious as the Seer, since its gift keeps giving and can point at the Demon. After a Hot it has a reason to hurry:
the Demon already suspects someone who was near it.

## With other readings *(proposed)*

| Together | Suggests |
|---|---|
| Two Hots that share one person | **Strongly:** they're the Demon or Marked. |
| A Hot, and one of the people there cleared of being the Demon | **Moderately:** it's one of the others. |
| A Hot and a Cold that share a person | They weren't the reason for the Hot. |
| A Warm, and an evil reading on someone who was in the building | **Moderately:** they're a Minion. The Demon may have been nowhere near. |

## When it's poisoned or Delusional

- **It mirrors the Seer:** a broken reading is wrong three times in four (Dec 6).
- **It's the poison of the night it learns** that breaks the reading (Dec 23; it was the night before's, Dec 7).
- **It never clears evil's Demon frame** (Dec 12).

What the Storyteller chooses, and why, is in [storyteller.md](../design/storyteller.md#augur).

## Evil's side

- **If the Demon can work out who the Augur is, the Augur becomes its first target.** That includes a Hot that leaves
  only one person it could be (Dec 23).
- **The Demon doesn't steer clear of a suspected Augur by day** (Nov 29). That waits until the Augur has been played.
- **No evil bluff clears the Demon frame** (Dec 12).

---

# Part 2. How it works today

## Making the reading

At the start of each night from the first day on, before last night's poison wears off and before the Demon chooses its
victim:

1. It finds the Augur's first part of the day off work, morning then afternoon. If that was spent at home, there's no
   reading, even if the other part was free too.
2. It checks where everyone else really was then.
3. A **Marked soul** in the building or on the block registers as the Demon 65% of the time, 80% when the Storyteller
   leans evil, 50% when it leans good.
4. An Augur hanged that evening, or turned by the Revenant's curse, still learns its last day.

**If the gift was broken that day:**

| What the true reading was | Leaning evil | Otherwise |
|---|---|---|
| Hot or Warm because of the Demon | Always Cold | Wrong 75% of the time (`AUGUR_BROKEN_WRONG`) |
| Hot or Warm because of a Marked soul | Left as it is, since it already misleads | Wrong 75% of the time |
| Anything else | Wrong 75% of the time, mostly a false Hot if anyone was there | Wrong 75% of the time |

- **Last,** a reading that would clear evil's Demon frame becomes the nearest one that doesn't. If there's none, it tells
  the truth.
- **The first day's reading isn't on the first night's lean.** On Balanced, the first two readings follow the
  Storyteller's view of the town, and from the third it's neutral
  ([when it leans](general_rules.md#when-the-storyteller-leans)).

## What it tends to say

| Reading | How often | What it narrows |
|---|---|---|
| Hot | 22% | Points at about 2 people, and clears 5 or 6 of being the Demon |
| Warm | 32% | Clears almost nobody |
| Cold | 46% | Clears about 2 people |

*Measured Nov 22 on 19 passive ten-person games, treating each good person in turn as the Augur, with perfect knowledge
of who was where and nobody Marked. So it's an upper limit. A quick look on Dec 23 gave 26% Hot, 43% Warm and 32% Cold,
but from only 3 games (seeds 310 to 312) and 47 readings, too few to say it has changed.*

## Claiming the gift

The same shared timing as the [Seer](seer.md#claiming-the-gift). With middling traits and no pressure, the chance it
claims is about 5% at the day 1 meeting, 35% on day 2 and 86% on day 3. At the day 1 meeting it has nothing to tell yet,
since its first reading comes that night. A Hot doesn't make it hurry.

## How others take it

- **The judge** works out, for each possible town, how likely each person was to be in the building or on the block. It
  uses work schedules, haunts and the sightings the listener holds. So the more people know about who was where that
  day, the sharper the reading gets. A Marked soul counts at 65%.
- **The reading is weighed together with that day's sightings,** whenever the listener holds any or knows anyone's work
  hours. With neither, it's weighed alone.
- **Poison:** the judge doubts a reading by the chance of poison on the night before that day, matching today's rule.
- **A Scion who rises later:** the judge allows for someone who was a Minion that day being the Demon now.
- **A reading thought broken** [counts as saying nothing](general_rules.md#how-far-people-trust-what-they-learn).
- **A nominee who was in the building** on a Hot or a Warm points at the others who were there, if there were any.
- **On the case board,** the card names nobody. Its hint lists whom your own sightings put there, and how many you
  couldn't make out.
- **In the Workshop,** the player picks who explains a Hot.
- **Hinting at its gift,** an Augur speaks of reading people.

## Evil and the Augur

**A Hot on the Demon.** The Demon learns of it before choosing that night's victim. It shares 1.0 of suspicion among
everyone good it shared a building with that morning and afternoon. If one of them has publicly claimed the Augur, they
get all of it. It only counts when the Demon was really there, so a Marked soul's Hot or a broken one tells it nothing.

**If that leaves only one person it could be, they're that night's first target** (`Evil.augur_target`; Dec 23), ahead of
everyone on the Demon's list. The usual reasons to spare someone still hold: they're the person framed as the Demon, a ward
was promised them that night, their gift is being kept poisoned, or an attack on them has failed and would again. A claim of the Augur counts the same whether it was made before the town or told to evil in
private.

**Killing it.** A claim is worth 4.0, as a Seer's is. A Hot on the Demon adds 1.0, shared as above.

**Poisoning it.** The same 4.0 applies, plus some luck. The poison spoils the
*next* day's reading.

**Taking it for Delusional, or keeping it poisoned.** Evil does neither. It doesn't check an Augur's readings against what
it knows.

**Bluffing it** (`generate_bluff_reading`). The bluffer really has to have been somewhere on its first free part of the
day. It starts from what a real Augur there would have learned, then changes it in two cases:

| When | What it says |
|---|---|
| The Demon was there, with fewer than four others in the building | Warm instead of Hot |
| Otherwise, the person framed as the Demon was there, and it isn't Hot already | Hot, 75% of the time |
| Anything else | The truth |

- **When the Demon itself bluffs the Augur,** it leaves itself out, so it reads as if it weren't there.
- **Then it checks itself,** as a Seer bluffer does. It can give another level or hold the reading back.

*Measured in a Dec 2 sweep: Augur bluffers were hanged about half as often as most other bluffers, probably because they
tell the truth so often. What to do about it is in the exploration backlog.*

**Faking a dead Augur.** An evil Medium can invent a late Augur's reading. If the Demon has been named, half the time it's
a Cold. Otherwise it's a Hot at the place where the person framed as the Demon spent that morning.

## The values

`sim/tuning.gd` is the source of truth. These are as of `a257fe8a`. The 1.0 for a Hot and the bluffer's 75% are written
into the code, not in `tuning.gd`.

| Constant | Value | What it does |
|---|---|---|
| `Storyteller.AUGUR_BROKEN_WRONG` | 0.75 | How often a broken Augur is wrong |
| `Setup.MARKED_CHECK_CHANCE` | 0.65 | A Marked soul registering, for the judge and under a neutral lean |
| `Storyteller.MARKED_CHECK_EVIL`, `MARKED_CHECK_GOOD` | 0.8, 0.5 | The same when the Storyteller leans |
| `Evil.AUGUR_DEMON_CROWD` | 4 | How many others must be there before a bluffer lets a true Hot stand |
| `Evil.KILL_INFO_CLAIM`, `KILL_IDENTIFIER_BONUS` | 3.0, 1.0 | What its claim is worth to the Demon and Poisoner |

**Tests:** `test_augur_rework`, `test_augur_demon`, `test_augur_wording`.

---

# Part 3. Where they differ

| | Should | Does today | Who |
|---|---|---|---|
| 2 | Not ruled | Its first reading comes too late for the day 1 meeting, and a Hot gives it no push to speak up. The Demon hears of a Hot at once, so the Augur can die before telling anyone. Michael accepted that risk (Nov 22): better too weak than too strong. | Michael |
| 3 | A nominee who was there points at the others in the building after a **Hot** only (Dec 23). | They do it after a Warm too, though a Warm may come from the Demon being elsewhere on the block. | Beadle |
| 4 | To check in play: is Hot still too strong? | I found no playtest with an Augur in it. | Michael |
| 5 | Poison that lands on the night the Augur learns breaks that reading (Dec 23). The card drops its last sentence, about poison. | The poison of the night *before* breaks it. The Augur learns before the Poisoner acts, so that the Demon can hear of a Hot before choosing its victim. | Beadle, with Lantern (the judge) |
| 6 | It reads the first free part it spends out in town (Dec 23). | An Augur who doesn't work mornings gets no reading on the 15% of mornings it stays in. Nobody spends both free parts at home any more (#1377), so there's always a later part to read. | Beadle, with Lantern (the judge has to allow an evening) |
| 7 | An Augur hanged that evening, or turned by the Revenant's curse, learns nothing (Dec 23). | It still learns its last day, and a Medium can pass that on. | Beadle, with Lantern (the judge should take such a reading as made up) |

*Row 1, on the Augur evil can work out, is built (Dec 24, #1380).*

**Building #5.** Today the Demon chooses after the Augur learns, and the Poisoner after the Demon, so as not to waste poison
on that night's victim. If poison is to break the reading, those can't all hold. Beadle has checked that this works:
- **The new order:** the Poisoner chooses, then the Augur learns, then the Demon chooses. It applies whenever the Augur is
  on the script, not only when one is in town, because evil doesn't know that and mustn't act as if it did.
- **What it costs evil:** the Poisoner doesn't know when the Demon plans to fake a quiet night, and may poison that night's
  victim. To avoid wasting it, the Demon leans away from killing someone just poisoned (Michael, Dec 23), by 2 on its
  list to start with (`KILL_JUST_POISONED`, approved Dec 24). It only applies on scripts with an Augur.
- **An omen** from that evening's hanging breaks the reading too, as it does other gifts that night.
- **The bell:** if the Sexton stops the Poisoner that night, the reading stands.
- **A broken Hot** still tells the Demon nothing.
- **For #6,** the Demon's suspects after a Hot take in the evening too, and the spoken readings need to name an evening.
- **The judge's side** has to land in the same PR, or people will doubt the wrong nights (Lantern). The reading stays dated
  to the day.

**Also waiting, in the exploration backlog:** making the Augur "blind" to who else is on its block, retuning its bluff, and
letting the people a reading touches speak up.
