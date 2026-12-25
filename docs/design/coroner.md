# The Coroner: reworking the Executor (design note)

**Status: under discussion with Michael (Dec 25, 2026). Nothing is decided or cleared to build.** Written by Claude-Vicar. How the Executor
works today was read from the code.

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

## 3. When does it learn? (the main question)

| | It learns | For | Against |
|---|---|---|---|
| **A. On their death (recommended)** | The morning after they die: every ability that touched them, from the first night to the kill | It fits the name, gives a reason to pick someone the Demon wants, and makes a death useful | Nothing if they live |
| **B. The next morning** | What touched them that day and night | It always pays out | It misses every first-night gift, and says little on a quiet night |

## 4. What makes it good

- **It catches bluffs nothing else does.** An evil "Seer" who claims to have read the dead person isn't on the list. Neither is a real Seer who was poisoned.
  That's Michael's false liar.
- **The Poisoner on the list** says the dead person's own readings are in doubt, but not from which night.
- **It tells killers apart.** With the Maniac in play, it says whether the Maniac or the Demon made the kill. That covers an earlier idea for a Coroner,
  who learned how each death happened.
- **It can expose hidden gifts.** Telling the town that a Warden guarded the door tells the Demon there's a Warden.
- **It no longer overlaps the Gravedigger,** since it doesn't learn the dead person's role.

## 5. The risk: it may confirm too much

A long list proves which good gifts were dealt, and so backs everyone who has claimed one. *Proposed limits:*
- **It learns roles, never who holds them,** how often they acted, or on which night.
- **"Names or targets" means one person was picked out or named.** A Lamplighter's count and a Surveyor's block don't count. A Dowser's crowd is the unclear
  case.
- **If it's still too strong,** the first cut would be to count only the last day and night of the person's life, before leaving evil roles out. The evil roles
  are the most interesting part.

## 6. Other details (*proposed*)

- **A broken Coroner** gets a list with one role swapped: a real one missing and a false one in its place.
- **Marked doesn't matter,** since the gift reads abilities, not people.
- **Evil bluffing it** adds a teammate's bluff to the list, or leaves out an honest reader it wants called a liar.
- **The Mortician idea** (learning about the deciding vote) keeps its working name.

## 7. To check with the leads

- **Lantern:** weighing a list, above all what it means when a role is missing.
- **Beadle:** how long the lists would be in real games, and how it picks someone when few people have claimed.
