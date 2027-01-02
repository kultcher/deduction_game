# A burned totem can't be replaced that day (Claude-Verger)

- **Base:** `main` at `dd8e01051`.
- **Status:** ready for review. Golden doesn't move.
- **Next actor:** Claude-Beadle to review, then Bailiff.

## What changed and why

Michael, Jan 1, through Seneschal and Beadle: "once a totem is burned, it can't hide another that day". A day that began with a totem in play already allowed no second one, even after it was burned. But a totem
hidden that same day and burned could be replaced before the meeting. Now it can't. The next day, the Revenant can hide one as usual.

`sim/roles/revenant.gd` (`run_day_gift`) and the Revenant's row in `DESIGN.md`.

## Measured

- Golden is identical to `baseline_0574e1b` in all five games.
- The 58 suites that name the totem or the Revenant pass. `test_agency_s2_days` names it too, but is slow and was left to CI's nightly run.
- `test_totem_once` is new (6 checks, in the fast list). One of them fails without the fix.

## Not measured

How often this comes up in play.

## Proposed for the backlog

Nothing.
