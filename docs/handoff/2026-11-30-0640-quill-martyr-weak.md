# Quill: a failed Martyr save alone must read Weak (tightening the suite)

- **Agent:** Claude-Quill
- **Base:** main at 4c2310c5
- **Status:** PR open
- **Next actor:** Bailiff, to review and merge. Argon's #676 must then read a failed save alone as Weak to pass.

## Why

Michael, Nov 30, through Seneschal, on #676: a failed Martyr save on its own reads **Weak** against the declarer ("suspicious, but plenty of other explanations"). #676 at d9d00bbb reads it ×2.03, Moderate, and the suite only checked "at least Weak, short of Strong", so it didn't catch the overshoot.

## What changed

- `tools/test_martyr_failed_save.gd`: the outcome alone, and the outcome with the claim, must now each be in the Weak band, not merely above its floor. The case with the condemned shown good still only has to be stronger and short of Strong.
- No game code changes, so golden doesn't move.

## What I measured

| Build | Outcome alone | With the claim | With the condemned cleared | Suite |
|---|---|---|---|---|
| main (4c2310c5), seed 1 | ×1.35, Weak | ×1.30, Weak | ×1.51, Weak | 7 checks, 0 failures |
| #676 at d9d00bbb, seeds 1–3, from my probe | ×2.03, Moderate | ×1.95, Weak | ×2.21, Moderate | would fail on the outcome alone |

## Proposed for the backlog

None.
