# Handoff: Role & movement-rule performance ablation report

- **Agent:** Argon
- **Base:** `172f84b8` (branch `argon/role-movement-ablation-docs`, docs-only PR)
- **Status:** PR open (docs-only — CI skips suites and golden)
- **Next actor:** Bailiff (merge); FYI Vicar and Lantern (design guardrails and sighting-contest levers data)

## What changed and why

Added [docs/role_movement_ablation.md](../role_movement_ablation.md) recording the measured results from three uncontested Windows benchmarks run on `a7efc9ad` (PR `#1287`, 10 NPCs, passive mode, day limit `4`):

1. **14-cell role-ablation sweep** (seeds `101, 102, 103` summed).
2. **Movement-rule ablation** (`54875`, `692`, and forced `daykiller` `101`, plus boundary packing breakdown).
3. **Sighting-contest levers experiment** (`prune_silent` and `contest_max_1` on `54875`, `692`, `nw_102`, measuring speed, execution/winner parity, and belief drift).
4. **Night Watch vs Monitor solver analysis**, Michael's parked single-person Night Watch concept, dynamic-script/future-role guardrails, and recommended zero-drift engineering order.

## Measured

Docs-only PR (only `.md` files). Benchmarks recorded verbatim from the runs on `a7efc9ad` (`role_ablation_out.txt`, `movement_ablation_out.txt`, `contest_levers_out.txt`). Key headlines:
- Removing burdens (`no_burdens`): `120.2 -> 55.3 ms/refresh` (`-54.0%`; `rumormonger` setup caveat noted).
- Top single-role costs vs `control`: `nightwatch` (`+79.9% ms/r`, `4.5x Live`), `confessor` (`+57.1%`, `2.9x Live`), `monitor` (`+34.9%`), `warden` (`+34.0%`), `daykiller`/Hexer (`+30.5%`), `lamplighter` (`+25.0%`, `3.6x Live`), `scion` (`+17.9%`).
- `sighter_contests_enabled = false`: `Live` `-54.0%` (`54875`) / `-70.4%` (`692`).
- `quiet_guards_enabled = false` and `hex_factor_enabled = false`: negligible (`hex_factor` `-1.0%` wall / `-10.7%` `Live` on forced `daykiller` seed `101`).
- Neither `prune_silent` (up to `0.2201` drift on `692`, no real speedup due to teller-subset `alt_cache`) nor `contest_max_1` (outcome changed on `2/3` seeds, `max_d = 0.2018–0.3319`) is worth taking.
