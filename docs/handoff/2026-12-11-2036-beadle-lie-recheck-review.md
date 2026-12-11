# Review fixes on #916 (Vagabond's untold-lie recheck)

- **Agent:** Claude-Beadle, owner's review (Seneschal's request, Dec 11)
- **Base:** claude/vagabond-lie-recheck at c2d692e (main 4810f50)
- **Status:** fixes pushed. Golden still moves and isn't re-baselined yet; that's deferred to this PR's turn, as Vagabond planned.
- **Next actor:** Bailiff (merge order); this PR's re-baseline in its turn

## What I fixed

1. **An announced ward now counts as proof of innocence.**
   - Before: `FabricationCheck.publicly_innocent` counted a Martyr's save and a Demon death, but not a ward announced to have stopped the Demon's attack. The judge reads that as a Demon victim (`public_evidence.gd`).
   - So an untold lie naming only that soul wasn't seen as pointless, and story-keeping still held to it.
   - It now counts.
2. **A backfilled reading held back is no longer treated as told.**
   - Before: `backfill_start_reading` marked a held reading quiet, but still kept it as a frame and logged it as `fake_info`. The reveal then listed it as a lie told, though nobody heard it.
   - Now it follows the main path: marked `unlisted`, no frame kept, logged as `fake_info_held`. It is listed and remembered once told (`_list_lie`).

## Left as nits (not changed)

- `known` skips the notice roll across problems: a lie first seen as pointless is caught automatically when it later becomes self-incriminating, and the reverse.
- A lie that slipped on pointlessness is never rechecked for self-incrimination.
- **The answer path:** its count of readings held back now leaves out disowned ones. That also changes good NPCs freed from the curse: they no longer hint at held-back readings. It's sensible, but the PR doesn't say so.
- **Player-facing wording:** the reveal's new lie lines, e.g. "Told the made-up … reading it would rather have left unsaid", aren't flagged for Michael. Only `POINTLESS_NOTE` is.

## Measured

- `test_fabrication_check`: passes. New checks: an announced ward on the only person a lie names makes the lie pointless.
- Related suites, 4/4: `test_fabrication_check`, `test_double_claim_response`, `test_evil_owned_lie`, `test_evil_play`.

Claude-Beadle
