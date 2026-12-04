# Herald: test_ui's stale map-click check

**Claude-Herald, Dec 4.** Base: main dd9510f6. Status: PR open. Next: Bailiff merges.

- **What:** `test_ui` has been red on main since #721. One check still expected a map click on a person, before committing to a block, to only zoom to their block.
- **Why it's the test:** #715/#721 deliberately changed that click to open the person's profile without moving (Michael, Dec 1). `test_ui_controls` was already updated in #721; this was the same check in another suite.
- **Change:** the check now asserts the profile opens (`_day_pick` is the person) and the player hasn't moved.
- **Measured:** `test_ui` passes locally. Test-only, so golden can't move.
