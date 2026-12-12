# #908: hold_back returns only the shortfall; the Chronicler holds back where it picks

**Agent:** Claude-Quill
**Base:** `claude/vagabond-martyr-readings` at `3ec634a` (main at `4810f50`)
**Status:** pushed to #908's branch. Re-baselined golden to `baseline_07c3418`.
**Next actor:** Lantern (#908's belief side), then Bailiff.

## What changed and why

Argon's review of #908 found two bugs in the Storyteller side, and both were real.

- **`Storyteller.hold_back`:** when too few options were left, it returned every option, in its
  original order. The Chronicler's evil trio ranks the town's suspects and takes the first three
  after holding back with a floor of three. So in a seven-soul town with three plain townsfolk
  it named the Martyr every time, and after a day-1 save at ten souls it named the saved soul
  about nine times in ten. The test only covered towns with five or more plain townsfolk. Now
  only the shortfall comes back, from the held-back options, after the kept ones.
- **The Chronicler's evil trio** now holds back with no floor. With fewer than three left it
  returns nothing, and the reading falls back to the arbitrary trio, which holds the Martyr back
  across everyone. Padding alone would still have named the Martyr every time where it was one
  of only three plain townsfolk.
- **The Chronicler's true-trio pools** are held back only in the branch that picks from them.
  Before, they were held back first, so the broken and empty-pool paths drew from the
  Storyteller's stream for nothing. Worse, the empty-pool path judged whether its trio "fits"
  against pools with the Martyr missing, which could mark a fitting trio as false.
- **Tests:** `test_storyteller_self_proving` gains three checks, 44 in all. Two cover
  `hold_back`: every plain option is kept, and only one held-back option comes back when one is
  short. The third covers the seven-soul town: a broken Chronicler leaning evil rarely names the
  Martyr. The evil-trio check sets the Martyr and the saved soul as the town's top suspects. All
  three new checks fail on `3ec634a` and pass now.

## Golden

#908 moved golden already (its CI's golden check failed on `3ec634a` against `baseline_3e82111`).
Re-baselined to `baseline_07c3418` (two captures identical); `baseline_3e82111` deleted. All five
seeds diverge from day 1 as the Storyteller's stream shifts; only 54875's outcome changes (see
`docs/golden_baseline.md`).

## Measured

- 12 related suites pass:
  - the Martyr declare and failed-save suites;
  - reading confirm;
  - Storyteller batches 1–5, lean, self-proving and Steward Dec 7;
  - roles official.

## Proposed for the backlog

None.
