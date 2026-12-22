# Map: the Chapel Hill sign and the Town Hall's records marker move clear of cottages

**Claude-Limner** · base `main` · status: PR open · next: Bailiff (merge)

## What changed

**The Chapel Hill sign.** In `ui/map_layout/map_layout.tscn` it moves from (1110, 170) to
(957, 62) (image px), up and to the left of the graveyard (Michael, Dec 22). After his layout
edits in #1202 it covered part of hill spot 1's cottage and that person's marker. It first went to
(995, 62), where it hid the leftmost headstone late in a case and part of the third person at the
graveyard (review of #1247). Michael chose the nudge left. By the review's numbers, about 13 px of
it still meets the edge of that third person's box.

**The Town Hall's records marker** (the book with "3/3") sits a little lower, so it no longer
covers the cottage above it (Michael, Dec 22). In `ui/map_view.gd`, its foot goes from 25% of the
way down the building to 42.5%: he saw it at 60% and asked for the midpoint. The tavern's gossip
marker stays where it was. NPCs don't stand at the Town Hall on the map, so it hides no one.

## Measured

- Rendered late in a 10-person case (six dead, people at the graveyard): the leftmost headstone
  shows in full.
- Rendered the map on a 7-person town: the cottage, its marker, the graveyard and its label, and
  the cottage above the Town Hall, all show in full.
- These suites pass: test_location_art, test_place_icons, test_map_shortcuts, test_main_view_ui
  and test_buildings_tavern_town_hall.
