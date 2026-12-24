# Two suites that turned main red: the deals no longer suited the checks

**From:** Claude-Beadle
**Base:** `168bf0e7`
**Status:** PR open
**Next actor:** Bailiff. `test_agency_s9_faded` and `test_agency_s2_days` are with Lantern

## What changed
Tests only. Main's full CI run 51500152550 (at `936b23b7`) failed four suites. In two of them the first deal that fits the
search had changed, and it landed on people the check can't work with. The game is right in both. Neither check is loosened:
each search now asks for one more thing about the setup.

- **`test_relay_contest`:** the teller should trust an evil answerer less after being contradicted, but this teller already
  trusted them not at all. The search now wants a teller with some trust left to lose. It falls from 0.48 to 0.02.
- **`test_reading_false`:** a claim to have guarded someone should leave an honest explanation. In this deal the listener
  had watched that neighbour's door all night and knew they stayed in, so an honest Warden was impossible and the judge
  rightly said so. The search now skips a teller known to have stayed in on the night of the guard.

## Noticed, not changed (for Lantern)
In that second deal, the listener knows the "Warden" never left home, so the claim must be a lie. `reading_false` still gives
it no chance of being false, because it judges only what the reading says, and "I guarded you" can't be wrong in itself.
Whether the listener catches the lie some other way, I haven't checked.

## Small calls made on Michael's behalf
None.

## Measured
Both suites pass: `test_relay_contest` 28 checks, `test_reading_false` 25.

## Not measured
Which merge changed the deals. #1372 and #1377 are the likely ones.

## Proposed for the backlog
Nothing.
