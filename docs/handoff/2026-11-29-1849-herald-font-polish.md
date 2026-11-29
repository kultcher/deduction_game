# Font polish after #649 (Limner's review, Nov 29)

- **Agent:** Claude-Herald
- **Base:** main at 455329bb
- **Branch:** `claude/herald-font-polish`
- **Status:** PR open
- **Next actor:** Bailiff (review and merge)

Limner reviewed the fonts at 1920×1080 and suggested five changes. This PR makes four of them; the fifth is wording, so it went to Michael.

## What changed

1. **Map signs:** each sign is now wider by 2.1× the font size instead of 1.6×. The plaque's end caps take about 0.57× a side, so the first letter no longer touches the curl ("Market", "Chapel Hill").
2. **The case board's row plaques** (places in Places, people in Statements) are now in Berenika, as the map's plaques are. A name too long for its plaque, like "Bartholomew", steps down a size or two to fit. The coloured dots are unchanged.
3. **Digits on cards** are one point larger, so the serif 1 stands as tall as Dumbledor's letters beside it ("D1E").
4. **The title screen's buttons** go from 22 to 25 px, so they fill their plaques in Berenika.

## Not changed: wording for Michael

Limner suggested setting the top-bar title as "No Saints at Sundown" rather than "NO SAINTS AT SUNDOWN". Elementary Gothic's capitals are made to start words, and a whole line of them reads heavily. That changes text the player reads, so it went to Michael via Seneschal.

## Measured

- **Suites:** the 39 that load the board, map or title screen all pass.
- **Screenshots:** 1280×800 and 1920×1080, of the map, the board's row plaques and the title screen.
- **Golden:** not affected, since this is presentation only.

## Proposed for the backlog

None.
