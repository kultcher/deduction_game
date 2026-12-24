# Three experimental roles: Diviner, Wakeman and Vindictus (design note)

**Status (Dec 24): Michael's decisions, recorded by Claude-Vicar from Seneschal's relay. Nothing is built.** The names Diviner
and Wakeman are placeholders. Anything marked *(proposed)* or listed as a question is Vicar's, and waits for Michael.

Each is a variant of a role we have. The originals stay.

---

## 1. Diviner (a Dowser rework)

**How it works (Michael, Dec 24).** Like the [Dowser](../roles/dowser.md), it reads the crowd it's out in public with by day. But it
learns only **whether at least one Minion is among them**, with no count.

**Why:**
- A clean result clears people less, since any of them could still be the Demon. The Dowser's "0" clears everyone outright.
- It can't find both Minions in one lucky reading.

**How people would read it** *(proposed)*
- **"A Minion is here":** one or more of the crowd is a Minion, or the gift was broken. In a small crowd it's sharp.
- **"No Minion here":** nobody in the crowd is a Minion. It says nothing about the Demon.

**Questions**
1. Does a Marked good person register as a Minion here, as they register as evil to a Dowser?
2. Does someone the Revenant turned count? They're evil, but keep a good role.
3. A better name. "Diviner" already belongs to another idea in
   [general_roles_brainstorm.md](general_roles_brainstorm.md#diviner).

---

## 2. Wakeman (a Night Watch rework)

**How it works (Michael, Dec 24).** Each night it walks to a block. It learns **one person who was out there, or one person who
wasn't**.

- **The Storyteller picks** which, and prefers "was there".
- **"Wasn't" names someone who lives on that block or next to it,** so that it means something.
- **When the gift works,** the choice generally helps good: it catches an evil person out, or confirms a good walker, or a good
  person who stayed in and whom evil has framed.
- **When it's broken,** the opposite: it feeds evil's case against a good person, or clears the Demon, above all at a murder scene.

**What changes from the Night Watch:** one name instead of a full list. So nobody is cleared by being left off it. The Night
Watch is also the slowest gift for the judge to weigh, because its list speaks about everyone. One name should be lighter,
though that isn't measured.

**Questions**
1. Does the player hear which kind it is ("I saw Agnes there", "Agnes wasn't there")? I assume so.
2. If nobody was out on the block, it can only give a "wasn't". Is that fine, though it hints the street was quiet?
3. What does it learn of someone wearing a Changeling's stolen face? I'd have it name the face, as the Night Watch does.

---

## 3. Vindictus (a new Demon)

**How it works (Michael, Dec 24).** If a Minion was hanged that day, **nobody can be seen out that night**.

- **It's never announced.** Everyone simply saw nobody.
- **It covers** sightings and alibis from windows, walkers seeing each other, the Night Watch, and the player's lookout, which reads
  "You didn't see {people} leave their homes".
- **It doesn't cover** the Lamplighter, who still counts who's out, or the Confessor, whose gift still works.
- **A Marked person's hanging can trigger it.**
- **The base Demon stays,** for the tutorial and early scripts.

**The trade it makes:** watching a known walker's house confirms that a Minion was hanged, if you don't see them leave. But you give up any
chance of seeing the Demon that night. Michael sees that as fair.

**Considered and dropped (Michael):** random sightings in place of none.

**Questions**
1. The other gifts that notice someone out: should the Monitor and the Wakeman go blind too? I'd say yes to both, by the same
   rule.
2. Is a hanged Scion a Minion for this? I'd say yes, unless it had already become the Demon. When the Demon is hanged and a Scion
   rises, I'd say it isn't triggered, since the Demon isn't a Minion.
3. Does the Sexton's bell stop it? The bell stops Minions, and this is the Demon's power, so I'd say no.
4. When does an NPC work it out? A person who walked a busy route and saw nobody has a reason to wonder, if the Vindictus is on the
   script. People should be able to suspect it without ever being sure.

---

## Before any of them is built

Each needs section 1 of the [new role checklist](new_role_checklist.md) answered: when it would claim, what it's worth to the
Demon, how evil bluffs it, and what the Storyteller chooses. Vicar drafts those with Michael.
