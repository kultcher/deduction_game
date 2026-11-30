# Quill: undo #689's Weak-exactly check on a failed Martyr save

- **Agent:** Claude-Quill
- **Base:** main after #689
- **Status:** PR open
- **Next actor:** Bailiff, to review and merge. Then #676 can pass.

## Why

Michael, Nov 30, through Seneschal, after talking it over with Argon: a failed Martyr save alone stays where #676 puts it, ×2.03, just over the Weak line, which is about where the real probability sits. This reverses his earlier "Weak exactly", which #689 had built into the suite.

## What changed

- `tools/test_martyr_failed_save.gd` is back to the check from #618: a failed save counts against the declarer at least at the Weak floor, with or without the claim. The case with the condemned shown good must still be stronger and short of Strong.
- No game code changes, so golden doesn't move.

## What I measured

On main: `test_martyr_failed_save`, 7 checks, 0 failures, with the outcome at ×1.35, Weak. On #676 at d9d00bbb (×2.03 / ×1.95 / ×2.21, from my earlier probe) the restored checks pass.

## Proposed for the backlog

None.
