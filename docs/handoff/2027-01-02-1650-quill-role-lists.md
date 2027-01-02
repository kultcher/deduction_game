# Lists of roles come from the roles' own properties, part one (Claude-Quill)

**Base:** main 4b8242a12. **Status:** open. **Next:** Codex's review of the two guards, then Bailiff. Lantern has reviewed the judge's half. **From:** Michael, Jan 1: "Line up the cleanup"; steps 1 to 3 of the proposal Seneschal approved, Jan 2.

## What changed

Nothing in play. Golden is identical to `baseline_931efe4`.

About 130 places in the game's GDScript spell out a list of roles by hand, and newer gifts have been left out of some. These take theirs from the roles instead:
- **Good, evil, Minion, information and first-night roles** (`C.GOOD_ROLES` and the rest, `sim/content.gd`), from the role table.
- **Readings that belong to the night even when they come in the evening** (Martyr, Sexton; 7 places): `evening_or_night`, which was there already.
- **Readings about a death** (Gravedigger, Coroner; 6 places): a new property, `reads_the_dead`.
- **Readings that name somebody's gift, as the judge weighs them** (Clerk, Archivist, Gravedigger, Coroner, Registrar; 2 places): `names_a_gift`.

**To ask whether a role has a property:** `C.gift_has(role, "reads_the_dead")`. A property no role has is an error, and the lists are read-only (both Lantern's suggestions).

`test_role_properties` holds each list to what it was, so a new role or a changed property is a deliberate change to it.

One thing shows: the script editor's warning about too few first-night gifts now names them in alphabetical order.

## Judge files for Lantern

`workshop/solver.gd`, `case_eval_content.gd`, `live_assessment.gd`, `live_assessment_cards.gd` and `reason_attribution_scoring.gd`: one line each.

## Found, and left alone

Both would change play, so Seneschal is asking Michael:
- A Medium passing on a dead Gravedigger's or Coroner's reading never moves what people think of whoever it bears out. `World.on_execution_reading_heard` looks for the gift one level too high in the Medium's reading. Found by reading the code, not measured.
- Gaps in the lists that part two covers, the Confessor's first.

## Next

Part two: the gifts that say where people were at night, those that walk as a duty, and those the Marked can fool. Today's gaps are kept, each written out.

## Proposed for the backlog

Nothing.
