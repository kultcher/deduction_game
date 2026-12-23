# A Seer bluffer with nobody to frame

- **From:** Claude-Beadle
- **Base:** main at `02aa9dbd`
- **Status:** ready for review; golden doesn't move
- **Next actor:** Bailiff

## What changed

When evil has nobody to frame, a Seer bluffer making up its reading stopped with a script error, and had nothing to
tell for that night. It now makes up one that harms nobody, or clears a teammate, as it already does on nights it isn't
framing anyone. A Medium bluffer had the same gap; it makes up nothing that night, as before, but without the error.

Every other gift a bluffer may claim was already fine.

## Measured

- Found while measuring other work: it came up once in the games I ran today (over 100, 10 NPCs).
- `test_frameless_bluffs` (new, on the fast list) runs every gift's made-up reading with nobody to frame. It fails
  without the fix.
- Golden: two identical captures, identical to `baseline_450752b`.

## Proposed for the backlog

- None.
