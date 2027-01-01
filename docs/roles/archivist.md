# Archivist

**Status:** Michael's comments are in (Dec 27, 2026). Not checked by the leads yet. Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated. How people should *read* an Archivist was never written up, so the sections marked
  *(proposed)* are mine, following the Clerk and the Seer.
- **Part 2 is how it works today,** read from the code at `71eb17c4` (Dec 26). I read the code; I didn't run any games.
- **Part 3 is where the two differ.**

The rules every role shares are in [general_rules.md](general_rules.md).

| | |
|---|---|
| **Side and kind** | Good; information, on the first night only |
| **In game** | "Starts knowing that one of two people is a particular minion." |
| **Walks at night** | No |
| **Code** | `sim/roles/archivist.gd` (the gift and evil's bluff); the Marked's part in the judge in `ArchivistMarkedWeight` (`workshop/cs/RoleConstraints.cs`) |
| **On a script** | On the default one |

---

# Part 1. How it should work

## The reading

On the first night it learns one Minion role and two people: "One of Agnes and Bart is the Poisoner." It doesn't learn which.

- **A Marked person may register as the Minion.** Then neither of the two is one. The role named is usually one that's really in play, and now and then any Minion
  from the script (Dec 4).
- **The other person can be anyone,** the Demon included. The Demon should turn up only rarely, but never be ruled out, or an Archivist's pair would clear people of being
  the Demon.
- **An Unrequited Archivist's pair never names their beloved** (Michael, Dec 27; playtest 76676), and in a town with one Minion that's never whom they love.
- **The Storyteller chooses** the pair. Leaning evil, it generally names no evil person at all (Dec 6). If a night-walking Minion was dealt, at least one of the
  pair is a good person who walks.
- **The Revenant is named a quarter as often** as other Minions (Dec 7), because people are afraid to hang whoever is named as it.
- **The Martyr is rare** in either seat, about a tenth as likely as anyone else. That holds for broken readings too (Dec 10).

## Reading "one of A and B is the Poisoner" *(proposed)*

- One of them is the Poisoner, and so is evil. **Nothing is said about the other.**
- Or one of them is Marked and registered as a Minion. Then neither needs to be evil.
- Or the Archivist was poisoned on the first night, or is Delusional.
- Or the Archivist is an evil bluffer, pointing at someone innocent.

It says nothing about who the Demon is. If A turns out to be the Demon, B is still a suspect for the Minion.

**The Poisoner is probably in play,** whoever holds it. Even a Marked person usually registers as a Minion that was really dealt.

## How a person named reads it *(proposed)*

**A, good and not Marked:**
1. B is the Poisoner.
2. B is Marked and registered as one.
3. The Archivist was poisoned or is Delusional.
4. The Archivist is an evil bluffer.

So A's first thought is B, unless A already trusts B more than the Archivist.

**A, good and Marked:** "it may have been me." A has far less reason to suspect B, and saying so would help the town, at the cost of admitting the Burden.

**A, whose gift the Demon wants dead,** has a hard choice: name the gift to escape suspicion, or let the suspicion stand. That's the point of an evil lean's pair.

## Choosing whom to read

It doesn't, and the player can't ask it to.

## Hiding and revealing *(proposed)*

**When it reveals (Michael, Dec 29):** Day 1 or 2, leaning to day 1. See [reveal_timing.md](../design/reveal_timing.md). Built in `sim/reveal_timing.gd`.

- **It has little to lose.** Once its reading is out, the Demon has no reason to come for it. So it's likely to reveal on day 1.
- **It has more reason to speak early than the Clerk.** Its reading accuses someone, and the town can use that from the first meeting.

## With other readings *(proposed)*

*The strengths are my guesses, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| A is proven good | **Strongly:** B is the Poisoner, if nobody Marked is in the pair and the Archivist is trusted. |
| A Seer's "yes" on A, with the Archivist naming A and B | **Mildly:** A is evil. If A is the Demon, B may still be the Minion. |
| A Clerk's pair that includes A | **Mildly:** if A holds that good role, it's B. |
| A hanged A, whom a Gravedigger finds to be the Poisoner | **Strongly:** the Archivist was right, and B is unproven. |
| A hanged A, whom a Gravedigger finds to be good | **Moderately:** B is next, or one of them was Marked. |
| Someone claims to be Marked, and is in the pair | **Moderately:** neither need be evil. An evil person in the pair could say so too. |
| Signs of poisoning, when the Poisoner is named | **Mildly:** the role named is right, whoever holds it. |
| The Archivist on a [Coroner's](coroner.md) list | The Archivist is real, its gift worked, and the dead person was one of its pair. |

## When it's poisoned or Delusional

- **Neither person is that Minion.**
- **Leaning evil, it names two good people,** and above all those whose gifts make them worth killing if they speak up.
- **Otherwise, one time in three, one of the two is evil:** the Demon, or a Minion with a different role. So nobody who works out that it was broken can be sure both are good
  (Dec 27).

What the Storyteller chooses, and why, is in [storyteller.md](../design/storyteller.md#archivist).

## Evil's side

- **A bluffer names evil's Minion frame,** the person evil wants taken for a Minion (Dec 12), beside someone good.
- **It rarely says "the Revenant":** about one time in ten when another Minion is in play (Dec 27). People are afraid to hang whoever is named as it, so the lie protects the person
  evil is framing. But if it never said so, a town would know that an Archivist who does is honest. (Michael first said never, earlier the same day.)
- **About two times in three, it names a Minion that isn't in play** (Dec 27), so its lie doesn't tell the town which Minion to look for. It's "very hard to catch and prove
  meaningfully", so evil is unlikely to be punished for it.
- **An idea for later** (Dec 27; in BACKLOG_EXPLORATION.md, not cleared): naming the Demon or another Minion as the Revenant, to make the town afraid to hang them.
- **Evil never takes an Archivist for Delusional while Marked is on the script** (Dec 22). A false reading could just as well be the Mark's doing.
- **When a real Archivist names a Minion and an innocent,** evil is drawn to framing the innocent as the Minion (Dec 12).

---

# Part 2. How it works today

## Making the reading

**Working gift.** The Storyteller first settles whether a Marked person registers: 65% of the time, 80% leaning evil and 50% leaning good. Then it picks the "Minion" from the
real Minions, and the Marked person if they registered. The other person comes from everyone left.

| Lean | The one named as the Minion | The other person |
|---|---|---|
| Evil | The Marked person, if they registered. Otherwise a real Minion | A good person: best of all one who walks when a night-walking Minion was dealt, then one whose gift reads every night |
| Good | A real Minion | Someone evil |
| Neutral | Any of them | Anyone |

With the Storyteller on its usual setting, a lean decides about two choices in three. The rest are drawn evenly. The order of the pair is shuffled.

If the Marked person is the one named, the role is a Minion's that's really in play three times in four, and otherwise any Minion's from the script.

**Broken gift.** Leaning evil, it names two good people, chosen as the partner is above. Otherwise it names two good people two times in three, and one time in three one of them is
evil instead: the Demon, or a Minion whose role isn't the one named, each as likely. Neither of the two is ever the Minion it names. Leaning evil, and about half the time otherwise, that's a Minion really in
play; the rest of the time it's any on the script.

## Claiming the gift

The same timing as the [Surveyor](surveyor.md#claiming-the-gift): with middling traits and no pressure, about 45% at the day 1 meeting, 89% by day 2 and 99% by day 3.

The hint it can give is "a gift of official business", shared with the Chronicler, Clerk and Registrar.

## How others take it

- **The judge asks whether the roles could be dealt that way.** One of the pair must be that Minion, or be Marked. A Marked explanation is weighed by how often it
  would really happen.
- **A pair with only the Demon in it doesn't fit.** The Demon isn't a Minion.
- **Naming the Revenant holds people back.** Anyone who has heard a pair named as the Revenant is wary of hanging either, for fear of the curse. That gives way at four or
  fewer alive, when a totem has been burned that day, or when they think the person is the Demon.
- **Either of the pair can answer "It isn't me, look at the other."** A good person says so only if they suspect the other at least as much as the Archivist. An evil person never
  says it about a teammate.

## Evil and the Archivist

**Killing and poisoning it.** Before its reading could have come out, a claim is worth 3.0, like most information gifts. From day 1 it's worth nothing, because its knowledge is
already out, and a spent gift takes 2.0 off as well (Michael, Dec 22). So one who has claimed is less likely to be killed than someone who has claimed nothing.

**Bluffing it.** The reading is made up on the first night. It names evil's Minion frame beside a good person picked at random, as a Minion on the script that isn't in play about
two times in three, and otherwise one that is. With another Minion in play, it's the Revenant about one time in ten; with the Revenant alone, whenever the draw is to name one in play (Michael, Dec 27; `bluff_minion`). If the lie looks weak, it can swap
either person for a bystander, still naming the same Minion. If a Gainsayer has since told the town that Minion isn't here, and the lie is still untold, it can name the same two people with another
Minion instead (`ruled_out`); its Insight decides whether it notices.

**Reading it.** Evil knows its own team, so it knows at once whether an Archivist's reading is true. A true one makes the innocent in the pair a better Minion frame.

**Faking a dead Archivist.** An evil Medium can invent a late Archivist's reading that names evil's scapegoat as a Minion, chosen by
the same rule. While evil is trying to get its own Revenant hanged, it never says the Revenant at all.

## The values

`sim/tuning.gd` is the source of truth.

| Constant | Value | What it does |
|---|---|---|
| `Setup.MARKED_CHECK_CHANCE` | 0.65 | A Marked person registering, for the judge and under a neutral lean |
| `Storyteller.MARKED_CHECK_EVIL`, `MARKED_CHECK_GOOD` | 0.8, 0.5 | The same when the Storyteller leans |
| `Roles.ARCHIVIST.marked_real_role_chance` | 0.75 | How often a Marked person registers as a Minion that's really in play |
| `Roles.ARCHIVIST.bluff_absent_role_chance` | 0.667 | How often a made-up reading names a Minion that isn't in play |
| `Roles.ARCHIVIST.bluff_revenant_chance` | 0.1 | How often a made-up reading names the Revenant while another Minion is in play |
| `Storyteller.ARCHIVIST_REVENANT_WEIGHT` | 0.25 | How often the Revenant is named, against any other Minion |
| `Storyteller.ARCHIVIST_BROKEN_EVIL` | 1/3 | How often a broken pair holds someone evil, when the Storyteller doesn't lean evil |
| `Storyteller.MISTAKEN_PLAUSIBLE_SHARE` | 0.5 | How often a broken reading names a Minion in play when the lean doesn't decide |
| `Storyteller.PROVES_ITSELF_WEIGHT` | 0.1 | How often the Martyr is left in as a choice |
| `Evil.KILL_SPENT_INFO_CLAIM` | 0.0 | What its claim is worth to the Demon once its reading is out |
| `Evil.KILL_GIFT_SPENT` | -2.0 | What a spent gift takes off |

**Tests:** `test_storyteller_batch1` (the readings under each lean), `test_storyteller_self_proving` (the Martyr), `test_roles_official`,
`test_archivist_bluff_minion` (which Minion a made-up reading names).

---

# Part 3. Where they differ

*Michael answered all three of the draft's questions on Dec 27.*

| | Should | Does today | Who |
|---|---|---|---|
| 1 | When the Storyteller isn't leaning evil, a broken pair holds someone evil one time in three: the Demon, or a Minion with a different role. It stays wrong. | The same (built Dec 27). | Done |
| 2 | A bluffer says "the Revenant" about one time in ten when another Minion is in play. | The same (built Dec 27). | Done |
| 3 | About two times in three, a bluffer names a Minion from the script that isn't in play. | The same (built Dec 27). | Done |

**How rows 2 and 3 fit together:**
- the one time in ten comes first, whether or not the Revenant is in play. The other nine times, row 3 decides;
- when row 3 names a Minion that isn't in play, that's never the Revenant;
- if every Minion on the script but the Revenant is in play, it names one of those;
- the same goes for an evil Medium faking a dead Archivist's reading.
