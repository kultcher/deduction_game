# The Confessor rework (design note)

**Status: decided by Michael (Nov 22 and 28, 2026; released to build Nov 28). Nothing is built.**
Written by Claude-Vicar.

## Why

Today the Confessor visits one living person in secret each night and learns whether their
spirit is good, and evil and Marked souls return no memory of the visit. The "I forgot who I
saw" reads as clunky. It can also be too strong once the blocks' populations dwindle.

## The rework

- **Each night, the Confessor and one person it chooses meet at a place,** as a summons (it
  builds on the Carouser idea, a "night summoner").
- **If the summoned person is good,** the Confessor learns this.
- **Otherwise, it forgets whose confession it heard.** It still knows where it heard it.
- **Marked** triggers the forgetting at the usual 50% (Michael).
- **The summoned person doesn't remember it** (Michael, Nov 28, replacing "it knows it was
  called"). It's taken as if in a trance, so it doesn't know it went out, where, or who called
  it, and it honestly says it was home. It's handled like a Sleepwalker's night: out, but
  believing it stayed home.
  - **Why:** if the summoned person knew, anyone a Confessor named could confirm or deny it. A
    bluffer could only clear its allies or give "I forgot" readings, and those can be checked
    too. Evil would almost never bluff the role, and a Confessor's claim would be close to
    proof. Without the memory, it can be bluffed like other information gifts.
  - **The Confessor's reveal explains sightings:** "I summoned Agnes" accounts for a walk that
    Agnes can't. That's a reason for a hidden Confessor to come forward, and a cost to waiting.
  - **A new excuse:** anyone seen out can say "perhaps the Confessor called me", but only
    when a Confessor is on the script. The real Confessor can confirm or deny it, which presses
    it to reveal.
- **Where they meet:** the summoned person's workplace or either of their two haunts, a third
  each (`Tuning.Roles.CONFESSOR_SUMMON_WORKPLACE`). Michael first suggested a slight preference
  for the workplace ("about half"), then chose the even split on Nov 28 after the measured
  table on #617.
  - **Why the summoned person's places:** "I heard a confession at the Smithy, but can't recall
    who" narrows the field to the people who use the Smithy. That gives haunts real use. It also
    keeps the Confessor's own route varied, so its walks don't form a pattern that exposes it.
  - **Why the workplace:** much of the time, the player learns only a workplace it already
    knows, so the strong role gives little away for free.
  - **The board doesn't auto-fill the haunt** from a reading. It's in the reading's text, so a
    sharp player can note it.
- **Lore:** a hidden confessor who doesn't see the penitent's face.
- **The choice is made in the moment** (Michael, Nov 28). The Confessor doesn't know whom it
  will summon until the summons happens. It can't announce a plan ("tonight I'll summon
  Agnes"), and the player can't ask it to summon someone in particular.
- **Not the same person two nights running** (Michael, Nov 28). It may summon them again later.
- **An evil person summoned still acts that night** (Michael, Nov 28). The summons comes first,
  then its own night action. It can be seen on any of three blocks: its home block, the
  summons's block, and the block its own action takes it to. Like anyone summoned, it doesn't
  remember the summons; it remembers only its own action.
- **Night movement:** two walkers a night. That's a fair price for a strong gift, now that the
  vigil sees only people leaving home.

## How it plays

- **"I can't remember who came"** implicates someone only if they were seen at that place. It's
  then their word against the Confessor's, and the summoned person truly doesn't know.
- **A summoned evil person** still does its own action and can be seen on any of three blocks.
  It doesn't know it was summoned, so it can't use the summons knowingly as cover. It can only
  guess "perhaps I was called", as anyone can.
- **Superseded (Nov 28):** the earlier "routing bind", where a summoned Poisoner picked its
  excuse knowing it had been called, no longer applies, since nobody remembers being called.

## For the builders

- **Beadle:**
  - the Confessor's choice of whom to summon;
  - the summoned person's night as a Sleepwalker's: out, but believing it stayed home;
  - "perhaps the Confessor called me" as an excuse for a sighting, when a Confessor is on the
    script, and the Confessor confirming or denying it;
  - a bluffing Confessor's made-up readings, as for other information gifts.
- **Lantern:**
  - a good person summoned out at night is a new reason for good people to be out, so it needs a
    likelihood in the movement model;
  - a sighting at the meeting place fits "summoned" or "on their own errand", and a good person
    who says it was home may have been summoned.
- **Herald:** the reading's text, and the lines for "perhaps I was called" and for the
  Confessor accounting for someone's walk.

## Settled (Michael, Nov 28)

1. **The workplace and haunt split:** an even third each (first "about half"; even split chosen
   after the measured table on #617).
2. **Summoning the same person twice:** not two nights running; again later is fine.

## Since the build (Michael, Nov 29)

- **The card text is trimmed** (Herald).
- **The Confessor is too eager to come forward:** a hidden Confessor came forward to vouch in 30
  of 30 of Beadle's test cases. Michael wants it more withholding early in the game. Beadle is
  tuning it.
