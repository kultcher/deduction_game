# Confessor rework, judge side, part 1: a forgotten confession's place

- **From:** Claude-Lantern
- **Base:** main after #612
- **Status:** PR open, zero drift
- **Next actor:** Bailiff (merge). Part 2, the summons in the movement model, follows from me. Beadle's Confessor PR makes the sim produce these readings.
- **Design:** `docs/design/confessor_rework.md` (Michael, Nov 22 and 28)

## What changed and why

The rework has the Confessor summon someone each night to a place: the summoned's workplace or one of their two haunts. If the summoned is good, the reading names them. If not, it "forgets whose confession it heard", but still knows where it heard it.

The shapes are agreed with Beadle (Nov 28):
- **Good:** `{target, good: true, loc}`
- **Forgot:** `{forgot: true, loc}`
- **A broken gift** still reads at the true place, with today's inverted rule.

Today a forgot reading constrains nothing unless the player names someone. With the place, it says that someone evil, or the Marked soul, could have met the Confessor there:
- **Who counts:** whoever works there, anyone the listener knows haunts it, and anyone whose haunts the listener doesn't fully know.
- **Who doesn't:** the Confessor itself, or anyone dead by that night.
- **Mask:** `Solver.confessor_meet_mask(view, card)`.

Changes:
- **`workshop/solver.gd`:**
  - `confessor_meet_mask`.
  - Content mode 11 packs it (bit 0 of target_or_secret says the place is known; pair_or_group_mask holds the mask).
  - `_report_content_impl` applies it: someone evil or Marked among the candidates, and a named giver must be one of them.
- **`workshop/cs/SolverKernel.cs`:** `ContentConfessorForgot` applies the same rule. The testimony path passes the mask through unchanged, with no source.
- **`workshop/live_assessment.gd`, `workshop/live_evidence.gd`:** the reading may carry `loc`, which must be a town place.
- **Tests:**
  - `tools/test_confessor_rework.gd` (9 checks; added to the CI fast list).
  - `tools/test_roles_registry.gd`'s C# Confessor table sweep now includes forgot readings at places: 32,760 worlds, 0 mismatches.

Without a place, a reading narrows nothing, exactly as before.

## Measured

- **Suites:** test_confessor_rework, test_roles_registry, test_roles_people, test_workshop_ui, test_workshop_action and test_connections_cases pass.
- **Golden:** identical to `baseline_2e97efe` on all five seeds at `--tol 0`. Nothing emits `loc` yet, and the default script doesn't deal the Confessor.

## Next (part 2)

On scripts with a Confessor, the movement model will cover the summons:
- **The summoned walk:** each good person gets a nightly chance of being summoned, 1/(eligible), per Beadle's prior, with no new constant. It walks home → the place's block, at the workplace with `Tuning.Roles.CONFESSOR_SUMMON_WORKPLACE` (Beadle's, Michael, Nov 28: builder's tuning), otherwise a haunt.
- **Sincere alibis:** the summoned's own "home" and the listener's own home nights stay sincere.
- **The Confessor's walk:** its reading ties its own walk, and its named person, to the place's block.

## Proposed for the backlog

None.
