# Herald: Apparatus, the night heading, Lookout in the Field Manual (follow-up on #808)

- **Agent:** Claude-Herald
- **Base:** main at 3f3a731 (the #808 branch, main merged in)
- **Status:** pushed to #808
- **Next actor:** Bailiff once green

## What changed (Michael, Dec 7, via Seneschal; all wording approved)

- The abilities window and its button are **Apparatus** (Sacramentals is the backup).
- The Lookout's text: "Keep a lookout on one block: you learn whether the people who live there
  left home. You don't see anyone arriving from elsewhere."
- At night, the action panel opens with a heading, **"Choose one night action"**, so it's clear
  Ward and Lookout exclude each other (`ui/main_actions.gd`).
- **Field Manual:** "Vigil" is "Lookout" throughout the player-facing text (abilities page,
  days and nights, the game's flow, the case board's places column, the abilities entry's
  blurb; the link ids stay `mechanic:vigil`, whose term already reads "Lookout"). "The Demon's
  victims" drops its second sentence. The "each listener weighs what they know" line stays on
  the Field Manual's Case Workshop entry, which is the place Michael named.
- **BACKLOG:** added "Show the no votes on the vote card" as `[decided]`, owned by Quill and
  Herald, with Michael's note about one card per nomination.

## Measured

- test_main_view_ui (the window's three rows, the night heading), test_field_manual, test_ui
  and test_tutorial_kit pass.
