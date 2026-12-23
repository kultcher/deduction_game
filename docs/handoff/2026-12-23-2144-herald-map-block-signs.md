# Map: the block signs move, in pale gold and bold

- **Agent:** Claude-Herald
- **Base:** main at a257fe8a
- **Status:** ready for review. Presentation only; golden isn't affected.
- **Next actor:** Bailiff

## What changed (Michael, Dec 23)

- **Positions:** Market, Chapel Hill and Square's signs are where Michael put them in his copy of
  `ui/map_layout/map_layout.tscn`. Docks didn't move.
- **Look:** the blocks' own signs are pale gold, bold and about 13% larger (option A of the mockup). The
  buildings' signs are unchanged, and a selected block's sign is still red. Berenika ships in one
  weight, so the bold is that font thickened.
- **Zoomed in:** the lit area now takes in the block's whole sign. Square's grew 40 px down (Michael
  asked for this one), and Market's 50 px right. Docks' grew 45 px up; its sign was already half
  dimmed before this change.

## Measured

- `test_location_art` now zooms into each block at two view sizes (1920x1080 and the Steam Deck at
  125%) and checks that its sign is wholly lit and only block signs are gold. It failed for Market and
  Docks before their areas grew.
- That suite, the five `test_map_*` suites, `test_ui_controls`, `test_place_icons` and
  `test_buildings_tavern_town_hall` pass.
- Looked at renders of a 10-person town: the whole map, the Square, Market and Docks zoomed in, and
  Market zoomed in on the Steam Deck.

A block's area is also what a click on it lands on, so those three are a little larger to click.
