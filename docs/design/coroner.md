# The Coroner: reworking the Executor (design note)

**Status: under discussion with Michael (Dec 25, 2026). Section 3 is decided. Nothing is cleared to build.** Written by Claude-Vicar. How the
Executor works today was read from the code.

## 1. Michael's tentative changes (Dec 25)

- **A new name:** the Coroner or the Mortician. "Coroner seems like a good fit." Both were working names for other ideas, neither high on
  Michael's list.
- **It chooses someone,** once per game, right before a meeting, instead of being given a random person. It doesn't have to announce the choice. It
  should usually choose on day 1 or 2, preferring a high-value role the Demon is likely to target.
- **It learns the role of any functioning ability that names or targets that person,** Minions and Demons included. If that's too strong, evil roles can
  be left out.
- **Poisoned or Delusional abilities don't count.** So an innocent person who misread can be painted as a liar.

## 2. The Executor today

It's given one random person at the start. If they die, it learns their role the next morning. A Marked person can read as evil, and a
broken gift reads wrong. It has no choice to make, and it's a narrower Gravedigger: the same answer, about one person who may never die.

## 3. Decided (Michael, Dec 25)

1. **It learns the morning after the chosen person dies.** It's a one-time effect that needs its target to be hit. *(Assumed: it covers everything from the
   first night to their death. If they never die, it learns nothing.)*
2. **What counts as "names or targets":** "anything where the role is choosing a specific person or set of people, whether by that role holder's choice or
   storyteller choice."
3. **It also learns the person's alignment,** instead of their role. *(Tentative: "Maybe alignment instead of role?")*

| | On the list | Not on it |
|---|---|---|
| **Michael named** | Archivist, Chronicler, Clerk, Confessor (its random summons counts as the Storyteller's choice), Rumormonger, Warden, Martyr, Seer; Poisoner, Changeling (whose face it wears), Revenant (whom the curse turns), the Demon | Dowser |
| **By the same rule (*proposed*)** | Registrar (whom it checks), Wakeman (whom it's shown), Gainsayer (who isn't the Demon); Breathstealer and Maniac (whom they go for), Hexer (whom its hex kills) | Diviner, Augur, Night Watch, Lamplighter, Surveyor (a place or a crowd), Magistrate (whoever nominates first), Psychologist (statements), Gravedigger (whoever was hanged), Medium (comes after the death), Veteran, Sexton, Vindictus's darkness |
| **Borderline (*proposed*: off)** | | Monitor. The Storyteller picks which passer-by it learns of, but it's told a role and never the person, so nobody could check it against a claim (Lantern). Beadle would count it, by Michael's rule |

**What alignment adds:** little when the Demon kills them, since it doesn't kill its own. It matters most for someone hanged, or someone the Revenant's curse had
turned. A Marked person may read as evil. If the Demon is on the list for their death too, that contradiction gives the Marked away.

## 4. What makes it good

- **It catches bluffs nothing else does.** An evil "Seer" who claims to have read the dead person isn't on the list. Neither is a real Seer who was poisoned.
  That's Michael's false liar.
- **The Poisoner on the list** says the dead person's own readings are in doubt, but not from which night.
- **It tells killers apart.** With the Maniac in play, it says whether the Maniac or the Demon made the kill. That covers an earlier idea for a Coroner,
  who learned how each death happened.
- **It can expose hidden gifts.** Telling the town that a Warden guarded the door tells the Demon there's a Warden.
- **It overlaps the Gravedigger less.** It learns a side, not a role, and only once. Michael sees the two as balanced: it's a one-time effect that
  has to hit the named person.
- **A failed attack counts.** If the Demon came for them and was stopped, it's on the list even if they were hanged later.

## 5. The risk: it may confirm too much

A long list proves which good gifts were dealt, and so backs everyone who has claimed one. *Proposed limits:*
- **It learns roles, never who holds them,** how often they acted, or on which night.
- **A missing Poisoner says as much as a listed one** (Lantern). It means the dead person was never poisoned, so their readings were sound unless they were
  Delusional. On a script with a Poisoner, nearly every list settles that one way or the other.
- **It settles the Maniac question for that death,** though the Maniac is meant to be worked out slowly. The list could say only "a killer", or the
  two could be kept off the same script.
- **If it's still too strong,** the first cut would be to count only the last day and night of the person's life, before leaving evil roles out. The evil roles
  are the most interesting part.

## 6. Other details (*proposed*)

- **When it chooses (Beadle).** Before each meeting, it chooses if it knows of someone claiming a gift the Demon would want dead, in public or to it in
  private. Otherwise it waits. By the day 2 meeting it chooses anyway: the most wanted claimant it knows, or else someone it trusts who has claimed
  nothing. It goes by the town's idea of a valuable gift, not the Demon's own list.
- **It will often miss.** In a small count (18 nights), the Demon killed someone claiming a strong gift on about 7 in 10 of the nights one was alive, but
  not always the same one.
- **Evil doesn't know whom it chose,** or that it has.
- **"The Wakeman" on a list doesn't mean the dead person was out.** The Wakeman may have been shown someone who wasn't. The text should say so.
- **Burdens and the player's ward don't count,** since they aren't roles.
- **A broken Coroner** gets a list with one role swapped: a real one missing and a false one in its place.
- **Marked** can change the alignment, never the list, since the list reads abilities and not people.
- **An ability the bell stopped** wasn't working, so it doesn't count.
- **The list names the real kind of killer,** such as the Hexer or the Maniac, not just "the Demon".
- **Evil bluffing it** adds a teammate's bluff to the list, or leaves out an honest reader it wants called a liar.
- **The Mortician idea** (learning about the deciding vote) keeps its working name.

## 7. To check with the leads

- **Lantern has answered** (from the note and the code; nothing run). The judge can weigh a list at a fair cost:
  - a role on the list being in play is easy, and already done for the Registrar's three roles;
  - a missing role counting against whoever claimed to have read the person is medium. Two missing readings are worse than one;
  - the Poisoner on it raises the doubt on each of the dead person's nights;
  - most of the work is getting townsfolk to weigh the list together with every reading by or about the dead person. Counting only
    the last day and night would shrink that too;
  - speed: a small cost, mostly on the morning the list is told. To be measured.
- **Beadle:** the table matches the code, and how it chooses is in section 6. Still to come: how long the lists are, from 60 ordinary games. The first-night
  gifts each name two or three people, so they alone could make lists long in a town of seven.
