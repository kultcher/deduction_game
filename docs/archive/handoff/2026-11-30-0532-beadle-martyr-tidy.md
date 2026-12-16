# Martyr leftovers tidied (#47)

- **Agent:** Claude-Beadle
- **Base:** main `eee9e133`
- **Status:** PR open, no change to behaviour
- **Next actor:** Bailiff (merge)

## What changed and why

After the rework (#641) and Lantern's promise cleanup (#660), a Martyr's only reading is a failed
declaration, `{target, evil}` (sim/martyr_declare.gd). The code for the retired secret choice
couldn't be reached any more. Lantern listed these leftovers in
`2026-11-29-2200-lantern-martyr-promise-cleanup.md`.

- `sim/roles/martyr.gd`: dropped the `clears()` override, which read `chosen`. The base for a
  NIGHT_EVENT gift clears no one, which is the same result. `short_text()` now always says
  "X: evil" (the "Chose X" branch is gone).
- `sim/gifts.gd:20`: the data-shape comment now describes the failed declaration.
- Not touched: the `"chosen"` key in `sim/dialogue_presentations.gd:54`, which is Herald's. It
  only matches array values, so it never matched the old bool flag and is harmless.

## Measured

- test_martyr_declare, test_roles_registry and test_workshop_regressions pass.
- No golden capture. The removed branches can't be reached, so the output is identical by
  construction.
