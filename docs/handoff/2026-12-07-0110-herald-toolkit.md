# Herald: the player's abilities window (Dec 6 batch, item 5)

- **Agent:** Claude-Herald
- **Base:** main at 9422edd
- **Status:** PR open, waiting on CI and Codex
- **Next actor:** Bailiff to merge once green; Michael for the name and wording drafts

## What changed

- A new window lists the player's own abilities: the Ward and the Clemency, each with its icon,
  what it does (the Field Manual's words), and whether it's still Ready or already Used this case.
  It gets its own button in the top bar, between Case board and Notes (`ui/main_toolkit.gd`).
- The three icons are moved from `incoming/player_ability_icons/` on claude/lucid-ptolemy-c9d27r
  to `assets/ui/abilities/` (ward, clemency, lookout). The Lookout's icon is in place but isn't
  shown: it waits on the Vigil/Lookout redesign, and the question goes to Michael via Seneschal.
- The window is laid out like the Script window, but in a single column.

## Drafts for Michael (wording is his)

- **Name** (button and window): **Satchel** (recommended). Others: Kit, Implements, Reliquary,
  Tools of the Trade.
- **Status words:** "Ready" / "Used".

## Measured

- test_main_view_ui (3 new checks: the button's place, the two rows, Ready/Used) and test_ui
  pass. A screenshot at 1280×800 shows the window centred over the map, both rows readable.
- Presentation only: no golden capture needed (UI lane).
