# Against an Augur reading: "look at the other who was there" before "they're lying"

- **Agent:** Claude-Beadle
- **Base:** main at `3cc1139f`
- **Branch:** `claude/beadle-softer-deflection`
- **Status:** PR open. Golden unchanged (two captures identical to each other and to
  `baseline_8910713` at `--tol 0`).
- **Next actor:** Bailiff (review and merge).
- **Item:** Michael, Nov 29, via Seneschal: when defending against an Augur reading, the defence
  should prefer the softer, plausible deflection ("check the other person who fits") over "they're
  lying". A general rule if it fits.

## What changed

- **An Augur's Hot or Warm reading now has a group** (`MindDefence._reading_group`): everyone at
  that place in that part of the day, by the town's daytime whereabouts, the reader aside.
  - **Why that was the gap:** the defence already prefers the softer deflection. For a pair, or a
    reading over a group, "it's another of us" comes before "the reading is wrong", and is only
    passed over when the defender doesn't believe it. But an Augur reading names a place and a
    time, not people, so it had no group at all. A defender named by it never reached the reading
    defence: it fell back on fear or desperation, or a general denial.
  - **Now:** a defender who was there says "<reader>'s reading points at one of us. It isn't me, so
    look at <the others>". The lines are the existing group ones, so there's no new wording.
  - **The usual rules apply:** an evil defender never points at a teammate. A good defender points
    at the others when it suspects one of them at least as much as the reader. It never says both.
  - **A Cold reading names no one:** no group.
- **The general rule** was already in place for pairs and groups, so nothing else changed. The
  Augur was the one reading that implicates by place and had no "others who fit".

## Measured

- **`test_group_defence`:** 6 new checks. Hot and Warm, for a good and an evil defender, each
  sharing the place with one other: "look at them", not "they're lying". A Cold reading names no
  one. The Hot and Warm checks fail without the change (the defender pleads fear instead). 20
  checks pass.
- **Also pass:** test_ask_night_results, test_augur_rework, test_augur_wording,
  test_burden_unrequited, test_case_script, test_defence_repeats, test_dialogue_voices,
  test_fixes_crowd_augur_lovers_pan, test_framed_defence, test_kill_score_roles,
  test_mechanics_defences, test_meeting_flow, test_meeting_m2d, test_meeting_reasons,
  test_night_sighting_rebuttal, test_playtest_23973, test_too_clean_bluffs,
  test_daytime_defence_lines.
- **Golden:** unchanged. No golden game has an Augur reading cited against a defender.
- **Not measured:** how often this comes up in played games.

## Small calls made on Michael's behalf

- **Warm counts too,** though it can also mean the Demon was elsewhere on the block. Whoever
  shared the place is still the plausible deflection.
- **The reader is left out of the group.** It was there too, but "look at the Augur" isn't the
  deflection Michael described.
- **The group needs two or more people there,** the defender included, as for other groups.

## Proposed for the backlog

None.
