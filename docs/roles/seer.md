# Seer

**Status:** Michael has read it (Dec 22, 2026), and his comments are in. Beadle has checked
behaviour and evil's side, Quill the Storyteller and broken readings, and Lantern the judge. Row 3 of Part 3 is untested
for its beliefs.
Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated.
- **Part 2 is how it works today,** read from the code at `a8bf2917` (Dec 22).
- **Part 3 is where the two differ.** Nothing there has been settled in either direction.

The rules every role shares are in [general_rules.md](general_rules.md).

| | |
|---|---|
| **Side and kind** | Good; information, every night |
| **In game** | "Each night, picks two people and learns if either is the Demon. One good soul reads falsely as the Demon." |
| **Walks at night** | No |
| **Code** | `sim/roles/seer.gd`; values in `Tuning.Roles.SEER` |
| **On a script** | At most one of the Seer and the Augur |

---

# Part 1. How it should work

*Michael, Nov 21, unless another date is given.*

## The reading

Each night the Seer chooses two people. If either registers as the Demon, it learns "One of those two
people is the Demon". Otherwise it learns "Neither of those two people is the Demon".

- **The Red Herring:** one good person, other than the Seer, registers as the Demon to this ability.
  They're drawn once and stay the same all game.
- **Minions** don't register. A Scion doesn't until its ability has triggered.
- **What the Seer knows:** that a Red Herring exists, but not who. That a Marked soul can register as the
  Demon, but only if Marked is on the script.

## Reading a "yes" on A and B

This is how the Seer reads it, and how anyone who trusts the Seer should.

- A is the Demon, or B is.
- One of them is the Red Herring.
- One of them is Marked and misregistered.
- The Seer was poisoned that night, or is Delusional.
- More than one of these can be true: the Demon and the Red Herring can be in the same pair.

**A doubted "yes" doesn't mean a turned gift** (Dec 9). The Red Herring is part of the gift, so every Seer
has reason to doubt a "yes". It says what it makes of the pair instead.

## Reading a "no" on A and B

- Neither is the Demon.
- Neither is the Red Herring.
- If either is Marked, they didn't misregister.
- Or the Seer was poisoned or is Delusional, and one or both would have registered.

A "no" says nothing about Minions.

## How a person named reads it

**A, good and not Marked, named in a "yes":**
1. B is the Demon.
2. B is the Red Herring.
3. B is Marked and misregistered.
4. I'm the Red Herring.
5. The Seer is poisoned or Delusional.
6. The Seer is an evil bluffer, lying.

If A is Marked, A may have misregistered, though B may still be the Demon or the Red Herring.

**A, named in a "no":** B isn't the Demon, and neither of us is the Red Herring. That holds unless the Seer is
poisoned, Delusional or lying.

## Choosing whom to look at

- **The first night:** essentially at random.
- **Later nights:** the people it most suspects of being the *Demon*, not just of being evil.
- **After a "yes":** check again, pairing one of the two, 50/50, with someone fresh or someone it trusts as
  good. This narrows down who triggered it. How well it does this depends on Insight.
- **Only when its top suspect is in that pair** (Nov 22). Otherwise it reads its top suspect.

## Hiding and revealing

- **Hide until it has at least two readings.** It's a major threat to the Demon, and a prime target once
  revealed. Waiting too long risks dying before its information is out. Aim for around day 2.5.
- **Pass a reading on quietly** through someone it trusts (widened to every good role, Nov 28).
- **Seek protection before revealing,** from the player or a known Warden.

## With other readings

*Strong, moderate and mild are Michael's intuition, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| Two "yes" readings that share A | **Strongly:** A is the Demon, the Red Herring or Marked. **Moderately:** the Seer isn't Delusional. |
| A "yes", and an evil reading on one of the pair | **Moderately:** that person is the Demon or Marked. |
| A "yes", and a good reading on one of the pair | **Moderately:** the *other* is the Demon or Marked. |
| A "yes", and both of the pair cleared | **Mildly:** the Seer's reading was tampered with, the other reader is an evil bluffer, or a Marked soul misregistered. |
| A "yes" on someone seen out at night, with no Hexer on the script | **Mildly:** that person is the Demon. Stronger if they haven't claimed a gift that walks. |

## When it's poisoned or Delusional

A broken Seer is wrong most of the time, but not always, so the answer can't simply be inverted (Dec 6).
A broken reading never clears evil's Demon frame (Dec 12).

What the Storyteller chooses, and why, is in [storyteller.md](../design/storyteller.md#seer).

## Evil's side

- **No evil bluff clears the Demon frame** (Dec 12).
- **A made-up "yes" points at the Demon frame** (Dec 11–12).
- **Evil doesn't take a Seer for Delusional over a false "yes",** since the Red Herring explains it. Only a
  false "no" gives a Delusional Seer away. (From Codex's review of #1180, built with Michael's Dec 20
  rule.)
- **A Seer bluffer doubts its own "yes" aloud now and then,** as an honest Seer might (Dec 9).

---

# Part 2. How it works today

## Making the reading

`generate_reading`:

1. The Demon in the pair gives a "yes". So does the Red Herring.
2. A **Marked soul** in the pair gives a "yes" 65% of the time, 80% when the Storyteller leans evil, 50% when
   it leans good.
3. **If the gift is broken,** the answer is then flipped 75% of the time (`SEER_BROKEN_WRONG`). When the
   Storyteller leans evil there's no luck in it:
   - the Demon in the pair always reads "no";
   - otherwise, the Red Herring or a Marked soul in it always reads "yes";
   - with none of them, it stays wrong 75% of the time.
4. **Last,** a broken "no" becomes a "yes" if evil's Demon frame is in the pair.

**The Red Herring** is chosen once the deal is done. The order of what helps evil most is: a night-walker or
the Unrequited, then an ongoing gift or the Ill-Omened, then a first-night gift, with the Martyr last. How
that order is used depends on the player's Storyteller setting:
- **Spiteful** always takes the best for evil.
- **Balanced** does so 65% of the time (`SETUP_LEAN_SHARE`). Otherwise it's an even draw among the good.
- **Friendly** always takes the *worst* for evil, so it's the Martyr whenever there is one. Quill dealt 200
  cases with a good Seer and a Martyr, and it was the Martyr in all 200 (against 14 on Balanced and none on
  Spiteful).

*Changing on Friendly (Michael, Dec 22, who also approved these weights; built in #1279, not merged yet):* a weighted draw replaces "the worst for
evil" (`Storyteller.RED_HERRING_GOOD_WEIGHTS`). Balanced and Spiteful stay as they are.

| Weight | Who |
|---|---|
| 1.0 | Clerk, Archivist, Surveyor, Rumormonger, Psychologist |
| 0.5 | The Martyr, and everyone not listed here. The Lamplighter is here because it walks. |
| 0.15 | Night Watch, Dowser, Confessor |

Someone Unrequited or Ill-Omened is never above 0.5. That and the Lamplighter were Quill's small calls.

## Choosing the pair

`pick_targets`, in this order:

| Step | When | What it does |
|---|---|---|
| 1 | The player asked and it agreed | Looks where asked. If given one name, it adds its own likeliest Demon. |
| 2 | The first night, or fewer than three others alive | Two at random. |
| 3 | A scattered night | Two at random it hasn't checked; failing that, two it hasn't cleared. |
| 4 | An open "yes" with its top suspect in it | That suspect again, beside someone fresh or someone it trusts, on a coin flip. |
| 5 | Insight 0.6 or more, with two "yes" readings on its top suspect | Settled on them: looks at two fresh people. |
| 6 | Otherwise | Its top suspect, plus someone unchecked if its Insight is 0.6 or more, else anyone. |

- **How often it scatters:** a focused night happens 30% of the time plus half its Insight. So a dull Seer
  (Insight 0.2) focuses 40% of nights, a middling one 55% and a sharp one (0.8) 70%.
- **"Top suspect" means likeliest Demon:** its belief that someone is evil, times the chance they're the
  Demon if so (`demon_ranked`). People its own "no" has cleared go last.
- **It avoids a pair it has already read** when choosing for itself.

## When the player asks

The Seer agrees by a weighted roll. At middling trust (0.5), roughly:

| The request | Agrees |
|---|---|
| An ordinary one | 69% |
| Names its top suspect | 88% |
| Names someone it trusts at 0.7 or more | 45% |
| Names only people it has already looked at | 40% |

When it refuses, it may name who it would rather look at.

## Claiming the gift

It uses the timing every ongoing information gift shares; nothing is special to the Seer. For a Seer with
middling traits and no pressure, the chance it claims at a given meeting is about 5% on day 1, 35% on
day 2 and 86% on day 3.

- **Sooner** with pressure, an open nature, or four or fewer alive.
- **At once** if someone else claims to be the Seer.
- **Not yet** if it has promised to tell the player first.
- **Quietly:** before it claims, it may pass a reading to someone it trusts at 0.7 or more, 35% of the time,
  or about 53% when the reading points at its suspected Demon.

*Last measured Nov 21, over 80 games: a good Seer claimed on day 2.1 on average. It hasn't been measured
since.*

## What it says about a "yes"

When a claimed Seer tells a "yes" at the meeting (`_seer_yes_aside`):

- **"I'm not sure either of them is the Demon,"** if it puts both under 20%.
- **"I think it's X,"** if it puts X at 40% or more, and at least twice the other. That counts as its
  accusation for the meeting.
- **Otherwise** it gives the reading plain.
- **Later:** once a game, it can take back a "yes" it no longer believes.

A doubted "no" can only mean a broken gift, so that's when it says its gift may have been turned.

## How others take it

- **A reading thought broken** [counts as saying nothing](general_rules.md#how-far-people-trust-what-they-learn).
- **The judge** weighs every possible Red Herring evenly, rather than guessing at one. That includes anyone the
  Revenant's curse has since turned. A Marked soul counts
  at 65%. If a hanged soul may have been the Demon and a Scion risen since, it weighs that too.
- **A "no" rules out the Demon, not evil.** For anyone who believes it, both people's chance of being the *Demon*
  falls to almost nothing. Their suspicion falls too, but only by the part that came from maybe being the
  Demon. The chance that they're a Minion stays.
- **The Seer's own "no"** marks both people as cleared. They drop to the back of its picks, and it's less
  ready to nominate them.
- **A nominee named in one "yes"** points at the other of the pair, if they suspect the other at least as
  much as the Seer. Otherwise they say the Seer lied or its gift was turned.
- **A nominee named in two or more** uses the Red Herring defence: "…keeps finding me because I'm the one
  soul the Seer always misreads."
- **In the Workshop,** the player says what explains a "yes": the Demon, the Red Herring or Marked, and who.
- **Hinting at its gift,** a Seer can speak of night sight, reading people or searching.

## Evil and the Seer

**Killing it.** A public Seer claim is worth 4.0 to the Demon: 3.0 for an information gift and 1.0 for one
that can identify evil. Only a claimed Night Watch is worth more, at 4.5. A shared reading that points at evil
adds 2.0.

**Sparing it.** Evil may leave a Seer alive because:
- the Seer is evil's Demon frame, and a murder would all but prove them good;
- it takes the Seer for Delusional, after a false "no" with no other explanation;
- it's keeping the Seer poisoned. That needs a Poisoner, and either a reading that came out wrong while
  poisoned or two that only cleared good people. Then it's a coin flip whether evil commits to it.

**Poisoning it.** The same 4.0 and 2.0 apply, plus some luck. Once evil has committed to keeping the Seer
poisoned, that adds another 4.0.

*Changing (Michael, Dec 22; built, not merged yet):* for the Poisoner, a shared reading that points at evil no
longer counts, nor does accusing or voting against evil in public. Both still count for the Demon's kill.
Someone the poison would do nothing to is picked only when nobody else is left: a spent gift, or someone evil
takes for Delusional. The other values may still move.

**Bluffing it** (`generate_bluff_reading`):

| Night | What the bluffer says |
|---|---|
| The player asked, and it agreed | The pair asked for: "yes" if the Demon frame is in it, else "no". |
| The first night, then nights 1, 3, 5 (the first is night 0), and every night once five or fewer are alive | "Yes" on the Demon frame and someone good. |
| Other nights, 40% of the time | "No" on a teammate and someone good. |
| Other nights otherwise | "No" on two people who don't matter to evil. |

- **Then it checks itself.** It can swap or hold back a reading that would clear the Demon frame, contradict
  its own story, pile onto someone the town already suspects plenty, or give itself away.
- **Speaking up:** it names the Demon frame when they're in the pair. When they aren't, it voices doubt 15%
  of the time.
- **A lone evil bluffer** never puts itself in its own pair.

**Faking a dead Seer.** An evil Medium can invent a late Seer's reading. If the Demon has been named, half
the time it clears them. Otherwise it points at someone innocent the Seer had already read "yes", or at
evil's frame.

## The values

`sim/tuning.gd` is the source of truth. These are as of `a8bf2917`.

| Constant | Value | What it does |
|---|---|---|
| `SEER.focus_base`, `focus_insight_scale` | 0.3, 0.5 | How often a night is focused, not scattered |
| `SEER.sharp_insight_threshold` | 0.6 | Insight needed to settle after two "yes" readings, and to pair with someone unchecked |
| `SEER.req_already_wondering`, `req_doubting_friend`, `req_already_looked` | 0.3, −0.25, −0.3 | What sways it when the player asks |
| `SEER.bluff_clear_mate_prob` | 0.4 | How often a bluffer clears a teammate on a free night |
| `Storyteller.SEER_BROKEN_WRONG` | 0.75 | How often a broken Seer is wrong. The Surveyor, Magistrate and Registrar share it. |
| `Storyteller.SETUP_LEAN_SHARE` | 0.65 | How often a setup choice, such as the Red Herring, follows the lean on Balanced |
| `Setup.MARKED_CHECK_CHANCE` | 0.65 | A Marked soul registering, for the judge and under a neutral lean |
| `Storyteller.MARKED_CHECK_EVIL`, `MARKED_CHECK_GOOD` | 0.8, 0.5 | The same when the Storyteller leans |
| `Meeting.SEER_YES_DOUBT_BELOW`, `SEER_YES_NAME_FROM` | 0.2, 0.4 | When it doubts a "yes" aloud, or names someone |
| `Meeting.SEER_YES_BLUFF_DOUBT` | 0.15 | How often a bluffer doubts its own "yes" |
| `Evil.KILL_INFO_CLAIM`, `KILL_IDENTIFIER_BONUS` | 3.0, 1.0 | What its claim is worth to the Demon and Poisoner |
| `Roles.ONGOING_INFO_EARLY_CLAIM`, `ONGOING_INFO_CLAIM_D2` | −0.4, −0.2 | Holding back on days 1 and 2. Shared by every ongoing gift. |

**Tests:** `test_seer_targets`, `test_seer_yes_aside`, `test_agency_s8_seer_door`, `test_marked_role_weight`.

---

# Part 3. Where they differ

| | Should | Does today | Who |
|---|---|---|---|
| 1 | Reveal around day 2.5, once it has two readings | Uses the shared day-by-day timing and never counts its readings. Michael deferred this to an overhaul of every role's timing (Nov 21). | Michael |
| 2 | Look for protection before revealing | Not built, Beadle confirms. It's in the backlog, decided in direction. | Beadle |
| 3 | A "no" leaves room for poison or Delusion | Its picks and nominations treat both people as cleared for the rest of the case, even if it later doubts its gift (Beadle confirms, for nominations). Its beliefs do leave room. | Lantern, Beadle |
| 4 | Later nights go to its likeliest Demon | Between 30% and 70% of nights are scattered, depending on Insight. Michael was fine with Insight gating the recheck after a "yes"; I found no ruling on ordinary nights. | Michael |
| 5 | Prefer a Red Herring who isn't Marked (storyteller.md) | The choice ignores Marked. Michael's later list (Dec 6) doesn't mention it either, so Quill reads the list as what stands. A small change if Michael still wants it. | Quill |
| 6 | A "no" says nothing about Minions, so it shouldn't make the Seer slower to nominate (Michael, Dec 22) | The Seer is a flat 20 points less ready to *nominate* anyone it has cleared, even someone it suspects of being a Minion. Its beliefs don't do this. Decided: this is being removed. | Beadle |
| 8 | On Friendly, weight the Red Herring heavily against the most powerful roles (Night Watch, Seer, Dowser and the like). The Martyr is fine sometimes; otherwise prefer first-night roles, or "soft" information like the Psychologist (Michael, Dec 22). | It's always the Martyr if the town has one, so a player who knows there's a Martyr knows the Red Herring. Quill found it. The weighted draw is built in #1279, not merged yet. | Quill |

*Row 7, on a Red Herring turned by the Revenant's curse, is gone: Lantern tested it, and the judge still counts
them.*
