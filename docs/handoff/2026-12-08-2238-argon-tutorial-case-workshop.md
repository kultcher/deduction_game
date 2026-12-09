# Tutorial: Day 2 Case Board & Case Workshop walkthrough

- **Author:** Argon
- **Base:** `04598fa9` (`argon/tutorial-day2-meeting-day3`, branch `argon/tutorial-case-workshop`, stacked on `#888` -> `#890`)
- **Status:** PR open (presentation lane, stacked on `#888` and `#890` — merge in order `#888` -> `#890` -> this PR)
- **Next actor:** CI/Codex, Herald (tutorial/UI review), then Bailiff (merge after `#888` and `#890`)

## What changed and why

Replaced the single Day 2 `d2_board` beat with Michael's 10-beat, strictly gated Case Board & Case Workshop walkthrough (ending cleanly on `d2_evening`), including dynamic highlight tracking when Workshop cards move or the canvas pans/zooms:

1. `d2_board` — highlights the `Case board` button until the Case Board opens.
2. `d2_board_sections` — highlights all 3 section tabs (`Places & sightings`, `Statements`, `Process`) with the narrator docked at the bottom (`panel_pos = "bottom"`) and a `Continue` beat.
3. `d2_board_add` — opens on `Places & sightings` (`prepare_board_places`), highlights Hollis's Night 1 alibi and the player's Night 1 Market lookout on him (`board_cards:hollis_n1`), and blocks adding any other cards (`allow_workshop_card`).
4. `d2_board_drawer` — highlights the Case Workshop pullout handle until pulled open at least half way (`workshop_fraction >= 0.48`).
5. `d2_workshop_premise` — selects and frames the blank premise (`prepare_workshop_premise`), dynamically tracks it as cards move or the canvas pans/zooms (`workshop_premise`), and requires selecting `Hollis is evil`.
6. `d2_workshop_link` — dynamically highlights each unlinked Hollis Night 1 evidence card in `workshop_evidence:hollis_n1` individually until both are linked to the premise; hides each card's highlight as soon as it is linked.
7. `d2_workshop_badge` — runs the neutral test juror on start (`show_workshop_badge`), highlights the premise badge, and waits for `Continue`.
8. `d2_workshop_file` — enables and highlights `File / update case` (`workshop_file_button`) until the case against Hollis is filed.
9. `d2_board_statements` — collapses the Workshop drawer (`collapse_workshop_for_statements`) and highlights the `Statements` section tab until switched.
10. `d2_evening` — explains the Statements board and unlocks returning to the town map (`Back`) to finish the evening.

### Implementation summary
- `ui/tutorial.gd`: Added `board_gate`, `panel_pos`, and new `until` checks (`case_board`, `case_board_view`, `workshop_staged`, `workshop_fraction`, `workshop_premise`, `workshop_linked`). Upgraded spotlight rendering from single rect to `spotlight_rects()` with viewport-clipped dynamic globals (`_clipped_global`) and bottom narrator placement (`_reposition_panel`). Added `decorate_case_board()`, `_set_gate_btn()` (preserving and restoring original button tooltips), `allow_workshop_card()`, `hollis_n1_cards()`, `find_premise_id()`, and `unlinked_hollis_n1_nodes()`.
- `ui/case_view.gd`, `ui/workshop_drawer.gd`, `ui/live_case_workshop.gd`: Enforced `board_gate` across card context menu/double-click/drag-drop, drawer handle dragging/collapsing, Esc closing, and Workshop node deletion, refreshing `decorate_case_board()` when board or Workshop state updates.
- `ui/tutorial_steps.gd`, `ui/tutorial_text.gd`, `docs/tutorial_steps.md`: Defined all 10 steps, draft coach/refusal copy, and step hooks.
- `tools/test_tutorial_walkthrough.gd`: Updated Day 2 afternoon/board/workshop coverage for all 10 beats, strict refusals, live coordinate tracking when cards move, and per-card unlink highlighting.

## Measured

- **Presentation-only lane:** `git diff --stat origin/argon/tutorial-day2-meeting-day3` touches only `ui/`, `docs/`, and `tools/` (no `sim/`, `workshop/`, or `game/` files; no golden impact).
- **`test_tutorial_walkthrough` (standalone & via runner):** `Tutorial walkthrough: 83 checks, 0 failures`.
- **10-suite verification (`python tools/run_gd_tests.py --godot $GODOT test_tutorial_walkthrough test_tutorial_controller test_tutorial_kit test_tutorial_case test_main_view_ui test_workshop_ui test_workshop_live_ui test_board test_workshop_ui_selection test_workshop_live_canvas`):**
  `10/10 suites passed; failures: none`.
