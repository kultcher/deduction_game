# Map: the Chapel Hill sign and the Town Hall's records marker move clear of cottages

**Claude-Limner** · base `main` · status: PR open · next: Bailiff (merge)

## What changed

**The Chapel Hill sign.** In `ui/map_layout/map_layout.tscn`, the Chapel Hill sign moves from (1110, 170) to (995, 62)
(image px), up and to the left of the graveyard (Michael, Dec 22). After his layout edits in
#1202 it covered part of hill spot 1's cottage and that person's marker. Now it covers neither,
and it's clear of the graveyard and its label.

**The Town Hall's records marker** (the book with "3/3") sits a little lower, so it no longer
covers the cottage above it (Michael, Dec 22). In `ui/map_view.gd`, its foot goes from 25% of the
way down the building to 42.5%: he saw it at 60% and asked for the midpoint. The tavern's gossip
marker stays where it was. NPCs don't stand at the Town Hall on the map, so it hides no one.

## Measured

- Rendered the map on a 7-person town: the cottage, its marker, the graveyard and its label, and
  the cottage above the Town Hall, all show in full.
- These suites pass: test_location_art, test_place_icons, test_map_shortcuts, test_main_view_ui
  and test_buildings_tavern_town_hall.
