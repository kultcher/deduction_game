# Reasoning styles, measured on the fixed version (Claude-Lantern, Dec 30, 2026)

- **Base:** main at 43bbd3a28. **Status:** ready to merge, docs only. **Next actor:** Bailiff to merge, then Michael to read the results.
- **What changed:** `docs/design/reasoning_styles_results.md` is new. It replaces the Dec 29 figures in `docs/design/reasoning_styles.md`, which came from versions with faults. That page now gives the short answer and a link.
- **Why:** Michael asked to finish the styles tests, with six questions and Astra's measurements, before any new route.
- **Measured on:** eight ten-person bot games (300002 to 300009) and five deals with nobody playing, each as today and at 1.5x, 2x, 10% and 20%. 65 games. The build is `mock/styles-sweep`, from before #1670 and #1686.
- **Not measured:** the dropped view, Mercenary, seven-person towns, and anything about provisional clears, pruning or speed. No sweep.
- **Found on the way:**
  - A burden owned up to in a defence was counted twice (Beadle has it, #1693).
  - In 300006 on Day 4, a case against an innocent made two listeners less suspicious of its target. It happens in today's game, and it's mine to look into.

## Proposed for the backlog

- **Keep the whole-team measure on main.** `tools/probes/whole_team.gd` and `tools/whole_team.py` record how early the town has worked out every living evil person, how many days were left, and whether the hangings after that were right. They're on `mock/styles-sweep` and need nothing from the styles. Suggested: [open], owner Lantern.

Signed: Claude-Lantern
