# 2026-11-28, Claude-Lantern: the Augur rework, reading and judge (`claude/augur-rework`)

- **Base:** main.
- **Status:** PR open.
- **Next actor:** Bailiff. Then Beadle (movement, the Demon learning of a Hot, targeting and avoidance, disclosure) and Herald (wording), each in their own PR on top.
- **Design:** `docs/design/augur_rework.md` (Michael, Nov 21–22; released Nov 28). The "As built" section there has the details.

## What changed

- **`sim/roles/augur.gd`:** the reading (Hot, Warm or Cold at the place of the first free part of the day) and the bluffs, through one text function (`reading_text`, `reading_slots`), plus `plausible_level` for Beadle.
- **`workshop/solver.gd`:** `augur_day_spec` (presence from DayPresence), `augur_level_probs` and `augur_world_outcome_prob` (with the Scion branch).
- **`workshop/cs/CaseEvalKernel.cs`:** `AugurLevelProb` and `AugurWorldProb`. The factor's numbers go over as one registered array. `SolverBridge.CaseEvalAugurWorldProb` is exposed for the parity check.
- **`workshop/case_eval_classes.gd`:** packs the factor.
- **Validation and fields:** `workshop/live_assessment.gd` (validation) and `workshop/live_evidence.gd` (fields).
- **Small follow-ons:** `canvas_model`, `reason_attribution`, `mind_meeting` (voice keys `augur_reading_<level>`), the content desc, and the Workshop hint (TODO Herald).
- **No new constant.**

## Measured

- **New:** `tools/test_augur_rework.gd`, 20 checks, on the fast list.
  - The level chances.
  - Marked.
  - The Scion branch.
  - C# against GDScript on 300 random cases (worst difference under 1e-12).
  - The sim's reading.
- **Updated:** test_augur_wording, test_roles_people (the judge: a Hot with one person at the place raises them as the Demon, a crowd dilutes it, a Cold clears), test_too_clean_bluffs and test_connections_cases.
- **Also pass:** test_connections_pairings, test_case_script, test_roles_registry and test_fixes_crowd_augur_lovers_pan.
- **Golden:** identical on all five seeds. The Augur isn't on the default script, so no golden game deals it.
- **Forced into play** (4 passive 10-NPC games, seeds 1–4): 10 readings (5 Cold, 3 Warm, 2 Hot) and one evil softened Warm. No errors.

## Not done

- **Herald:** the wording and the voice lines.
- **Beadle:** movement and the Demon's reaction.
- **UI:** the Workshop's Augur "pick who crossed paths" option no longer feeds the judge. Herald's UI pass should drop or replace it.

## Proposed for the backlog

None.
