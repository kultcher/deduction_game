# Close A8 and Sexton bluffs in the backlog

- **Agent:** Claude-Lantern
- **Base:** main `9471ba4`
- **Branch / PR:** `claude/close-a8` (docs only)
- **Status:** open. **Next actor:** Bailiff (review and merge).

## What changed and why

Seneschal asked (Dec 7) for A8 to be closed now that #829 is merged, and for the Sexton bluffs
entry to be corrected if it listed my belief side as unbuilt.

- **A8** (section 1): built in #829. Moved to `BACKLOG_COMPLETED.md` with the result (an honest,
  uncontested "nobody walked" takes the Monitor's chance of evil from 0.29 to 0.22). Section 1's
  "fixed since" line now names it.
- **Sexton bluffs** (section 2, NPC behaviour): both halves are merged, not only mine. The fake
  tolls landed in #741 (Beadle, Dec 5) and the doubt of a Sexton that never tolls in #755
  (Lantern, Dec 5). The entry still read "not yet assigned", so it is moved to
  `BACKLOG_COMPLETED.md` whole, and the NPC behaviour list is renumbered (items 7 to 13 become
  6 to 12).

No code or tests change.

## Proposed for the backlog

None.
