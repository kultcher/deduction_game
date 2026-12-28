# Tailored evil bluffs (design note)

**Status: built, and approved to go in (Michael, Dec 26, 2026, through Seneschal). Owner Beadle.** Michael's decision (Dec 24) below, with his change of Dec 25,
replaces most of this note, which Claude-Vicar wrote from Beadle's and Lantern's notes. Sections 2 to 4 are still useful reference. Sections 1 and 5 to 7 weren't
chosen, and are kept for the record.

**What it does to balance: in ten-person towns with nobody helping, it helps evil, by about 7 points** (Dec 27; earlier, smaller checks below found nothing).
- **Ten people, nobody playing** (850 deals of The Usual Sinners, each played both ways, with the Dec 25 change; Seneschal's sweep, compared by Beadle): good won 44.0% before and 36.9% after, a drop
  of 7.1 points, give or take 3.6.
  - **Nearly all of it is with a Night Watch in play:** 55.6% to 43.2% (435 deals). Without one, 31.8% to 30.4% (415 deals), which is within chance.
  - **The bluffs cause it.** Where evil's bluffs came out the same (120 Night Watch deals), no game changed winner. With a Night Watch, the Demon is hanged in 55% of games instead of 67%.
  - **The Lamplighter rule is roughly a fifth of it.** Beside a real Night Watch, evil bluffing the Lamplighter was hanged 78% of the time; it now does so 31 times instead of 107.
  - **The rest isn't explained.** Good falls 17 points even where evil had a walking bluff and an ongoing-information one both before and after. Some of it may be chance.

**Earlier checks, which found no difference:**
- **Ten people** (500 bot deals each on dynamic scripts, Seneschal's sweeps, before the Dec 25 change): good won 65.2% before, 65.5% with the Lamplighter lean alone and 65.6% with all
  the rules. Evil hanged after 65%, 65% and 64% of its public claims.
- **Seven people** (437 deals of The Usual Sinners with nobody playing, each played both ways, with the Dec 25 change; Beadle): in the 348 deals where evil's bluffs changed, 32.5% of evil people hanged before
  and 32.8% after, and good won 100 games before and 98 after. The real change in hangings is very likely between 4 points fewer and 5 more. An earlier count of 117 deals (33% to
  42%) was mostly chance.
- **The Lamplighter beside a real Night Watch,** in those seven-person deals: claimed 24 times before, 5 after.

## The decision (Michael, Dec 24)

The goal is to help evil, by not giving it bluffs that a good role in play easily counters.
- **Every set has at least one role that walks at night and one with ongoing information,** as separate bluffs.
- **Lean towards a first-night information role as well,** but don't require one (+2.5 on today's scale, so about 2.7 times likelier).
  Michael first required it. A 7-person town has only three bluffs, though, so evil there would never get the Martyr, Veteran,
  Sexton, Gravedigger or Coroner. The first four still get rarer there, which Michael accepts.
- **Lean away from the Lamplighter when a Night Watch is in play:** about seven times less likely (-5). Michael called it "honestly the
  only super hard counter I can think of". The sweeps agree (Seneschal): it's the only pairing that clearly stands out, with
  82% hanged against 60%.
  **The lean wins over the walking role** (Michael, Dec 25): with a real Night Watch dealt, a Lamplighter doesn't count as the set's night walker,
  even when that leaves evil with no walking bluff. It can still be the one with ongoing information.
- **The same on every Storyteller setting.** Friendly, Balanced and Spiteful no longer differ here.
- **Dropped:** "always at least one that can be caught". Section 5 shows the deal often couldn't keep it.

**How it's built**
- **Walking:** Night Watch, Lamplighter, Medium, Warden and Confessor. Not the Sexton, who walks once.
- **Ongoing information:** every gift that keeps learning. Not the Executor or Gravedigger, which wait on a death or a hanging.
- **First night:** Archivist, Clerk, Surveyor, Rumormonger and Registrar.
- A role that fits two, like the Lamplighter or Registrar, fills only one.
- Forced bluffs in custom games stay as they are and count towards the kinds. Evil still chooses who takes which bluff.
- When the good roles already hold every role of one kind on the script, the nearest set is dealt, and the log says so.

## 1. The earlier direction (Michael, Dec 23; replaced Dec 24)

The Storyteller chooses evil's bluffs to suit the case.
- **Friendly:** bluffs that a good gift in play could catch.
- **Balanced:** a mix, with at least one that can be caught and one that holds up well.
- **Spiteful:** the hardest to catch, with cover for evil's walks, but always at least one that can be caught.
- The setting is a lean, not a fixed best set. Evil still chooses who gets which bluff. Forced bluffs in custom games
  are unchanged.

## 2. How it works before the change

- **How many:** three, or one more than the number of evil players if that's more. So there's usually a spare.
- **When:** after the Demon, the Minions, the Burden and the town are chosen, and before anyone is seated.
- **How:** the Storyteller draws eight random sets from the script's gifts that nobody good was dealt, scores each, and
  leans towards the better ones. It likes a gift that gives information, a quiet gift beside it, and a gift that walks
  at night when evil walks. It dislikes two or more of the Sexton, Veteran and Warden.
- **What's missing:** it never asks which good gifts are in play. The Friendly, Balanced and Spiteful setting makes no
  difference here either.
- **Who takes which:** the Demon takes the first gift that gives information, and the Minions the next ones in order.
  If only one gift in the set walks at night, the Demon takes it 65% of the time (Michael, Dec 12).
- **Later:** evil can switch to a spare if someone claims its bluff first, and a Minion may claim a gift someone
  already claims on purpose.

## 3. What can catch each bluff

**Gifts that can point at any bluffer:** the Seer, Dowser, Augur, Confessor, Magistrate, Archivist and Chronicler, whatever
is claimed. A Gravedigger or Coroner can too, but only after a death. A Psychologist can catch a statement it
heard. **I'd leave these out of the score:** they threaten every set about equally, so they don't help choose between
sets. If they counted, nearly every bluff would pass as one that can be caught.

**The Registrar** is a strong catcher, but only of a claimed gift on its register.

**Gifts that catch particular bluffs** (Beadle's list, with Lantern's corrections from how the judge works):

| Bluff | Caught by | How surely |
|---|---|---|
| Night Watch | A real watcher or walker on the block; a Monitor living there | Strong |
| | A neighbour of someone it names, or of the bluffer | Moderate: "they never left home" clears the framed soul more than it hurts the bluffer |
| Gravedigger, Coroner | The other one reading the same death | Strong with both in play, otherwise weak |
| Warden | A death at the door it says it guarded; being seen elsewhere, or staying in | Moderate: a death can also mean a broken gift |
| Confessor | An alibi for the person it says it called | Moderate |
| Monitor | An alibi for the person it names; a real walker it missed | Moderate |
| Dowser, Diviner | People it read being proven good or evil. Everyone sees the crowd | Moderate |
| Seer, Augur, Archivist, Clerk, Chronicler, Magistrate, Registrar, Surveyor | People it named being proven good or evil; a true reading that clashes | Moderate, and slow, though a night kill can catch one early |
| Lamplighter | A Night Watch, a Monitor and other sightings between them showing more people out than it counted | Weak: a Night Watch names one person at most; too high a count is nearly impossible to disprove |
| Medium | The dead person having told someone otherwise; the hearth's block being watched | Weak for now, because a lying Medium's account still counts as evidence (on the backlog) |
| Rumormonger | The real Burden holder owning up | Weak |
| Psychologist | The statement it calls false being borne out | Weak |
| Veteran, Martyr, Sexton | Little, since they say little. A Sexton's toll that never rang is caught at once | Weak, but they win little trust |

**A clash never says who is lying.** When two watchers disagree, both look worse until trust or other evidence settles it,
and either could be poisoned or Delusional. So even a strong catcher takes some of the blame.

## 4. Cover for evil's walks

- **Who needs it:** the ordinary Demon, Breathstealer and Vindictus, and the Poisoner, Changeling and Maniac. The Hexer, the
  Revenant and a Scion who hasn't risen don't walk.
- **Good cover every night:** the Night Watch, Lamplighter, Warden, Confessor and Medium. The Lamplighter
  explains being seen anywhere. The Confessor and Warden have to fit one place, and the Medium works only at a
  victim's hearth, after the first kill.
- **One night only:** the Sexton. Every other bluff gives no cover.
- **The tension:** the bluffs that cover a walk best are mostly the ones a watcher or neighbour can catch. Spiteful can't
  have everything, which suits "always at least one that can be caught".

## 5. The promise can't always be kept

"Always at least one that can be caught" is harder than it sounds. Lantern dealt 120 towns of each size on the default
script, and counted only the surest catchers: watcher against watcher, lamp or Medium, and the two who read the dead
against each other.

| | 7 people | 10 people |
|---|---|---|
| No bluff left on the script could be caught that way, however many sets are drawn | 62 of 120 | 49 of 120 |
| Towns today where evil is using one that could | 32 of 120 | 47 of 120 |

Catches that depend on how the case plays out weren't counted: an alibi, someone named being proven good, or a death at a
guarded door. With those, most sets would pass, but the promise would mean less. The ways out:

- **A. Count both kinds, the surer ones for more (recommended).** Every set needs at least one bluff with a sure catcher
  or, failing that, one the case itself could catch. The promise becomes "always at least one that could be caught".
- **B. Choose the bluffs and the town together,** so a sure catcher is always dealt. It keeps the promise in full, but it's
  a bigger change, and it would shape which good gifts turn up.

## 6. Proposed scoring (not chosen)

1. **Rate each bluff** by its best particular catcher: a good gift really dealt, or, for less, what the case could
   turn up. A Registrar in play adds to every bluff that could be on its register.
2. **"Can be caught"** means moderate or strong. **"Holds up well"** means weak or none.
3. **Lean by setting.** One step makes a set about 2.7 times likelier to be picked, the size of today's leans:
   - **Friendly:** one step for the first bluff that can be caught, and half a step for each more.
   - **Balanced:** one step for having both kinds.
   - **Spiteful:** one step for each bluff that holds up, up to two, and today's step for walking cover.
4. **Throw out** any set with nothing that can be caught, under every setting. If all eight fail, take the one that comes
   closest, and log it.
5. **Keep** today's likes and dislikes, and the eight draws.

An odd set still comes up now and then. The leans would be new values, so they need Michael's approval. With the same
eight draws, a seed keeps its cast, town, seats and homes. The game still plays out differently once the bluffs change,
so golden moves.

## 7. Questions for Michael (settled by the decision above)

1. **Which way out of section 5, A or B?** I recommend A.
2. **Must the bluff that can be caught be one evil is using?** Otherwise it could be the spare nobody claims. Lantern and
   I recommend yes: check the bluffs evil would take first. It makes little difference to today's deals.
3. **Are the leans in section 6 about right?** I recommend starting with them and adjusting by feel.
4. **On Spiteful, should an evil player who walks get a walking bluff first?** Today cover can go to someone who
   stays home. I recommend leaving evil's choice alone at first, since you said evil still chooses.

## 8. Older figures (history only)

The judge has changed a lot since, and there are no recent figures by bluff.
- **Early November, 1,000 games a cell, with the bot playing.** Good's win rate by the Demon's bluff, at 7 / 10 people:
  Lamplighter 51% / 58%, Augur 67% / 62%, Night Watch 42% / 45%, and the Medium 18% to 45% across the cells. So the Night
  Watch and Medium served evil best (`docs/handoff_log.md`).
- **Dec 2 sweep:** Augur bluffers were hanged about half as often as most others.
