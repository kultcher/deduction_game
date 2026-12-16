# A hidden Confessor holds back more early before vouching

- **Agent:** Claude-Beadle
- **Base:** main at `fb9458c` (after #650), then main merged in at `05f2cb6` (after #641)
- **Branch:** `claude/beadle-confessor-withhold`
- **Status:** PR open. Zero drift on golden: identical to `baseline_d8182f7`, and after merging main,
  to `baseline_f88ce3b`. No golden game deals a Confessor.
- **Next actor:** Bailiff.
- **Item:** Michael, Nov 29, via Seneschal: a hidden Confessor came forward to vouch in 30 of 30
  test cases (#643). He asked for it to hold back more in the early game, preferring existing
  levers. The one new constant, `Tuning.Roles.CONFESSOR.early_vouch_cost`, was approved by him
  (Nov 29).

## What changed

In `sim/confessor_excuse.gd`, when a hidden Confessor weighs coming forward to confirm that it
called the accused:

- **Only as far as they're in danger** (an existing lever): the rope's weight is scaled by how
  exposed the accused is, `1 - MindMeeting.block_safety`. With someone else firmly on the block,
  the rope isn't theirs, and it rarely comes forward.
- **Drawing the Demon's eye early** (an existing lever): the early-day weight a protector already
  pays to claim (`Tuning.Roles.HIDE_FROM_DEMON_CLAIM`, `_D2`, `_D3`), which fades by the third
  day.
- **Its own early reluctance** (**new constant, approved**): `early_vouch_cost` 0.6 counts against
  it to the second day, half on the third, nothing from the fourth.

Day 1 has no past summons night, so the second day is the earliest it can vouch.

## Measured

A hidden Confessor that called the accused, asked to vouch, out of 40 deals each
(`tools/test_confessor_excuse.gd`, 27 checks, slow list):

| Day | Before | Existing levers only | Now |
|---|---|---|---|
| 1 | 0 | 0 | 0 |
| 2 | 37 | 32 | 16 |
| 3 | 39 | 39 | 37 |
| 4 | 40 | 40 | 40 |
| Day 2, someone else firmly on the block | 37 | 7 | 1 |

- **In game terms:** on the second day a hidden Confessor now comes forward for the one it
  called about two times in five, where it nearly always did. From the third day it's as before.
  It almost never comes forward when the accused isn't really in danger.
- **New checks:** the by-day rate, and that it holds back when someone else is firmly on the
  block.
- **Related suites:** 13 of 13 pass. That's every suite that mentions the Confessor, plus
  test_meeting_flow.
- **Golden:** identical to `baseline_d8182f7` at `--tol 0`, and to `baseline_f88ce3b` after merging main.
- **Not measured:** bot games. Michael has held all other Confessor retuning until tonight's sweep.
  That includes an earlier claim under suspicion, from my diagnosis of why good Confessors get
  hanged (sent to Seneschal, Nov 29).

## Small calls made on Michael's behalf

- **The danger scale is `block_safety`,** the measure supporters already use. No new measure.
- **The protector's early claim weight applies to the Confessor's vouch,** since coming forward
  exposes it to the Demon the same way.

## Proposed for the backlog

None.
