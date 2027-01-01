# The Changeling: a Minion who walks in other people's faces (design note)

**Status: promoted to ready (Michael, Dec 6, 2026).** The Changeling takes the fourth
Default Minion slot, so it's dealt in normal games; the Dec 6 sweep showed it plays like an
ordinary Minion. The player declaration ([changeling_declaration.md](changeling_declaration.md))
stays on hold. **How it should work now is in [the role document](../roles/changeling.md);** this note is how it got there. It began as an exploration with Michael (Nov 30), on the backlog as "The
Changeling (Minion)", with a playable mock (#769, `mock/changeling`, Dec 6). Written by Claude-Vicar.

**Decided for the mock (Michael, Dec 6):** the most aggressive model, to test first.
- **One face a night,** probably the scapegoat's, worn on every block. This replaces one face
  per block.
- **Witnesses wonder aloud (Michael, Dec 10):** one who tells of seeing someone since proven
  innocent asks who was wearing their face (`docs/DIALOGUE_DESIGN.md`, section 8).
  - **The town reasons from it (Michael, Dec 10):** a glimpse of someone proven innocent was
    probably the face, so the others seen that night were probably really there
    (`docs/belief_model.md`, "One stolen face a night").
- **No limits on whose face or how often:** the "never the Demon's face" suggestion (section 4)
  and "a face only once" are both off. (Later: never a teammate's. The Demon's only rarely; Michael, Jan 1, 2027.)
- **It walks on night 0 too.**
- **Traces stay as they are for now,** as "an interesting alternative to existing clue
  profiles".
- **The weakness (3.1) isn't built yet.**
- **Its bluff (Michael, Dec 10):** it prefers a gift that stays at home. It's never seen out as itself, and a
  town expects to see a real walker about, so a walking bluff goes to a Minion that does walk in its own
  person, where there is one. (From Dec 6 it had preferred one that walks.)
- **A player declaration** to steer the town on whether a Changeling is about: options in
  [changeling_declaration.md](changeling_declaration.md).

## 1. The idea (Michael)

- **Each night, the Changeling walks every block, appearing as a different person on each.**
- **Why every block:** the first version used one block, which gave the Demon little cover.
  Either the false sighting was on some other block, or the Changeling had to follow the Demon
  everywhere, and the two looked suspicious together.
- **What it does:**
  - **sows distrust:** good neighbours see each other "out" and accuse people who never left;
  - **puts decoys at murder scenes;**
  - **makes "she didn't leave her house" evidence matter:** a Vigil or lookout can prove
    someone stayed home, which clears them of a sighting.

## 2. The open problems (Michael)

1. **How much it helps a Hexer,** whose kills need no walk. Sowing discord may be enough.
2. **The big one: it needs a weakness, a way to be found.** Even showing its own face now and
   then would leave it very hard to pin down.

## 3. Directions for the weakness

These are options for Michael, not decisions. They can be combined.

### 3.1 The faces it wears trace back to it (Michael's favourite, Nov 30)

The Changeling can only wear the faces of people it met that day. Over a few nights, the false
sightings point back to whoever spent time with those people, so the player and the town can
trace them to the common factor in the daytime record. A person in the town could reason this
out from what they saw; it isn't a game statistic, so it fits "NPCs don't know how the game is
played" (DESIGN.md, Nov 30).

Two variants:
- **(a) People it talked to.** It's narrower and more personal, and the player learns it
  through conversation and gossip ("Lian was talking with Agnes all afternoon"). It's harder to
  check, since private talk isn't always seen.
- **(b) People it shared a location with:** anyone in the same building during the day. It's
  broader and easier to check from the schedules, haunts and crowds the player already
  tracks. More faces means more cover, though, and in a busy building it points less
  sharply.

A middle path is the people it shared a location with in a given part of the day, such as the
evening alone. It's checkable like (b) but narrower.

### 3.2 It leaves its own home as itself (Vicar)

It changes only once it's on the road, so any Vigil or Night Watch on its home block sees it
leave, every night. It's simple and readable, and uses tools the player already has. There's an
irony in it too: the Minion who fills the town with false sightings is the one walker whose
real walk is certain. Its cost is that it depends on watching the right door, so on its own
it's a lucky catch rather than a deduction. 3.1 is the deduction.

### 3.3 Seen in two places at once (Vicar)

If it wears the face of someone who really is out, the two sightings can't both be true. That
proves a Changeling is active, though not who it is. It needs no rule, only allowing the overlap
rather than forbidding it.

## 4. Keeping the noise in check (Vicar's suggestions)

- **Seen at the usual odds.** It walks every block, but each disguise is seen at the normal
  sighting chance, so a night yields one or two false sightings, not one per block.
- **Whose faces:** only the living, and never the Demon's. Whether it can wear a teammate's
  face is open.
- **Every night, or by choice:** open.
- **Town size:** start in the 10-NPC town. It's heavy for 7, and the tutorial and early cases
  lean on sightings.

## 5. How it touches other things

- **NPC reasoning:** with a Changeling on the script, an NPC treats a sighting as possibly the
  Changeling. That's knowing the rules, as with Marked, not a behaviour rate. Lantern should
  say what it costs the judge: it adds "who was really there" to every sighting.
- **Hexer:** its best use there is the decoy at the murder scene. A Hexer kill has no killer
  walking, so a disguised face passing the victim's block hands the town a scapegoat beside a
  trace.
- **Readings:**
  - **the Lamplighter** counts it once, while the sightings imply several walkers. The mismatch
    with the night's claims becomes a clue;
  - **the Night Watch** sees a face, so a healthy Night Watch can be wrong without being
    poisoned. That needs a line in the reading guide. When the Changeling wears someone also out
    on the watched block, the list names that face twice, and the judge reads it as a living
    Changeling out there that night (Michael, Dec 12: read it literally);
  - **the Monitor and the Augur** read the real person, so they cut through the disguise. If a
    new threat should arrive with its answer (progression.md), the Monitor is close to being
    one already.
- **The Vigil** sees doors, so it sees real people leave. That keeps "a Vigil is always true",
  which the tutorial teaches.

## 5a. Michael's notes (Nov 30)

1. **The solver risk.** Think very carefully about how it affects the judge when it's on a
   script. It changes how NPCs read someone seen out at night when they shouldn't be. One risk
   is the judge deciding "it's probably the Changeling", so that every night sighting becomes
   meaningless. That would also give a walking Demon a lot of cover. Any design has to keep a
   sighting worth something. The weakness in 3.1 helps here: a false sighting traces back to
   someone, rather than only casting doubt.
2. **Lies about oneself.** Michael wants a much stronger reaction when an NPC hears a lie about
   itself that it knows is false, such as "I saw you out" when it was home. With a Changeling
   on the script, that reaction has to soften, since a good soul could genuinely be mistaken
   about another good soul's night. The stronger reaction is its own change. The Changeling
   only sets a condition on it.

## 5b. How often evil blames one (Michael, Dec 30: "Changeling: leave it")

In playtest 97629 Lian blamed a stolen face for one night and said they'd seen their own face on another, in one testimony. Michael: "This might be fine since it was two
different days, it just read a little strangely. Also worth looking at how often evil deflects with Changeling." After the figures below, the decision was to leave evil's use of it as it is, telling both stories included.

80 ten-person games on the standard script with nobody playing the Demonologist (seeds from 100000, `main` at `fc59eacd0`), counting what's said before the town:

| | All 80 | Changeling in play (39) | No Changeling (41) |
|---|---|---|---|
| Evil blamed one | 49 | 16 | 33 |
| ...one liar, for two nights or more | 13 | 3 | 10 |
| ...of those, telling both stories | 10 | 2 | 8 |
| A good person honestly blamed one | 39 | 26 | 13 |

The first came on day 1 in 12 games, day 2 in 19, day 3 in 10 and later in 8. Good people say it in half of all games, so if evil hardly did, it would become a sign of innocence.

## 6. What was open, and what came of it

1. **The weakness:** 3.2. It leaves its own street as itself (Michael, Dec 12).
2. **Whose faces:** not a teammate's, apart from the Demon's, rarely (Michael, Jan 1, 2027).
3. **Every night, or by choice:** every night.
4. ~~**Whether it goes on the backlog**~~: yes, `[open]`, owners Beadle and Lantern (Michael,
   Nov 30).

## 7. Who would build it

- **Beadle:** its walk, whose faces it picks, and evil's use of the false sightings.
- **Lantern:** sightings that may be the Changeling, in beliefs and the judge.
- **Quill:** what the player can cite: a sighting disproved by a Vigil, and the
  common-factor case.
- **Herald:** the role text and the lines.
