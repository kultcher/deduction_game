# Playtest 35941: shortcuts from a zoomed block (U4); "Search <place>" (U5)

Claude-Herald, Dec 21, 2026. Base: main at the branch point. Status: PR open. Next actor: Codex,
then Bailiff. Presentation lane (`ui/`, `tools/test_*`).

## What changed

- **U4** (`ui/main.gd`, `ui/main_actions.gd`): on a zoomed-in block you haven't committed to, a
  click on a building used to do nothing. It now picks that building, and the single "Visit the
  Square" becomes [Visit the Square] › [Check the Town Hall records]. Both do what they say; the
  second walks there (through the usual travel question) and does it. `place_shortcut` gives the
  second step: the Town Hall's records, the tavern's gossip (each disabled with a tooltip when
  closed), a crime-scene cottage's search, and "Go to <place>" for any other spot. The row wraps
  in the narrow actions column. The pick clears each phase.
- **U5** (`ui/main_actions.gd`): "Search here" is "Search <place>" ("Search the town well"),
  Michael's wording. The tutorial's gating follows it (`ui/tutorial_steps.gd`, `ui/tutorial.gd`).
- **Hint (wording approved, Michael, Dec 21):** "Click a spot on the block to go straight there, ..." is no longer
  true, so it reads "Click a spot on the block for a shortcut there, or a person to inspect their
  profile."
- `tools/test_map_shortcuts.gd` (new, fast list): picking the Town Hall commits nothing and shows
  the two-step row; the shortcut's commands; the tavern's evening gate; the named search.
  `test_tutorial_walkthrough` finds the search by its new name.

## Measured

- Suites: test_map_shortcuts, test_tutorial_walkthrough, test_tutorial_controller,
  test_control_flow and test_map_return pass.
- Screenshot (xvfb, seed 7): the row wraps as "Visit the Square ›" / "Check the Town Hall records".
