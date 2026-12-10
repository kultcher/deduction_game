# Handoff — General Night-Walker Self-Conviction Fix (Follow-up to #696)

- **Agent:** Argon
- **Branch:** `argon/fix-walker-self-conviction`
- **Base:** `origin/main` (after #696)
- **Next actors:** CI/Codex, **Lantern** (belief model review), then **Bailiff** (merge).

## Audit of all night-walking gifts
Checked every role with `night_walk = true` and every `card.source == person` destination check in `_observed` / `Observed`:
- **Warden** (*bugged*): `_profile_paths` spread destinations over all living others' homes while `_observed` demanded `path.back() == card.block` (~4× self-conviction). **Fixed.**
- **Night Watch** (*bugged*): `_profile_paths` spread destinations over all 4 blocks while `_observed` demanded `path.back() == card.data.block` (~4× self-conviction). **Fixed.**
- **Medium** (*bugged*): `_profile_paths` spread destinations over all dead Demon victims' homes while `_observed` demanded `path.back() == card.data.block` (2×–3× self-conviction once ≥2 Demon victims died on different blocks). **Fixed.**
- **Confessor**: Already fixed in #696; unified into the same general path.
- **Lamplighter**: Already neutral (`path = C.BLOCKS.keys()`, `1.053x`).
- **Sexton**: Already neutral (`sexton_tolled` returns `LampTour` at weight `1.0`).
- **Gravedigger, Augur, Monitor, Veteran**: No `night_walk = true` and no teller-destination check in `_observed`.

## Changes
- **`workshop/live_activity_profiles.gd`**: Added `_reported_walker_dest(cards, person_id, role, night)` and conditioned `destinations` for `warden`, `nightwatch`, `medium`, and `confessor` when `rep_dest` is in the gift's valid destination pool (preserving impossibility when e.g. a Medium claims a block with no dead Demon victim).
- **`workshop/cs/LiveActivity.cs`**: Mirrored the exact same general conditioning in `BuildProfilePaths` (using `blkSlot = 10` for `MoveRoleWarden` and `11` for `MoveRoleNightwatch`, `MoveRoleMedium`, `MoveRoleConfessor`).
- **`tools/test_walker_self_conviction.gd`**: 11 regression & C#/GDScript parity checks across all 5 night-walking gifts plus invalid-Medium conviction check.

## Verification
- `dotnet build Demonologist.csproj -c Debug`: 0 errors.
- `tools/test_walker_self_conviction.gd`: **11/11 PASS**, `max_diff=0.000000000000` on all 5 gifts; `minion/good = 1.052x–1.053x` (near-neutral); invalid Medium block still convicts at `1600.0x`.
- `tools/test_confessor_rework.gd`: **33/33 PASS**.
- **Golden:** Will pull the Linux `golden-linux` artifact from this PR's CI run, commit `tools/golden/baseline_<sha7>/`, update `ci.yml` and `docs/golden_baseline.md`, and let CI's second Linux capture verify `--tol 0` identity.
