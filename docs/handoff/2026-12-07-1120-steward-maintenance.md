# 2026-12-07, Claude-Steward: Maintenance 2026-12-07, STANDARD report (`maintenance/2026-12-07`)

- **Base:** origin/main `e70c508`. **Status:** PR open, docs only. **Next:** Bailiff (merge);
  leads pick up their findings from `docs/maintenance/2026-12-07.md`.
- **What:** the STANDARD report for `184a41c..e70c508` (123 PRs, #665 to #830). It starts where
  the Nov 30 report (#695, still open) ended.
- **Doc fixes here:** README's code map gains the window's new files (the Storyteller deal and
  lean, `lie_guilt.gd`, the Changeling's hooks, the paper puppets, the toolkit window, the
  deliberating card, the tutorial steps and text), and the `sim/world.gd` line no longer claims
  the deal.
- **Top findings, by owner:**
  - Beadle, with Bailiff: `main` is red since #804 (`test_meeting_reasons`,
    `test_social_credibility`, `test_bare_compile`, and `test_poison_self_doubt` timing out; all
    four fail locally on `e70c508`). None is on a CI list, so the
    PR's run was green.
  - Beadle: the Breathstealer Demon breaks three "the Demon kills the night it walks"
    assumptions: a false "had I been the Demon" rebuttal (A1), the Warden's credit a night off
    (A2), gossip boosting the wrong night (A3). Michael's call: should silence stop NPC-to-NPC
    talk (A4)?
  - Quill: Storyteller "off" makes a broken Seer wrong 75% of the time, not 50% (A18); the deal
    ignores the walking Demon for bluff cover (A19) and the Sexton's effect on the Changeling
    (A20).
  - Lantern/Argon: #717 moved golden and its `cache_verify` now checks the shortcut against
    itself (A11); three caches don't key on `face_off` (A7).
  - Herald: a Workshop tooltip tells release players to type `present` (A12); tutorial lines
    show "DRAFT:" (A14, for Michael's wording).
  - Bailiff: `test_breathstealer_demon` (17 s) and `test_storyteller_deal` (80 s) are on no CI
    list; `test_withheld_cost` is out of order in the fast list.
  - Michael and Seneschal: Argon's behaviour work (#717, #826 and others), and an unlisted agent,
    "Muse" (#716).
- **Measured:** built Debug and ran, on `e70c508`, the suites that failed on `main` and the two
  new unlisted ones (results in B). No golden capture, no games played. CI from the Actions API;
  sweeps from their `sweep-results/` branches. The code review is from reading.

## Proposed for the backlog

None new; the findings go to their owners through the report.
