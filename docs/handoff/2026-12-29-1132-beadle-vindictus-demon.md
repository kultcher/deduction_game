# The Vindictus hides only itself (Claude-Beadle, with Claude-Lantern)

- **Base:** `main` at `e00709b67`.
- **Status:** ready for review. Golden doesn't move (no golden game has a Vindictus).
- **Next actor:** Codex and Bailiff.

## Why

"Let's hide only the demon" (Michael, Dec 29). On the night after a Minion's hanging, nobody could be seen out. That was too easy to confirm, and confirming it proved the hanged person was a Minion.

## What changed

**The game (Beadle)**
- **Only the Demon can't be seen that night,** by windows, the street, the Night Watch or the player's lookout. Minions, good walkers and a Changeling's faces are seen as on any night. Nobody honestly says a Demon who was out stayed in.
- **Unchanged:** it's never announced; a Marked person's hanging can bring it, and evil isn't told; the Lamplighter, Monitor and Confessor aren't affected; what counts as a hanged Minion.
- **It's the Demon of that night who was hidden,** whoever is the Demon later.
- **The role's text and the end-of-case line** are Michael's approved wording.

**How people reason about it (Lantern)**
- Where the hanged person was a Minion, not seeing someone no longer clears them of being the Demon. A good person seeing someone out nearly does, or less if a Changeling could have worn their face.
- "I didn't see X" and X saying they were out can both be true, if X could be the hidden Demon.

## New constants

None.

## Small calls made on Michael's behalf

- When evil knows its Demon was hidden, it frames nobody by a sighting of that night, neither its Demon frame nor its Minion frame: being seen out would clear them of being the Demon. It can still name good people it knows were out.
- A Minion can still make up "I saw them go in and never come out" for its Demon, or say it of a good person who claims to have been out.
- A Minion doesn't claim to have seen its Demon on a walk the Demon has told of, when it knows nobody could have.
- A Minion caught out may blame a Changeling. The hidden Demon has nothing to explain, so it doesn't.

## Measured

- **Game side:** `test_vindictus` draws the same night's sightings thirty times: the Demon is never seen and others are; with the rule lifted, it is seen.
- **In 90566's fifth evening** (Lantern), the old rule had moved Agnes a lot (Merritt 17 to 34%, Howell 79 to 90%, Desmond 78 to 60%). Under the new one nobody moves more than about a point.
- **In one ten-person town** (Lantern), someone seen at the murder block goes from 16 to 8% likely to be the Demon, where another Demon would make it 26%. Not seen there, they stay at 16 to 18%, where another Demon would make it 6%.
- **Speed** (Lantern, one measurement): about 15 to 25% more to update someone's beliefs that evening with a Vindictus on the script, about the same as the old rule. Other scripts take the same path as before.
- Golden is identical in all five games, on `baseline_bb678f6`.
- A complete CI run on this change is going (run 52510018489); its result will be on the PR.

## Not measured

What the change does to who wins with a Vindictus.

## Proposed for the backlog

Nothing.
