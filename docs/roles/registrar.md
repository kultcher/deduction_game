# Registrar

**Status:** first draft, for Michael's comments (Dec 25, 2026). Not checked by the leads yet. Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated. How people should *read* it was never written up for the Registrar, so the
  sections marked *(proposed)* are mine, following the Seer and the Confessor.
- **Part 2 is how it works today,** read from the code at `ea4a55f4` (Dec 25).
- **Part 3 is where the two differ,** and what I'd ask Michael.

The rules every role shares are in [general_rules.md](general_rules.md).

| | |
|---|---|
| **Side and kind** | Good; information, on the first night and every night after |
| **In game** | "Starts knowing three roles on the script (at most one minion, never the Demon), at least one of which is in play. Each night from night 1, checks one person and learns if they hold one of those roles." |
| **Walks at night** | No |
| **Code** | `sim/roles/registrar.gd` (the gift and evil's bluff); the judge's side in `RegistrarMatches` (`workshop/cs/RoleConstraints.cs`) |
| **On a script** | Not on the default one, so it only turns up on other scripts. |

---

# Part 1. How it should work

## The reading

**The register.** On the first night it learns three roles from the script. At least one is in play. At most one is a Minion, and none is the Demon or the
Registrar. The list never changes.

**The checks.** Each night after that, it checks one living person: "They hold one of those roles", or "They hold none of those roles". It doesn't learn
which one.

- **A Marked person** may register as the Minion, if there's one on the register (Dec 6).
- **Poison and Delusion spoil only the checks.** The register itself is always sound.
- **The register never leans** good or evil (Dec 7).

## Reading the register *(proposed)*

- At least one of the three is really in play. That helps whoever claims one of them, a little.
- If a Minion is listed, it may not be the one in play.
- If none of the three can be in play, the Registrar is an evil bluffer. A real register is never wrong.

## Reading "yes" on A *(proposed)*

**If all three roles are good:**
- A holds one of them, and so is good.
- Or the Registrar was poisoned that night, or is Delusional.
- Or it's an evil bluffer, usually backing a teammate's claim.

A Marked person can't cause this one, because there's no Minion for them to register as.

**If a Minion is listed:** as above, or A is that Minion, or A is Marked. What A claims settles which is likeliest. If they've long claimed one of the two good roles, it backs
them. If they claim something else, it points at the Minion.

## Reading "no" on A *(proposed)*

- A holds none of the three, and isn't the listed Minion.
- If A claims one of them, A is lying, or the Registrar was broken or is an evil bluffer.
- Otherwise it says little. **The Demon always reads "no",** so it clears nobody.

## How a person named reads it *(proposed)*

A, good, knows their own role, so they can usually tell at once whether a check was right.
- **Right:** the gift was working that night, or a bluffer is blending in. A should trust the Registrar a little more.
- **Wrong:** the Registrar was poisoned that night, is Delusional, or is lying. If A is Marked and a Minion is listed, A may have caused a false "yes".

The same goes for the register. Anyone holding a listed role knows that much of it is true.

## Choosing whom to check *(proposed)*

1. **Whoever the player asks for,** if it agrees.
2. **Someone claiming a role on its register.** That's where a check says most, either way.
3. **Its top suspect,** if a Minion is listed.
4. **With no Minion listed,** someone it's unsure about, since a "yes" clears them outright.

## Hiding and revealing *(proposed)*

- **It holds back early,** like the Seer. A claimed Registrar is worth killing, and each night adds a check.
- **Sharing the register has a cost.** It warns evil which claims can be tested.

## With other readings *(proposed)*

| Together | Suggests |
|---|---|
| "Yes" on A, who claims a listed good role | **Moderately:** A is telling the truth. A listed Minion weakens it. |
| "No" on A, who claims a listed role | **Strongly:** one of the two is lying or broken. |
| "Yes" on two people, and only one listed role is unclaimed | **Moderately:** one of the checks was broken, or one of them is the listed Minion. |
| "Yes" on A with a Minion listed, and an evil reading on A | **Strongly:** A is that Minion, or Marked. |
| The Registrar on a [Coroner's](coroner.md) list | The Registrar is real, and checked the dead person on a night its gift worked. |

## When it's poisoned or Delusional

- **A check is wrong three times in four** (Dec 7), so it can't simply be turned round.
- **Leaning evil, it incriminates a good claimant whenever it can** (Dec 7).
- **It never clears evil's Demon frame** (Dec 12).

What the Storyteller chooses, and why, is in [storyteller.md](../design/storyteller.md#registrar).

## Evil's side

- **A bluffer sometimes calls a good claimant a liar** instead of confirming them (Dec 7). It does so when they threaten evil and the town already doubts them, and never when
  another Registrar could check.
- **No evil bluff clears the Demon frame** (Dec 12).

---

# Part 2. How it works today

## Making the register

Half the time a Minion is listed, drawn from all the script's Minions, whether in play or not. The rest are good roles. If that Minion isn't in play, or none is
listed, one of the good roles is drawn from those that are. The remaining places are filled at random. The order is shuffled, so it gives nothing away.

## Making a check

**Whom,** in this order:
1. Whoever the player asked for, if it agreed.
2. The most suspected person it hasn't checked who publicly claims a listed role.
3. With a Minion listed and Insight of 0.45 or more, its top suspect it hasn't checked.
4. Otherwise, one of its top three it hasn't checked, at random.

Once it has checked everyone alive, it starts again with its suspects.

**A Marked person** who'd read "no" reads "yes" instead 65% of the time, if a Minion is listed. It's 80% when the Storyteller leans evil, and 50% when it leans good.

**If the gift is broken,** and the Storyteller isn't leaning evil, the answer is wrong 75% of the time. Leaning evil, it depends on whom it checked:

| Who | The answer |
|---|---|
| Good, claiming a listed role | "No" |
| Good, claiming another role | "Yes" |
| Good, claiming nothing | "Yes" if a Minion is listed, otherwise "no" |
| Evil, with a bluff on the register | "Yes" |
| Any other evil person | "No" |

A broken "yes" on evil's Demon frame becomes "no" when no Minion is listed.

## Claiming the gift

The same shared timing as the [Seer](seer.md#claiming-the-gift): with middling traits and no pressure, about 5% at the day 1 meeting, 35% on day 2 and 86% on day 3. It
claims at once if someone else claims to be the Registrar.

The hints it can give are "a gift of official business", "a gift of true callings" and "a searching gift".

## How others take it

- **The judge weighs the register and the checks together:** whether the roles could be dealt so that at least one is in play, everyone who read "yes" holds one, and nobody
  who read "no" does.
- **A false "yes" through a Marked person** counts at 65%, once for each night they were checked.
- **A "yes" about the Scion stays true after it rises** (Michael, Dec 25; #1463).
- **A broken Registrar's register still counts.** Only its checks are doubted.
- **Someone told "yes" about themselves** trusts the Registrar more if they hold a listed role. If they don't, they know it was false (Dec 8).
- **The Registrar itself** is slower to nominate anyone it cleared with a "yes" on an all-good register.

## Evil and the Registrar

**Killing and poisoning it.** A claim is worth 3.75: 3.0 for an information gift, and 0.75 more for a Registrar.

**Keeping it poisoned.** Evil doesn't consider this for a Registrar.

**Choosing around its register.** Evil dropping a Lamplighter bluff leaves roles on a register it has heard until last.

**Bluffing it.** It makes up a register on the first night and keeps it. 60% of the time that includes a Minion from the script. It adds a teammate's bluff, then fills
up with good roles at random. Each night it takes the first of these that fits, and checks each person only once:

| Whom it checks | What it says |
|---|---|
| Evil's scapegoat, if they claim a listed role | "No": the claim looks false |
| Evil's scapegoat, if a Minion is listed | "Yes" |
| A good claimant of a listed role who is worth discrediting | "No" |
| 45% of the time, a teammate whose bluff is listed | "Yes" |
| Someone at random | "Yes" if they're good and claim a listed role, otherwise "no" |

**When asked to check someone,** it goes along with it:
- the scapegoat reads "yes" if a Minion is listed;
- a teammate reads "yes" if their bluff is listed;
- a good claimant of a listed role is confirmed or called a liar, as below;
- anyone else reads "no".

**Whether to call a claimant a liar** weighs how much they threaten evil, whether a reading of theirs names one of evil, how much the town doubts them and the bluffer's own
Confidence, less how much the town suspects the bluffer.

*Beadle, Dec 8: in 40 ten-person games with no player, it would have called such a claimant a liar on 7 of 22 days. In 20 more games, none of its 52 checks landed on one. So it mostly
comes up when the player asks.*

**Faking a dead Registrar.** An evil Medium can invent a late Registrar's check that points at evil's scapegoat.

## The values

`sim/tuning.gd` is the source of truth. The 50% and 60% chances of a Minion, and the bluffer's 45%, are written into the code.

| Constant | Value | What it does |
|---|---|---|
| `Storyteller.SEER_BROKEN_WRONG` | 0.75 | How often a broken check is wrong. The Seer, Surveyor and Magistrate share it |
| `Setup.MARKED_CHECK_CHANCE` | 0.65 | A Marked person registering, for the judge and under a neutral lean |
| `Storyteller.MARKED_CHECK_EVIL`, `MARKED_CHECK_GOOD` | 0.8, 0.5 | The same when the Storyteller leans |
| `Roles.REGISTRAR.public_threat_bonus` | 0.75 | What a Registrar's claim adds for the Demon and Poisoner |
| `Roles.REGISTRAR.bluff_incriminate_min` | 1.0 | How strong the case must be to call a claimant a liar |

**Tests:** `test_registrar_incriminate`, `test_roles_official`, `test_storyteller_batch3`.

---

# Part 3. Where they differ

Nothing Michael has ruled on differs from the code. These are gaps I found, with what I'd do.

| | Question | Today | I'd suggest |
|---|---|---|---|
| 1 | What should a bluffer say when **asked** to check the scapegoat, if they claim a listed role and a Minion is listed too? | "Yes", which backs their claim as much as it frames them. When it checks them unasked, it says "no". | "No" both times. |
| 2 | May a bluffer's register be one that can't be true? | Yes. By my estimate, none of its three roles is in play about 2 times in 5 in a town of seven, and 1 in 5 in a town of ten. | Leave it. Evil can't know what good was dealt, and it's a fair way to be caught. |
| 3 | Should evil keep a Registrar poisoned, as it can a Seer or a Confessor? | No. | Leave it. Evil can judge only some of its checks, and the Registrar is the weaker gift. |
| 4 | With no Minion listed, whom should it check? | One of its top three suspects, at random. The Demon always reads "no", so checking strong suspects mostly says little. | Someone in the middle, where a "yes" would clear them. |
