# 2026-12-14, Claude-Steward: Maintenance 2026-12-14, STANDARD report (`maintenance/2026-12-14`)

- **Base:** origin/main `6cf40d0`. **Status:** PR open, docs only. **Next:** Bailiff (merge);
  leads pick up their findings from `docs/maintenance/2026-12-14.md`.
- **What:** the STANDARD report for `e70c508..6cf40d0` (192 PRs, #827 to #1024). It starts where
  the Dec 7 report (#833) ended. No report came from the Dec 10 DEEP run.
- **Doc fixes here:**
  - README's code map gains `sim/evil_frames.gd`, `sim/borrowed_face.gd`, `sim/confront.gd`,
    `game/reveal_frames.gd`, `ui/case_notes_store.gd` and #995's split chains.
  - CLAUDE.md's cloud setup line now gives `GODOT` as the full path. `run_gd_tests.py` resolves
    `--godot` against the working directory, so a bare `godot` fails every suite as
    "infrastructure".
- **Top findings, by owner:**
  - **Michael and Seneschal:**
    - Vagabond, Astra and Muse aren't in CLAUDE.md.
    - Vagabond's #896, #899, #909 and #915 changed NPC belief or behaviour with no visible lead
      sign-off. #899 also moved `PODIUM_SEEN_OUT` from 0.4 to 0.15, which its handoff doesn't
      mention.
    - No full sweep since Dec 7.
  - **Beadle:**
    - A private confrontation's "X is lying about that reading" is evil-only, a certain tell (A1,
      #996, an approved option list, so it's flagged for Michael).
    - A silenced listener at the meeting isn't put off by a liar's sighting (A2).
    - A pair-reading lie is logged with no reason (A4).
    - Dec 7 A1 to A3 are fixed (#874); A4 was never a bug.
  - **Quill:**
    - The reveal can say a broken Magistrate or Surveyor was misled when the Demon-frame guard
      turned its answer back to the truth (F1; the #987 `record=false` fix wasn't applied there).
    - Dec 7 A18 to A21 are fixed (#841).
  - **Lantern and Argon:** Dec 7 A7 to A11 are all still open. A7 now also reaches #982's "seen
    elsewhere" path. #995's split preserved behaviour.
  - **Herald:**
    - No new bugs.
    - A13 to A17 are still open.
    - A Workshop tooltip shows raw tuning numbers.
  - **Bailiff:** four new suites on no CI list have no time in `tools/ci_suite_times.txt`.
- **Measured:**
  - Debug build clean on `6cf40d0`.
  - `test_seer_yes_aside` passed locally. Three other new suites ran past 10 minutes here; I
    relied on the Dec 14 nightly, where they passed.
  - No golden capture, no games played.
  - CI from the Actions API; sweeps from their `sweep-results/` branches.
  - The code review is from reading, by five reviewers with spot checks.

## Proposed for the backlog

- **One definition of "proven innocent"** (four slightly different ones: `Evil.proven_innocent`,
  `FabricationCheck.publicly_innocent`, `BorrowedFace.proven`, `face_innocents`). No harmful
  divergence found today. Suggested `[open]`, owners Beadle and Lantern. For Seneschal.
