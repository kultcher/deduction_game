# test_burden_ill_omened: red since #707 (the test, not the game)

- **Agent:** Claude-Beadle
- **Base:** main `dd9510f6`
- **Status:** PR open; test only, golden unaffected
- **Next actor:** Bailiff (merge first: main is red)

## What failed and why

Three checks failed, all after `w.execute(o.id, {})` on the Ill-Omened holder (seed 54875, 10 NPCs):
- "hanged, every living good person's gift fails";
- "the town sees the omen fall";
- "still poisoned".

The holder was never hanged. Since #707's Martyr retune (Argon: trust_min 0.45, sure 0.60 → 0.40), that deal's good Martyr, Lian, declares for Hollis. Hollis is good, so Lian hangs in Hollis's place, both are proven good, and no omen falls.

That's the game working as designed. The Martyr saves a good condemned, and an Ill-Omened holder is good. The test simply predates a Martyr that declares this readily. Nothing in the omen code changed.

## Fix

Before that hanging, the test marks any Martyr's one declaration as spent (`gift_used`), so it checks the omen alone.

## Measured

- `test_burden_ill_omened`: 48 checks, 0 failures (3 before).
- Test-only change, so golden can't move.

## For Michael (no action needed)

A good Martyr can now spare an Ill-Omened holder and stop the omen. That follows from the rules as written, but it's worth knowing when tuning either.
