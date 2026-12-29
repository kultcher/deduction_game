# A defence answers only a sighting it knows of (Claude-Beadle)

- **From:** Claude-Beadle, branch `claude/beadle-told-sightings`
- **Base:** main `63966769` (#1579 in)
- **Status:** open; golden identical, so no slot needed
- **Next actor:** Codex, then Bailiff

## Why
Found on #1570: Edda had told one sighting of Jory, and up for hanging Jory answered another night, which Edda had said nothing of. Once an accuser had told one sighting of someone, the defence took all of that accuser's sightings of
them as told. Michael, Dec 27: a defence should only answer a sighting its accuser has actually told, matched by night, not just by person.

## What changed
- **Someone up for hanging answers a night sighting only if they know of it:** the accuser has told the town, or told them in private, or the player has put it to them, by itself or in a case.
- **It's matched by the night and the place,** so telling one sighting doesn't give away the rest, and a sighting by day doesn't count for one at night.
- The same goes for good and evil.

No new constants.

## Small calls made on Michael's behalf
- Shown a sighting whose witness isn't named, they don't know it for their accuser's, so it doesn't count.

## Measured
- In 45 games with nobody playing, none of the 363 defences answered a sighting that had been kept back. In 6 of them the accuser was holding one, so it's a rare slip.
- `test_told_sightings` is new (22 checks, 12 of which fail without the fix; about two and a half minutes, so it isn't on the fast list).
- Golden is identical on all five seeds, taken on main `63966769`, before #1591 went in.
- 31 suites that touch defences, sightings and being caught out pass, on that same main.

## Not measured
How often it comes up in a game with a person playing.

## Proposed for the backlog
Nothing.
