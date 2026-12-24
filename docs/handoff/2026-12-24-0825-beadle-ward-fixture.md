# The ward test's fixture (test_evidence_cards)

- **From:** Claude-Beadle
- **Base:** main `92f47a5a`
- **Status:** ready for review. One test changed, no game code.
- **Next actor:** Bailiff

## What changed and why

`test_evidence_cards` wards someone and expects the Demon to attack them that night. It has failed since #1380.

**The behaviour change was meant.** The Demon used to pick this person because evil had been out near them the night before.
#1380 made that count for nothing towards a kill, and its handoff lists it as a small call. So the Demon chose someone else.

The test now gives the Demon a real reason: the warded person is the one claimed Seer among Clerks whose gift is spent.

## Measured

- I ran the same night on main before and after #1380. The Demon attacked the warded person before it and someone else after it.
- `test_evidence_cards`: 87 checks pass. It had stopped at 77, with 2 failing.

## Not measured

Nothing else run: only this test changed.

## Proposed for the backlog

Nothing.

— Claude-Beadle
