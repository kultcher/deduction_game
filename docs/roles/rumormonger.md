# Rumormonger

**Status:** Michael's comments are in (Dec 28, 2026). Not checked by the leads yet. Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated. How people should *read* a Rumormonger was never written up, so the sections marked
  *(proposed)* are mine, following the Clerk and the Archivist.
- **Part 2 is how it works today,** read from the code at `c77c6ac1` (Dec 27). I read the code; I didn't run any games.
- **Part 3 is where the two differ.**

The rules every role shares are in [general_rules.md](general_rules.md). The Burdens themselves are in [burdens.md](../design/burdens.md).

| | |
|---|---|
| **Side and kind** | Good; information, on the first night only |
| **In game** | "Starts knowing that one of two people carries a particular burden." |
| **Walks at night** | No |
| **Code** | `sim/roles/rumormonger.gd` (the gift and evil's bluff), `sim/burdens.gd` (evil claiming a Burden); the judge's side in `Domain.rumor` |
| **On a script** | On the default one, and on Lesser Evils |

---

# Part 1. How it should work

## The reading

On the first night it learns one Burden and two people: "One of Agnes and Bart is Marked." One of them really carries it. It doesn't learn which.

- **It names two people, not one,** because whoever carries a Burden is good. One name would clear them.
- **The other person can be anyone,** evil included. In a true reading they should be evil between a third and two fifths of the time (Dec 27).
- **The Storyteller chooses who that is,** but not how often they're evil (Dec 27).
- **It never carries a Burden itself,** so it's never Delusional. Only poison can break its gift.
- **The Martyr isn't rare here,** as it is for the Clerk and the Archivist, since a Martyr can carry a Burden (Dec 10).

## Reading "one of A and B is Marked" *(proposed)*

- One of them carries it, and so is good. **Nothing is said about the other.** They could be the Demon.
- **The Burden is in play,** and there's only one in a case. So nobody else carries any Burden, and nobody carries a different one. Someone else who claims one is lying, or the
  Rumormonger is wrong.
- Or the Rumormonger was poisoned on the first night. Then neither carries it.
- Or it's an evil bluffer, usually giving a teammate an excuse.

**Each Burden tells the town something different:**

| Burden | What the town learns |
|---|---|
| **Marked** | An evil reading of A or B may be the Mark. An evil reading of anyone else is worth more, since it can't be. |
| **Ill-Omened** | Hanging A or B may cost the town. Whoever has it says so when they're nominated. |
| **Unrequited** | A or B may be out at night for love. |
| **Delusional** | A's or B's gift may be a fancy, and they don't know it. Everyone else's gift is sound, unless it was poisoned. |

## How a person named reads it *(proposed)*

**A Burden its holder knows (Marked, Ill-Omened or Unrequited):**
- **A carries it:** the reading is true. A should trust the Rumormonger more, and still knows nothing new about B.
- **A doesn't:** B carries it and is good, or the Rumormonger was poisoned, or it's an evil bluffer covering for B.

**Delusional:** A can't tell. It could be them or B, so A should doubt their own gift about as much as B's.

## Choosing whom to read

It doesn't, and the player can't ask it to.

## Hiding and revealing *(proposed)*

**When it reveals (Michael, Dec 31; it was about day 2):** About day 3, or as soon as its reading is relevant: when it would contradict or support something. See [reveal_timing.md](../design/reveal_timing.md). Built in `sim/reveal_timing.gd` and `sim/burden_relevance.gd`.

- **It has little to lose.** Once its reading is out, the Demon has no reason to come for it. So it can reveal early.
- **The secret isn't its own.** It may tell the two people before it tells the town.
- **"Delusional" is worth telling early,** before the town builds on a gift that may be a fancy.

## With other readings *(proposed)*

*The strengths are my guesses, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| A claims the Burden **before** hearing the reading | **Moderately:** A is telling the truth, and is good. |
| A claims it only **after** hearing the reading | **Mildly:** anyone in the pair could say that. |
| Someone outside the pair claims any Burden | **Strongly:** they're lying, or the Rumormonger is wrong or lying. |
| "Marked", and a Seer's "yes" that includes A | **Moderately:** the "yes" may be A's Mark. |
| "Delusional", and a reading of A's is proven wrong | **Strongly:** A is the Delusional one, and good. |
| "Ill-Omened", and A is nominated without claiming it | **Strongly:** it's B, or the Rumormonger is wrong or lying. |
| A [Gainsayer](gainsayer.md) says that Burden isn't in play | **Strongly:** one of the two is wrong or lying. |
| The Rumormonger on a [Coroner's](coroner.md) list | The Rumormonger is real, its gift worked, and the dead person was one of its pair. |

## When it's poisoned

- **Neither person carries the Burden named.**
- **It never clears evil's Demon frame** (Dec 12).
- **The Storyteller chooses it** (Dec 28). Leaning evil, it hides a Delusional holder by naming two others, or says two good people may be Delusional, to cast doubt on their gifts.

What the Storyteller should choose, and why, is in [storyteller.md](../design/storyteller.md#rumormonger).

## Evil's side

- **A bluffer usually gives a teammate an excuse:** a Mark to explain an evil reading, an omen to keep them off the rope, or a reason to be out at night.
- **If the Ill-Omened is in play, it says so,** and names the real holder beside a teammate (Dec 28). Evil always knows who that is. The reading is true, so nothing can catch it, and it makes the town
  wary of hanging the teammate.
- **A teammate uses the excuse it's given** (Dec 28). Named as Marked, say, it's ready to claim the Mark as soon as a reading points at it, and likelier to than usual.
- **Now and then it says two good people may be Delusional** instead, to cast doubt on their gifts (Nov 18).
- **No evil bluff clears the Demon frame** (Dec 12).
- **Evil goes for someone it names a little less at night,** if the town already suspects them, since a hanging may do the job (Dec 6).

## Good people claiming it falsely

The Rumormonger is one of the first gifts a good person should hide behind for safety. They should prefer to avoid giving a reading, but make one up under
pressure (Dec 26). This isn't built yet. It belongs to [good_lies.md](../design/good_lies.md).

---

# Part 2. How it works today

## Making the reading

**The Storyteller chooses who stands beside the burdened person in a true reading** (Dec 26; #1570). An even draw decides first whether they're evil, which comes out at 34% to 42% of the time (Beadle).

| Lean | If they're to be evil | If they're to be good |
|---|---|---|
| Evil | Whoever could best use a claim of that Burden, such as the Demon for Marked | Not someone evil is framing, since the rumour speaks for them too |
| Good | The other way round | The other way round |

**The Storyteller chooses a poisoned reading too** (Dec 28). It names two people who carry no Burden, so it's never true of either, and it passes over evil's Demon frame.
- **Leaning evil:** two good people who may be Delusional. With no Delusional on the script, the Burden in play on two others.
- **Otherwise:** that about half the time, and the rest at random, with any Burden from the script.

## Claiming the gift

With middling traits and no pressure, it's about as likely as not to have claimed by day 3, a day sooner in a seven-person town. It comes out at once when its reading is relevant:
- **someone claims a Burden before the town,** whichever it is and whoever they are;
- **a Gainsayer tells the town nobody has its Burden;**
- **its Burden would explain something about one of its two people:** a reading against them (Marked), a nomination (Ill-Omened), word that they were out at night (Unrequited), or a reading of theirs that another's goes against (Delusional).

Nothing else said about the two counts. A quiet day 1 still hurries it (Michael, Dec 31).

*Measured with nobody playing, a Rumormonger in every town, 40 games at each size (Jan 1):* at ten people 17 came out on day 1, 10 on day 2, 9 on day 3, and 4 died first. At seven, 19, 13 and 3, with 1 on day 4, 3 dead first and 1 still quiet. On day 1, 11 of the 17 and 10 of the 19 had
something relevant to answer.

The hint it can give is "a gift of the town's affairs", shared with the Gainsayer, Magistrate and Surveyor.

**Asked before the town why it's holding its reading back,** it says it carries a burden that isn't its alone.

## How others take it

- **The judge asks whether the Burden could be dealt that way:** one of the pair carries it, and nobody else carries any.
- **It speaks for both people named,** since a holder is good, but not strongly. In a ten-person town the judge ends up thinking each is about 20% likely to be evil, down from about 29% in
  the one game traced (Lantern, playtest 70821; [second_evening_sources.md](../design/second_evening_sources.md)). That's right while the other person could be anyone. It needs
  another look if the Storyteller changes how often they're evil.
- **Nobody answers it with "it isn't me, look at the other",** since it accuses no one (Dec 21).

## Evil and the Rumormonger

**Killing and poisoning it.** Before its reading could have come out, a claim is worth 3.0, like most information gifts. From day 1 it's worth nothing, because its knowledge is
already out, and a spent gift takes 2.0 off as well (Michael, Dec 22). So one who has claimed is less likely to be killed than someone who has claimed nothing.

**Whom it names.** Once it has told the town, each of the two is worth less to the Demon, the more the town suspects them. Nothing changes for someone the town trusts.

**Claiming a Burden.** Evil is half as likely to claim one it hasn't got once anyone claims to be the Rumormonger, because a real one could name the holder. That
doesn't apply to someone a rumour has named for that same Burden (#1570). Where a teammate made that rumour up, and the town has heard it, they're twice as likely as usual (Dec 28). If a Rumormonger has told the town the Ill-Omened is in play and the holder dies without claiming it, evil claims it
only 15% of the time.

**Bluffing it.** The reading is made up on the first night:
- **If the Ill-Omened is in play,** it names the real holder beside a teammate (Dec 28), unless evil is framing the holder as the Demon. If the lie looks weak, only the teammate is swapped. If evil comes to frame the holder as the Demon before it's told, it's reworked into another Burden without them.
- **Otherwise, 35% of the time,** if Delusional is on the script, it says one of two good people is Delusional.
- **The rest of the time** it names a teammate beside a good person, with any Burden from the script, picked at random. It never picks the Ill-Omened while a real one is in play.
- **If the lie looks weak,** it can swap either person for a bystander.

Evil always knows from the start who is Ill-Omened, or that nobody is.

## The values

`sim/tuning.gd` is the source of truth.

| Constant | Value | What it does |
|---|---|---|
| `Evil.BLUFF_BLEND_PROB` | 0.35 | How often a bluffer says two good people may be Delusional |
| `Burden.BLUFF_RUMORMONGER_DAMP` | 0.5 | How likely evil is to claim a false Burden once someone claims Rumormonger, against its usual chance |
| `Burden.BLUFF_RUMOURED_BOOST` | 2.0 | How much likelier evil is to claim a Burden a teammate's made-up rumour has given it (Michael, Dec 28) |
| `Evil.OMEN_DEAD_BLUFF_RUMOR_CHANCE` | 0.15 | How often evil claims a dead person's Ill-Omened once a Rumormonger has shown it in play |
| `Evil.KILL_BETTER_HANGED` | -3.0 | How much less someone named is worth to the Demon, times how much the town suspects them |
| `Evil.KILL_SPENT_INFO_CLAIM` | 0.0 | What its claim is worth to the Demon once its reading is out |
| `Evil.KILL_GIFT_SPENT` | -2.0 | What a spent gift takes off |

**Tests:** `test_rumour_pair`, `test_bluff_blend` (evil's Rumormonger), `test_storyteller_demon_frame`, `test_roles_secrets`.

---

# Part 3. Where they differ

**Decided and built** (Michael, Dec 26 and 27; Beadle, #1570):
- **In a true reading, the Storyteller chooses who stands beside the burdened person.** How often they're evil doesn't change: between a third and two fifths of the time. Leaning
  evil, it's whoever could best use a claim of that Burden.
- **Evil isn't put off claiming a Burden by its own rumour.** Someone a rumour has named for that Burden is no longer half as likely to claim it.

**Decided and built** (Michael, Dec 28; Beadle):
- **The Storyteller chooses a poisoned reading too.** Leaning evil, it says two good people may be Delusional. That casts doubt on their gifts, and hides whoever really is. With no Delusional
  on the script, it puts the Burden in play on two people who don't have it. Otherwise it's that about half the time, and random the rest.
- **If the Ill-Omened is in play, evil's bluffer says so,** and names the real holder beside a teammate. The exception is a holder evil is framing as the Demon, whom no made-up reading may clear
  (Dec 12). Then it makes up another Burden, and never the Ill-Omened, since the real one would speak up when nominated.
- **A teammate a bluffer has given a Burden is twice as likely to claim it,** once the town has heard the rumour. They still claim one only when they have something to explain, so it stays rare.

Nothing is left open here.
