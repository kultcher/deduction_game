# Dowser

**Being replaced by its rework, the [Diviner](diviner.md),** which takes the name and the place on the default script (Michael, Dec 31). Quill leads. This one is deleted, and this file with it. Until that's built, this is the Dowser in the game.

**Status:** Michael has read it and had no notes (Dec 22, 2026). Beadle has
checked behaviour and evil's side, Quill the Storyteller and broken readings, and Lantern the judge.
Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated.
- **Part 2 is how it works today,** read from the code at `2b02ff08` (Dec 22).
- **Part 3 is where the two differ.** Nothing there has been settled in either direction.

The rules every role shares are in [general_rules.md](general_rules.md).

| | |
|---|---|
| **Side and kind** | Good; information, by day |
| **In game** | "The first time each day the Dowser is out in public on a block with two or more others, learns how many of them are evil." |
| **Walks at night** | No |
| **Code** | `sim/roles/dowser.gd`; values in `Tuning.Roles.DOWSER` (its bluff only) |

---

# Part 1. How it should work

*Michael, Nov 21, unless another date is given.*

## The reading

The first time each day the Dowser is out in public on a block where two or more others are also out, it
learns how many of those people are evil. It's shared with the time it was taken.

- **A turned person** counts as evil.
- **There's no Red Herring.**
- **What the Dowser knows:** that a Marked good person can register as evil, but only if Marked is on the
  script.

## Reading "1 of A, B and C"

- One of the three is evil.
- Or a Marked good person among them registered as evil.
- Or the Dowser was poisoned or is Delusional, and the true count differs.

**A "0" clears all three, hard.** It can only be wrong through poison or Delusion, or if a Marked person among
them happened not to register, which still leaves them good. *This may be too strong in play. To watch.*

## How a person named reads it

**A, good and not Marked, in "1 of A, B and C":**
1. B or C is evil.
2. B or C is Marked and misregistered.
3. The Dowser is poisoned or Delusional.
4. The Dowser is an evil bluffer who made up the count.
5. The Dowser is an evil bluffer who used a real gathering to frame A.

If A is Marked, A may have misregistered.

## Choosing whom to read

It doesn't. The reading is wherever the Dowser's day takes it. It doesn't steer toward crowds, and the player
can't ask it to look anywhere.

## Hiding and revealing

Still cautious, but a little earlier than the Seer: around day 2 on average. *The overhaul of every role's
timing (Dec 29; [reveal_timing.md](../design/reveal_timing.md)) leaves the Dowser out, since Michael expects it will probably go. Until then it keeps today's timing.*

## With other readings

*Strong, moderate and mild are Michael's intuition, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| The same person in several counts of 1 or more | **Moderately:** they're evil or Marked. |
| The same person in several counts of 0 | **Strongly:** they're good. |
| Another gift's evil, Minion or Demon reading on one of the group | **Moderately:** they are what it says, and the Dowser isn't poisoned or Delusional. |
| Other signs that the group is good | A stronger clearing, and support for the Dowser not being Delusional. |

## When it's poisoned or Delusional

A broken count is never the true one, except as a last resort to avoid the next rule (Dec 6–7). It's never a 0
that clears evil's Demon frame, whatever the size of the group (Dec 12).

What the Storyteller chooses, and why, is in [storyteller.md](../design/storyteller.md#dowser).

## Evil's side

**A bluffer stays close to the truth,** and the size of the crowd sets how much room it has (Nov 13):

| Crowd | What it says |
|---|---|
| Two | 0 or 1, as needed. 1 to frame someone, unless that would expose a teammate the town already suspects. |
| Three | 1 when two are really evil. Otherwise 1 to frame someone, else 0. |
| Four or more | Usually one too many, sometimes the truth. |

- **No evil bluff clears the Demon frame** (Dec 12).
- **It can only bluff a crowd that was really there,** since everyone saw who was about.

---

# Part 2. How it works today

## Making the reading

`generate_reading`, checked at each part of the day until it has its reading:

1. The Dowser has to be away from home, with two or more others out on the same block. The player doesn't
   count. The first night has no reading; it starts on day 1.
2. **The whole crowd is read,** however large, not a chosen few.
3. **Each evil person counts,** the turned included. A **Marked soul** counts 65% of the time, 80% when the
   Storyteller leans evil, 50% when it leans good.

**If the gift is broken,** the count is a wrong one (`mistaken_count`):
- **When the Storyteller leans evil,** it's what a bluffer would say: one off the truth, and in a crowd of four
  or more, only one *over* where that's possible. On Balanced this happens 65% of the time (`LEAN_SHARE`), and
  the rest fall under "otherwise"; on Spiteful it's every time. Quill's example: with one evil in a crowd of
  five, leaning evil on Balanced, it said 2 about 83% of the time.
- **Otherwise** it's one of those half the time, and another wrong count the other half.
- **It avoids counts higher than the number of living evil in town** when another wrong count is available.
- **With evil's Demon frame in the crowd,** it's at least 1, even if that means telling the truth.
- **The Mark plays no part.** A broken count is worked out from who is really evil.

A Dowser poisoned at night has a broken reading the next day. The Storyteller's lean carries over too, so on
Balanced a day 1 reading always falls under the evil lean, and from day 4 it's neutral
([when it leans](general_rules.md#when-the-storyteller-leans)).

## Claiming the gift

The same shared timing as the [Seer](seer.md#claiming-the-gift): with middling traits and no pressure, about
5% at the day 1 meeting, 35% on day 2 and 86% on day 3. Nothing is special to the Dowser.

*Last measured Nov 21: a good Dowser claimed on day 2.3 on average, later than the Seer's 2.1. Probably because
some days give it no crowd to read. It hasn't been measured since.*

## How others take it

- **A reading thought broken** [counts as saying nothing](general_rules.md#how-far-people-trust-what-they-learn).
- **The judge** weighs which of the crowd could be evil in each possible town, with a Marked soul counting 65%
  of the time.
- **The smaller the crowd, the louder the count.** "1 of these 2" lifts a person by about 6 to 8 points of
  suspicion. "1 of these 3" lifts them by about 1. (Measured Nov 14, so treat it as old:
  much has changed since.)
- **A "0" speaks for everyone in the crowd.** Unlike the Seer's "no", it clears them of being *any* kind of
  evil. The Dowser keeps no separate list of cleared people, so its nominations follow its beliefs alone.
- **A nominee named in a pair** points at the other, if they suspect them at least as much as the Dowser.
- **In a bigger crowd,** they say "It isn't me, so look among the rest", and name the others when there are only
  one or two.
- **In the Workshop,** the player marks who in the crowd registered, and who registered because they're
  Marked.
- **Its self-doubt** works as for any gift: a reading that clashes with everything else can make it say its
  gift may have been turned.
- **Hinting at its gift,** a Dowser speaks of reading people.

## Evil and the Dowser

**Killing it.** A public claim is worth 4.0 to the Demon, the same as a Seer's: 3.0 for an information gift and
1.0 for one that can identify evil.
A reading the Dowser has shared that points at evil doesn't add to that (Michael, Dec 22; #1300). Nor
does one told to evil in private. A claim, or a reading, told to evil in private is worth the same 4.0 as a public claim
(Michael, Dec 23).

**Sparing it.** Evil may leave a Dowser alive because:
- the Dowser is evil's Demon frame, and a murder would all but prove them good;
- it takes the Dowser for Delusional, after a shared count it knows is wrong with no other explanation. A
  count that's too high doesn't prove it if someone in the crowd has claimed the Mark;
- it's keeping the Dowser poisoned, under the same rules as for the [Seer](seer.md#evil-and-the-seer).

**Poisoning it.** The same 4.0 for its claim applies, plus some luck.

Accusing or voting against evil in public doesn't count for the Poisoner; that only draws the Demon's kill. If evil takes the Dowser for Delusional, it's poisoned only when nobody
better is left (Michael, Dec 22; #1288).

**Bluffing it** (`generate_bluff_reading`). It has to meet the same conditions as a real Dowser, on the same
crowd:

| Crowd | What the bluffer says |
|---|---|
| Two | 1 if evil's frame is there, unless a teammate the town already suspects is too. Otherwise 0. |
| Three | 1 if two or more are really evil, or evil's frame is there. Otherwise 0. |
| Four or more | 75% of the time, one more than the truth; and when the truth is 0, 2 instead of 1 about a third of the time. Otherwise the truth. |

- **Whom it frames** is whoever evil is pushing: the Minion frame until five are alive, then the Demon frame.
- **Then it checks itself,** as a Seer bluffer does. It can change the count, tell a true one that costs its
  team little, or hold it back.

**Faking a dead Dowser.** An evil Medium can invent a late Dowser's count. If the Demon has been named, half the
time it reads 0 around the Demon. Otherwise it reads 1 around evil's frame.

## The values

`sim/tuning.gd` is the source of truth. These are as of `2b02ff08`.

| Constant | Value | What it does |
|---|---|---|
| `DOWSER.bluff_pad_prob` | 0.75 | In a crowd of four or more, how often a bluffer adds one |
| `DOWSER.bluff_two_evil_prob` | 0.35 | In such a crowd with no evil in it, how often it says 2 instead of 1 |
| `DOWSER.ally_hot_heat` | 0.35 | How suspected a teammate must be before a bluffer won't frame the other half of the pair |
| `Storyteller.LEAN_SHARE` | 0.65 | How often a broken count follows an evil lean on Balanced |
| `Setup.MARKED_CHECK_CHANCE` | 0.65 | A Marked soul registering, for the judge and under a neutral lean |
| `Storyteller.MARKED_CHECK_EVIL`, `MARKED_CHECK_GOOD` | 0.8, 0.5 | The same when the Storyteller leans |
| `Storyteller.MISTAKEN_PLAUSIBLE_SHARE` | 0.5 | How often a broken count is a believable one, when the Storyteller doesn't lean evil |
| `Evil.KILL_INFO_CLAIM`, `KILL_IDENTIFIER_BONUS` | 3.0, 1.0 | What its claim is worth to the Demon and Poisoner |

**Tests:** it has no suite of its own. `test_roles_people`, `test_evil_play`, `test_group_defence` and
`test_fabrication_check` cover parts of it.

---

# Part 3. Where they differ

| | Should | Does today | Who |
|---|---|---|---|
| 1 | Reveal around day 2, a little before the Seer | Uses the shared timing, and measured later than the Seer in November. Deferred to the timing overhaul. | Michael |
| 2 | A "0" may be too strong: to watch | Still a full clearing of everyone in the crowd. I found no measurement of it since November. | Michael |
| 3 | Not ruled | A crowd has no upper limit, so a count can cover most of the town and say little. Nothing makes the Dowser prefer a small, sharp crowd. | Michael |
