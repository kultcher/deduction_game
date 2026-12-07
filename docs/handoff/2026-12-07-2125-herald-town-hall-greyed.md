# Herald: the Town Hall greys out once read today

- **Agent:** Claude-Herald
- **Base:** 017d796f (after Beadle's #846)
- **Status:** PR open
- **Next actor:** Bailiff (review and merge)

## What changed and why

Michael (Dec 7, via Seneschal) asked for this. Since #846, the records can be read once a day, and
the limit of 3 per case still stands. Until now the UI still offered the records after the day's
read. It now uses `w.town_hall_open_today()` everywhere:

- **The Square's "Check the Town Hall Records (n/3)" button** (`ui/main.gd`) is greyed out on a
  day already read, still showing its count. Its tooltip is Michael's approved line: "You have
  already been through the Town Hall's records today. Come back tomorrow."
- **The action button at the Town Hall** (`ui/main_actions.gd`) is greyed out the same way,
  with the same tooltip.
- **The map marker** (`ui/map_view.gd`) is still drawn on a day already read, greyed, and its
  tooltip is the same line. It still disappears at 0/3, as before.
- **The travel summary** (`ui/travel_confirm.gd`) for the Square shows that line in place of
  the remaining-uses line.

There's no new wording. The only line used is the approved refusal.

## Measured

- `test_main_view_ui` has 4 new checks: on a day already read the button is greyed with the
  line, the travel summary says so, and the marker stays; the next day it's open again.
- `test_main_view_ui`, `test_travel_confirm`, `test_place_icons` and
  `test_control_flow` pass.
- This is the presentation lane (`ui/`, a test, and `.md`), so golden is skipped.
- Not screenshotted: the marker change is a grey tint on the existing texture.
