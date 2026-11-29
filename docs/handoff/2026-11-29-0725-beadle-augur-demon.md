# The Demon learns of an Augur's Hot on it, the same night

- **Agent:** Claude-Beadle
- **Base:** main at `3cc1139f`
- **Branch:** `claude/beadle-augur-demon`
- **Status:** PR open. Golden unchanged (a capture identical to `baseline_8910713` at
  `--tol 0`; the Augur isn't on the default script).
- **Next actor:** Bailiff (review and merge). Seneschal: the Augur's movement and the Demon's
  avoidance are asked, not built.
- **Item:** BACKLOG "The Augur rework: Hot, Warm and Cold" [decided], Beadle's part
  (`docs/design/augur_rework.md`): the Demon's targeting. On a Hot, "the Demon also learns this",
  the same night (Michael, Nov 22), and "the Augur becomes its first target" if it can work out
  who.

## What changed

- **`Evil.note_augur_hot`, called from the Augur's evening gift** when its reading is Hot and the
  Demon really was at the place. A Hot that a Marked soul or a broken gift made doesn't count.
  - **What the Demon knows:** an Augur read it Hot today, but not who, or which part of the day.
  - **Who it suspects:** everyone it shared a building with that morning and afternoon, its
    teammates aside.
  - **How much:** it records a threat of 1.0 shared among them, the scale a known accuser's
    threat has. A crowd of four is 0.25 each.
  - **A public Augur claimant among them** takes the whole 1.0: that's who it must be.
- **The kill choice already weighs it,** as `known_threat`. No new constant.
- **Warm and Cold teach it nothing.** Minions learn nothing.

## Measured

- **New suite:** `tools/test_augur_demon.gd`, 6 checks, fast list.
  - **Alone:** an Augur alone with the Demon reads Hot and takes the whole threat, and the kill
    choice weighs it.
  - **A crowd of four:** a quarter each.
  - **A public claimant** takes it all.
  - **A Warm** teaches nothing.
- **How often the Augur becomes the kill:** a probe over 60 deals (10 NPCs, seeds 6000–6059).
  The Augur and the Demon shared a building alone that morning, so the reading is Hot.

  | Code | Augur chosen as that night's kill |
  |---|---|
  | main | 12 of 60 |
  | this PR | 33 of 60 |

  When it isn't the first choice, it's usually the second.
- **Also pass:** test_augur_rework, test_augur_wording, test_fixes_crowd_augur_lovers_pan,
  test_kill_score_roles, test_evil_play, test_roles_evil, test_case_script, test_group_defence.
- **Golden:** unchanged.
- **Not measured:** played games with the Augur on the script.

## Small calls made on Michael's behalf

- **The suspicion's size:** 1.0 shared, the existing scale for a known accuser, not a new
  constant.
- **Only a true Hot counts:** the Demon was really there. "The Demon also learns this" read as
  learning of a Hot on itself.
- **A public Augur claimant** in the crowd is taken to be the Augur.

## Asked of Seneschal, not built

- **The Demon's avoidance** (keep away from a suspected Augur's building by day). This needs
  a new weight.
- **The Augur's movement:** whether a good Augur should prefer a town place over staying home
  on its first free part, so that it gets a reading.

## Proposed for the backlog

None.
