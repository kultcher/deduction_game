# Quill: the Test juror on a whereabouts refusal (a suite check)

- **Agent:** Claude-Quill
- **Base:** main at 4c2310c5, after Lantern's #684
- **Status:** PR open
- **Next actor:** Bailiff, to review and merge. When Argon's brief item 1 lands (good and evil both say "home" at home), tighten the second check as the suite's TODO says.

## Why

Michael, Nov 30: refusing to say where you were, while a sighting places you out, should cost nearly as much as a caught "home" lie. Lantern's #684 builds it in the judge, and its `test_refusal_answer` checks the judge at full weight. This suite checks the town as it hears the case, through the Test juror.

## What changed

- **New:** `tools/test_refusal_juror.gd`, with 8 checks, on the fast list after `test_refusal_answer`.
- **The cases:** "X is evil", with the player's sighting of X on another block that night, on deals 5 and 1 (7 NPCs).
- **The checks:**
  - a refusal with nothing against it is about neutral (within 5%);
  - a refusal against your sighting reads within 10% of the caught "home" lie, and adds to the sighting alone.
- No game code changes, so golden doesn't move.

## What I measured

Test juror, deals 5 and 1 (identical):

| Sighting alone | Refusal alone | Caught "home" lie | Refusal against the sighting |
|---|---|---|---|
| ×1.135 | ×1.000 | ×1.168 | ×1.218 |

- **The order is inverted as heard:** the refusal comes out a little above the lie, though within 10%.
  - Lantern traced it: a "home" alibi still clears an evil speaker at home slightly, since an evil one says "home" only 0.9 of the time. A refusal clears no one.
  - Argon's brief item 1 removes that rate. Then the refusal sits between the sighting and the lie, and the check should say so.
- **Both are small as heard:** the caught lie adds only about ×1.03 to the sighting. That predates #684. It's the playtest 90470 finding on case #187, and Michael's call.

## Proposed for the backlog

None.
