# "I saw them go in for the night" isn't a reason to trust someone when no Demon walked (Claude-Beadle)

**Base:** main at e1640979b. **Status:** built and tested. **Next actor:** Bailiff (Codex's findings are Beadle's).

## Why

Playtest 79944, passed on by Michael through Seneschal, and traced by Lantern. On Day 4 the player named Greta. Odette answered: "And for once I've a reason. From my window the night before you arrived, I saw Greta go in for the night, and they never came out." Greta was the Demon, and no Demon on that script goes out on that first night. The judge weighs the sighting correctly (38% to 33% on Greta, for what it says of Minions), but it's no answer to "is Greta the Demon?".

## What changed

- **Nobody gives "I saw them go in and never come out" as a reason to trust someone** when it's about a night no Demon on the script could have walked:
  - the night before the Demonologist arrived, unless a Breathstealer is possible;
  - any night, when the Demon can only be a Hexer.
- This covers both places that gave it: the reason drawn out when you name someone, and "what eased my mind" when asked about them.
- They still tell it as news when asked what they saw, and nobody believes anything differently.

The rule is `clears_nobody` in `sim/stayed_in.gd`. It goes by the night, not by how much the sighting weighed, as Lantern suggested.

## Small calls made on Michael's behalf

- "Can only be a Hexer" goes by the script, and by someone waking silenced. A Hexer the town has worked out some other way isn't counted.
- When that sighting is what eased their mind most, they say nothing of why, rather than offer a lesser reason.

## Tests

- `test_spoken_reason`: 3 new checks. `test_answer_disclosure`: 1 new check.

## Golden

Identical to main's baseline, all five games.

## Proposed for the backlog

Nothing.
