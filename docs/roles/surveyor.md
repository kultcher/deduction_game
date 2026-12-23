# Surveyor

**Status:** Michael has read it and had no notes (Dec 22, 2026). Beadle has checked behaviour and evil's side, Quill
the Storyteller, and Lantern the judge.
Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated.
- **Part 2 is how it works today,** read from the code at `37c293fd` (Dec 22), with
  #1285 added.
- **Part 3 is where the two differ.** Nothing there has been settled in either direction.

The rules every role shares are in [general_rules.md](general_rules.md).

| | |
|---|---|
| **Side and kind** | Good; information, first night only |
| **In game** | "Starts knowing whether or not all the residents on a random block (not their own) share the same alignment." |
| **Walks at night** | No |
| **Code** | `sim/roles/surveyor.gd`; it has no values of its own in `sim/tuning.gd` |

---

# Part 1. How it should work

*Michael, Nov 21, unless another date is given.*

## The reading

The Surveyor starts knowing whether everyone living on one random block shares the same alignment. The answer is
"same" or "mixed". The block is never its own, and always has at least two residents.

**What the Surveyor knows:**
- A Marked good resident can register as evil, but only if Marked is on the script.
- There's no Red Herring.
- The block is random, not chosen.
- It was read before the game began, so nobody had been turned.
- It can still be poisoned: the Poisoner acts on the first night, before anyone learns anything.

## Reading "same"

- Everyone there is good, or everyone there is evil.
- All evil is only plausible on a two-person block, and unlikely even there. On three or more, "same" is close to
  a hard clearing of the block.
- No Marked resident misregistered.
- Or the Surveyor was poisoned on the first night, or is Delusional.

## Reading "mixed"

- At least one resident is evil.
- Or a Marked good resident registered as evil.
- Or the Surveyor was poisoned on the first night, or is Delusional.

On a two-person block it's sharp: it's one of the two.

## How a resident reads it

**R, good and not Marked, on "same":** the others on my block are good too. That holds unless the Surveyor is
poisoned, Delusional, or an evil bluffer.

**R, good and not Marked, on "mixed":**
1. Another resident is evil.
2. Another resident is Marked and misregistered.
3. The Surveyor is poisoned or Delusional.
4. The Surveyor is an evil bluffer.

On a two-person block, 1 and 2 point straight at the other resident. If R is Marked, R may be the cause.

## Choosing whom to read

It doesn't, and the player can't ask it to.

## Hiding and revealing

It holds one reading, and once that's out it has nothing more for the Demon to fear. So it's likely to reveal on
**day 1**. "Same" clears people, and "mixed" on a small block is close to an accusation.

## With other readings

*Strong, moderate and mild are Michael's intuition, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| "Mixed", and a resident seen out at night who claims a role that doesn't walk, or hasn't claimed | **Moderately:** they're the evil one. |
| "Mixed", and a resident seen out at night who claims a role that walks | **Weakly:** the same. |
| "Mixed" on a two-person block, and a good reading on one of them | **Strongly:** it's the other. |
| "Same", and an evil reading on a resident | One of the two readings is wrong or a lie. |
| A Dowser's 0 that includes a resident | **Moderately:** that resident is good. |
| "Mixed", and a Dowser's 1 or more that includes a resident | **Weakly:** they're one of the evil ones on that block. |

## When it's poisoned or Delusional

- **A broken answer is wrong three times in four** (Dec 7). When the Storyteller leans evil, it takes a block
  where everyone is good, if it can, and always calls it mixed. Any other block is still wrong three times in
  four (Dec 22).
- **It never clears evil's Demon frame** (Dec 12).

What the Storyteller chooses, and why, is in [storyteller.md](../design/storyteller.md#surveyor).

## Evil's side

The general rule applies: **no evil bluff clears the Demon frame**
(Dec 12).

**When the person it's framing shares a block with a teammate** (Dec 22):
- "Same" is allowed, and favoured if the Demon is the one living there: 65% "same" to 35% "mixed" on a block of three
  or more.
- If only those two live there, "mixed" is allowed, but avoided if the Demon is the teammate.

---

# Part 2. How it works today

## What the blocks look like

The town's four blocks are filled as evenly as possible: 2, 2, 2 and 1 residents in a town of seven, and 3, 3, 2
and 2 in a town of ten. That leaves two or three blocks to draw from with seven, and always three with ten.

This is what an honest Surveyor's block holds, with nobody Marked:

| | Town of seven | Town of ten |
|---|---|---|
| "Same", all good | 40% | 33% |
| "Same", all evil | 4% | 3% |
| "Mixed" | 57% | 64% |

So about 1 "same" in 12 is really two evil neighbours. None of the towns of ten had three evil on one block.

*Measured Dec 22 on 40 dealt towns of seven (seeds 100–139) and 56 of ten (100–127, 200–227), treating each good
soul in turn as the Surveyor. A small sample: read it as rough.*

## Making the reading

`generate_reading`, once, on the first night:

1. It draws one block at random, other than its own, with two or more residents.
2. Evil residents register as evil. A **Marked soul** does so 80% of the time when the Storyteller leans evil, 65%
   when it's neutral and 50% when it leans good. The first night leans evil on Balanced, so there it's always 80%.
3. "Same" if all of them register alike, otherwise "mixed".

**If the gift is broken:**

| Setting | The block | The answer |
|---|---|---|
| Spiteful | One where everyone is good, if there is one | An all-good block is always "mixed". Any other is wrong 75% of the time. |
| Balanced | The same 65% of the time (`LEAN_SHARE`), otherwise at random | The same |
| Friendly | At random | Wrong 75% of the time |

- **Overall** it's wrong 92% of the time on Balanced, 96% on Spiteful and 80% on Friendly (Quill, 50 dealt towns). Changed
  in #1285 (Michael, Dec 22); before, it was always wrong on the first two.
- **Last,** an answer that would clear evil's Demon frame is turned around, even if that makes it true. That's why these run
  a little over 75%.
- **The Mark plays no part** in a broken answer.

## Claiming the gift

A gift that reads only once has less to lose, so its holder is readier to claim (+0.3), and it has none of the
early holding back that a nightly gift has. With middling traits and no pressure, that comes to about 45% at the
day 1 meeting, 89% by day 2 and 99% by day 3. Worked out from the constants, not measured.

## How others take it

- **A reading thought broken** [counts as saying nothing](general_rules.md#how-far-people-trust-what-they-learn).
- **The judge** weighs which residents could be evil in each possible town. A Marked soul counts at 65%.
- **The reading is about everyone on the block,** though it names no one. A resident answers for it when the player
  presses them with it.
- **A nominee living on a "mixed" block** points at the others there, if they suspect any of them at least as much
  as the Surveyor. With one or two others they name them. With more, they say "It isn't me, so look among the
  rest". "Same" gives no such defence.
- **Someone living elsewhere** can come under suspicion from a "same": that block is most likely all good, so the
  evil must be somewhere else.
- **In the Workshop,** the player marks which residents registered as evil, and which did because they're Marked.

  How likely each person is to be evil after one reading. It was 33% before:

  | Reading | Marked on the script? | On the block | Elsewhere |
  |---|---|---|---|
  | "Same" | No | 24% | 40% |
  | "Mixed" | No | 40% | 29% |
  | "Same" | Yes | 29% | 35% |
  | "Mixed" | Yes | 35% | 31% |

  So both answers say much less when Marked is on the script. *Lantern, Dec 22: one hand-set town of seven, two
  residents on the block, and a listener who fully trusts the Surveyor.*

- **Its self-doubt** works as for any gift.
- **Hinting at its gift,** a Surveyor speaks of the town's affairs: "its streets, its quarrels and its whispers".

## Evil and the Surveyor

**Killing it.** From day 1 on, its claim is worth nothing to the Demon, since what it knows is already out. The 2.0
for a shared reading that points at evil never applies either, because the reading names no one. What's left is
what could draw a kill on anyone: public hostility to evil, living alone, luck and so on.

*Changing (Michael, Dec 22; decided, not live yet):* a spent gift takes 2 off, so a Surveyor who has claimed is less
likely to be killed than someone with no claim. The 2.0 goes for every role.

**Poisoning it.** Only the first night matters, and nobody has claimed by then, so the Poisoner hits it by luck.
After that its gift counts as spent, and it's picked only when nobody better is left (Michael, Dec 22; #1288).

**Taking it for Delusional.** Evil doesn't. It checks shared readings from the Seer, Dowser, Archivist and
Magistrate against what it knows, but not the Surveyor's.

**Bluffing it** (`generate_bluff_reading`). The lie is made on the first night, about a block a real Surveyor could
have drawn, in this order:

| When | Block | What it says |
|---|---|---|
| 60% of the time, if the person it's framing lives on a block it can use | Theirs | "Mixed" if everyone there is good. If a teammate lives there too, "mixed" 65% of the time and "same" 35%. |
| Otherwise, half the time, if a teammate lives on a block it can use | The teammate's | "Same" |
| Otherwise | At random | Either, on a coin flip |

- **Whom it frames** is the Minion frame, since more than five are alive on the first night.
- **About a quarter to a third of these come out true:** 24% in a town of seven and 30% in a town of ten.
- **Then it checks itself,** as a Seer bluffer does. The only other version it can offer is the opposite answer on
  the same block.
- **A bluffer who switches to Surveyor later** makes up its first-night reading then.

**Faking a dead Surveyor.** An evil Medium can invent a late Surveyor's reading. If the Demon has been named, half
the time it says "same" about the Demon's block. Otherwise it says "mixed" about the block of whoever it's framing,
or "same" about a random block if it can't use that one.

## The values

`sim/tuning.gd` is the source of truth. These are as of `37c293fd`. The odds in its bluff (60%, 35% and the coin
flips) are written into `surveyor.gd`, not in `tuning.gd`.

| Constant | Value | What it does |
|---|---|---|
| `Roles.ONE_SHOT_GIFT_CLAIM` | 0.3 | How much readier a once-only gift is to be claimed |
| `Storyteller.SEER_BROKEN_WRONG` | 0.75 | How often a broken Surveyor is wrong, except on an all-good block when the Storyteller leans evil. Shared with the Seer, Magistrate and Registrar. |
| `Storyteller.LEAN_SHARE` | 0.65 | How often a broken Surveyor gets an all-good block on Balanced |
| `Setup.MARKED_CHECK_CHANCE` | 0.65 | A Marked soul registering, for the judge |
| `Storyteller.MARKED_CHECK_EVIL`, `MARKED_CHECK_GOOD` | 0.8, 0.5 | A Marked soul registering when the Storyteller leans |
| `Evil.KILL_SPENT_INFO_CLAIM` | 0.0 | What its claim is worth to the Demon from day 1 |

**Tests:** it has no suite of its own. `test_roles_official`, `test_block_reading_subjects`,
`test_storyteller_batch3` and `test_storyteller_demon_frame` cover parts of it.

---

# Part 3. Where they differ

| | Should | Does today | Who |
|---|---|---|---|
| 1 | No evil bluff clears the Demon frame (Dec 12) | A Surveyor bluff can. The check that stops other bluffs doesn't understand "same" and "mixed"; only the broken gift has its own. In my sample, 7% of first drafts in a town of seven and 4% in a town of ten cleared the frame, and the check caught none. A liar's later self-check could still change some. An invented dead Surveyor's reading isn't covered either. Beadle confirmed it, and the fix is in #1291, not merged yet. | Beadle |
| 2 | Likely to reveal on day 1 | About 45% at the day 1 meeting with middling traits, so slightly more often day 2. Reveal timing for every role is deferred to an overhaul. | Michael |
| 4 | The judge assumes 65% for every reader, whatever the Storyteller's setting (Michael, Dec 6; confirmed for the Surveyor, Dec 22) | As ruled. The real rate for the Surveyor is 80% on Balanced and Spiteful, and 50% on Friendly, because it only reads on the first night. So people underrate the Mark as the reason for a "mixed" on Balanced and Spiteful, and overrate it on Friendly. Accepted: matching the real rate would tell the town which setting is on. | Nobody |
| 5 | With the framed person and a teammate on one block, "same" is favoured when the Demon lives there (65% to 35% on a block of three or more). On a two-person block, "mixed" is avoided when the teammate is the Demon (Michael, Dec 22) | "Mixed" 65% of the time and "same" 35%, whoever the teammate is. Decided, not built yet. | Beadle |

*Row 3, on a broken Surveyor always being wrong, is built (#1285).*
