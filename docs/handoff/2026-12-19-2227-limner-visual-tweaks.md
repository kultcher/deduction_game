# Visual tweaks from Michael's Dec 19 batch (Limner)

- **Agent:** Claude-Limner
- **Base:** main at afb4eee (after #1123, Pirata One)
- **Status:** PR open, presentation only; golden should be identical (no `sim/`, `workshop/` or `game/` files)
- **Next actor:** Bailiff (review and merge)

Seneschal routed Michael's batch of visual tweaks (Dec 19) to Limner while Herald works on
sound. This PR covers items 1, 2, 3, 5 and 7. Items 4 (profile trait display) and 6 (the VN
name centred in Pirata One) are mock-ups first and go to Seneschal separately.

## What changed

1. **The conversation portrait stands on the bottom edge.**
   - Before: the portrait box is wider than the tall art fills, so the art, centred in it,
     hung about 11 px above the conversation's bottom edge (measured at 1920×1080).
   - Now: the box's top comes down to the art's height, so the art fills the box and
     stands flush on the edge. This applies to still portraits and to paper puppets.
   - An item (a crime-scene trace) keeps its centred frame.
   - Code: `ui/day_conversation_view.gd`, `_seat_portrait()`, re-run on resize and on each
     texture change.
2. **Cast list:**
   - The haunt icons sit 4 px further in and 2 px lower, clear of the plaque's top corner.
   - The status line sits 2 px higher.
   - The row height is unchanged, since the row didn't need more room.
   - Code: `ui/cast_list.gd`.
3. **The script preview names the town size.**
   - The heading now reads "The Usual Sinners #13809 (10 townsfolk)", in Michael's
     format. A dynamic script reads "Dynamic #13809 (10 townsfolk)", because its name
     already carries the number.
   - Code: `ui/new_case_screen.gd`, `preview_title()`.
5. **"Your private theory" is gone from above the map.**
   - The label, its two writers and its variable are removed (`ui/main.gd`,
     `ui/main_layout.gd`).
   - The case board's own theory line is untouched.
   - The map gains the line's height.
7. **Clicking a dropdown's button while it's open closes it.**
   - Before: the click closed the plaque panel (an outside click), then reached the button,
     which opened it again, so the menu flickered.
   - Now: a press on the owning MenuButton or OptionButton within 250 ms of its panel
     closing is taken as that same click, and the menu stays closed.
   - Context menus that code pops up at a new spot aren't affected.
   - Code: `ui/column_menus.gd`, one place for every dropdown.

## Tests

- `test_day_conversation_view`: every cast member's portrait fills its box and stands on
  the bottom edge.
- `test_plaque_menus`: clicking More while it's open closes it, and a later click opens it.
- `test_new_case_scripts`: the preview heading now includes the number and the town size.
- `test_ui`: there's no private-theory banner. The guess still saves; the old check that
  the banner showed it is gone.
- 24 suites that touch these screens pass locally, including test_ui, test_town_ui,
  test_main_view_ui, test_ui_controls, test_text_ui, test_map_return, test_approach_vn,
  test_paper_puppet, test_tutorial_controller and test_playtest_release.
- No golden capture: presentation only.

## Small calls made on Michael's behalf

- Item 2: moved the icons by 4 px and 2 px and the status line by 2 px. I didn't grow the row.
- Item 3: a dynamic script keeps its own "#n" rather than repeating it.
- Item 7: a 250 ms window counts as "the same click".
