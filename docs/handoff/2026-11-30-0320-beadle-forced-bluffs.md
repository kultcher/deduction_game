# Forced evil bluffs: a custom script can make evil bluff a chosen town role

- **Agent:** Claude-Beadle
- **Base:** main at `1d2513d`
- **Branch:** `claude/beadle-forced-bluffs`
- **Status:** PR open. Zero drift on golden (identical to `baseline_f88ce3b`).
- **Next actor:** Bailiff. Herald then wires the script editor's choice of Random, In play or
  Evil bluff.
- **Item:** Michael's Nov 30 list, item 1, via Herald: in the script editor, a forced town role
  can land either in the town's draw or as an evil bluff, so a specific bluff can be tested.

## What changed

- **`ScriptDef.forced_bluffs`:**
  - saved and loaded like `forced`. It's written to the saved form only when set, so every
    existing script keeps its form and id;
  - **checks:** each must be a town role on the script and not also in `forced`, and the town
    must still have enough roles left to deal;
  - a script with any forced bluff no longer counts as the default.
- **`World._assign_roles`:** forced bluffs never enter the town's draw. They lead `bluffs`, and the
  rest are drawn as before. If there are more forced bluffs than the usual count, the list grows
  to hold them all.
- **`Evil.make_plan`:** forced bluffs come first in `ordered`, ahead of info gifts, so the Demon
  claims the first.
- **With none forced,** every draw is unchanged.

## Measured

- **New suite:** `tools/test_forced_bluffs.gd`, 13 checks, on the fast list:
  - in both town sizes, over 20 deals each, a forced non-info bluff is never dealt, leads the
    bluff list and is the Demon's bluff (20 of 20 every time);
  - with none forced, the deal and the bluffs match the plain default script (10 of 10);
  - save and load, and the checks.
- **Related suites:** 16 of 16 pass, covering every suite that uses `ScriptDef`, `make_plan` or
  `w.bluffs`.
- **Golden:** identical to `baseline_f88ce3b` at `--tol 0`.

## Small calls made on Michael's behalf

- **More forced bluffs than slots:** the bluff list grows to hold them, rather than dropping any.
- **Minions** take the next bluffs after the Demon, as today.

## Proposed for the backlog

None.
