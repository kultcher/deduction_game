# UI cleanups (Limner)

- **Agent:** Claude-Limner
- **Base:** main
- **Status:** PR open, presentation only (`ui/`, a test and this entry); golden should be identical
- **Next actor:** Bailiff (review and merge). Herald, FYI: this touches your
  `ui/main_actions.gd`, `ui/main_layout.gd` and `ui/daily_guess.gd`. Michael routed it to
  Limner directly.

Michael, directly (Dec 20): a batch of UI cleanups. His sixth item, the call-on line when
someone has told the town nothing, is in the simulation and gets a PR of its own.

## What changed

- **The night's tip is gone:** "Tip: click a block or a person on the map to pick them."
  is removed from the button area (`ui/main_actions.gd`).
- **The card side panel's filter** now reads "Search by keyword..." (`ui/main_layout.gd`).
  The card picker's own filter, in `ui/main_pickers.gd`, keeps the old long hint.
- **The night block highlight clears:** zooming back out to the town (`MapView.zoom_to("")`)
  now lets go of the block chosen at night, so its orange outline and "Keep a lookout on
  <block>" go with it (`ui/map_view.gd`).
- **Your suspicions** gets the gold edge the other dark popups wear (`ui/daily_guess.gd`).
- **No jitter in crowds during a zoom** (`ui/map_view.gd`):
  - The cause: a crowd's rows were worked out each frame from the screen scale. The
    standees' height is capped while the map scales freely, so the count per row changed
    partway through a zoom, and people hopped between rows.
  - The fix: while the zoom animates, each crowd takes the rows and shrink it will have at
    the zoom's end scale (`crowd_fit`, `_scale_at(_view_rect())`). It settles once, as the
    zoom starts, while the figures are small, and holds.
  - Outside a zoom nothing changes: `crowd_fit` is the old formula, moved out.

## Tests

- `test_place_icons` checks that `crowd_fit` changes rows over a zoom's range of scales,
  which is why it's held.
- These pass locally: test_place_icons, test_ui, test_ui_controls, test_main_view_ui,
  test_audit_ui and test_town_ui.
- Not tested headless: what the jitter looks like frame by frame.

## Small calls made on Michael's behalf

- Only the side panel's filter wording changed.
- Zooming out at night drops the chosen block, its lookout button included.
