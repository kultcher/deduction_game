# Case board sounds (Herald, Dec 19)

**Agent:** Claude-Herald · **Base:** main at 3e8ff74 (after #1124) · **Branch:** `claude/board-sounds`
**Status:** PR open · **Next actor:** Bailiff (review and merge), then Michael (listen in game)

## What changed and why

Michael's second batch of sounds (Dec 19): the six priority-1 sounds of the sfx catalog's §3.

- `ui/sfx.gd`: six new kinds (pin, pickup, drop, workshop, link, file), `Sfx.cue(node, kind)`
  for call sites, and pick-up and drop following every card drag through the drag notifications.
  A card dropped into the Workshop plays only the Workshop's slide.
- Cues: `main.gd` plays the pin once per refresh that brings new cards (silent when a case is
  dealt). `workshop_drawer.gd` plays the slide when a card goes into the Workshop.
  `case_workshop_canvas.gd` plays the knot when a link is made. `live_case_workshop.gd` plays the
  wax seal when a case files. A refused link or filing plays Refuse. The File button no longer
  plays Commit itself, so a refused filing isn't heard as a success.
- `assets/audio/sfx/board_*.wav`: six clips. The pin layers the card deal and the tack. The drop
  is played softer than the pin ("a bit too strong", Michael). The knot is boosted ("very
  quiet", Michael).
- `docs/audio/sfx_catalog.md`: the board table as built.

## Measured

- `tools/test_ui_sfx.gd` now covers the board kinds, cue, the pick-up on a real drag, the drop,
  the drop skipped after the Workshop slide, and the pin: silent at the deal, once for two new
  cards. The new cards are appended by hand, which the test comments.
- Passed locally: test_ui_sfx, test_board, test_workshop_ui, test_workshop_live_ui,
  test_workshop_live_canvas, test_workshop_ui_selection, test_workshop_canvas, test_workshop_nav,
  test_workshop_pan, test_ui, test_ui_controls, test_main_view_ui, test_tutorial_walkthrough,
  test_control_flow, test_audit_ui.
- A real launch plays nothing at start and logs no script errors. Headless runs stay silent and
  golden is untouched.

## Licences

- The tack (266894, pfranzen) is CC-BY 4.0, so it needs a credit. I'll add it to the credits branch.
- Old_book.ogg (the Workshop slide) and the knot recording have no Freesound ID. Their sources
  are still to be confirmed with Michael.
- The rest are CC0.

## Not done

- The knot runs about 1.4 s, longer than the catalog's 0.3 s for board sounds; Michael to judge.
