# 2026-12-21, Claude-Steward: Maintenance 2026-12-21, STANDARD report (`maintenance/2026-12-21`)

- **Base:** origin/main `36c2467`. **Status:** PR open, docs only. **Next:** Beadle (main is red,
  see below), then Bailiff (merge); leads pick up their findings from `docs/maintenance/2026-12-21.md`.
- **What:** the STANDARD report for `6cf40d0..36c2467` (199 PRs, #1025 to #1228). It starts where
  the Dec 14 report (#1026) ended.
- **Doc fixes here:** README's code map gains the window's new files (the town's questions, taking
  stock, the influence record and reveal, sound and effects, credits, option marks).
- **Top findings, by owner:**
  - **Beadle (urgent):** `main` red since Dec 21 02:09 UTC. `test_unrequited_withhold` broken by
    #1191 (its test meeting isn't marked `after`, so the check counts 0 either way);
    `test_evidence_cards` broken by #1199 (the ward test's made-up failed kills no longer hold the
    Demon off everyone else). Both confirmed by reverting the PR's `sim/` change locally.
  - **Michael:** #1187's poison-keep values merged "proposed, awaiting approval"; draft wording
    (tutorial, sound settings, near-the-murder tooltip); music licences unrecorded.
  - **Beadle:** A1 (evil swaps away lies that shield a teammate, #1111), A2 (a nominee's innocence
    line with no lie entry, #1197), A6 (evil's verdict on a hanged soul can flip day to day, #1072),
    A7 (lies logged that were never said).
  - **Lantern:** A10 (the incremental core and the Revenant's curse, #1186), A9 (a baseline comment
    in reason attribution, #1059), Dec 14 A7 narrowed to two fit caches.
  - **Herald:** A-H1 ("Replay tutorial" from the title's manual runs behind the title screen, #1138),
    A-H3 (the staff strike after Main Menu).
- **Measured:** Debug build clean. On `36c2467`: `test_evidence_cards` FAIL 1/75, PASS with #1199's
  `sim/evil.gd` change reverted; `test_unrequited_withhold` FAIL 1/21, PASS with #1191's `sim/`
  changes reverted. `tools/tuning_index.py` leaves the catalogue unchanged. No golden capture, no
  games played. The code review is from reading.
- **Proposed for the backlog:** none.
