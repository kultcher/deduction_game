# Unrequited tuning: every-night walks, same-block walks count as out, and broader/contested evil bluffing

- **From:** Argon (implementing Michael's Nov 28 tuning changes)
- **Branch:** `argon/unrequited-tuning`
- **Reviewers:** Lantern (workshop/judge movement likelihoods) and Beadle (sim/bluffing/meeting defence & podium)
- **Merger:** Bailiff

## Changes

1. **Unrequited walks every night, and same-block visits count as being out:**
   - `sim/tuning.gd`: set `Tuning.Burden.UNREQUITED_VISIT_CHANCE = 1.0` (was `0.65`).
   - `sim/burdens.gd` (`unrequited_visit`): return `b.home_block` even when `b.home_block == n.home_block` (so `_walk()` sets `out_last_night = true`, `night_path = [home]`, matching Night Watch checking its own block).
   - `sim/burdens.gd` (`_visit_fits`): removed the `if dest == n.home_block: return false` rejection so a same-block beloved fits sightings on the shared home block.
   - `workshop/cs/LiveActivity.cs` (`UnrequitedLikelihood`) and `workshop/live_activity_profiles.gd` (`_unrequited_likelihood_gd`): replaced the `personHomes[b] == home ? StayHome` branch with `PathSpec.Route(home, personHomes[b], 1.0)` / `C.route(person.home, b.home)` so C# and GDScript remain in exact parity.

2. **Evil can bluff Unrequited even if already claimed (damped):**
   - `sim/tuning.gd`: added `Tuning.Burden.BLUFF_UNREQUITED_CONTESTED_DAMP = 0.4`.
   - `sim/burdens.gd` (`evil_burden_bluff`): allowed `kind == "unrequited"` when `known_claimants(w, n, kind)` is non-empty, multiplying `p` by `BLUFF_UNREQUITED_CONTESTED_DAMP`. Other burdens (`marked`, `ill_omened`) keep the uncontested gate.

3. **Evil can claim Unrequited against any unexplained night-sighting (private press, meeting defence, podium card press):**
   - `sim/burdens.gd` (`evil_unrequited_bluff`): added `public: bool = false, audience: String = "player"` parameters and forwarded them to `claim(...)`.
   - `sim/mind_press.gd`: gated the private-press `evil_unrequited_bluff` call so evil only uses it when their bluff role is not already a `night_walk` gift.
   - `sim/mind_defence.gd`: added step `#2b` after good's personal-secret confession so an evil nominee facing an unexplained `sighting:` in `out_items` (when step `#1` did not explain it with a walking-gift bluff) can publicly bluff Unrequited (`public = true, audience = "town"`), and preserved `beloved` / `burden` / `mod` on the `secret_claim` `workshop_card`.
   - `sim/mind_podium.gd`: in `press_card()` on `kind == "sighting"`, allowed an evil nominee without a `night_walk` bluff to answer publicly via `Burdens.evil_unrequited_bluff(w, d, nd, blk, true, "town")`.

4. **Tests updated & expanded:**
   - `tools/test_burden_unrequited.gd`: updated visit-count assertion to 40/40, added same-block visit & `_visit_fits` checks, contested evil Unrequited bluff check (and Marked still blocked), and public bluff claim check.
   - `tools/test_burden_unrequited_walk.gd`: updated check #3 for every-night visits, added check #3d for same-block beloveds (`c -> e` on Market), and included both in the C# vs GDScript parity sweep (`< 1e-9`).

## Verification

- `dotnet build Demonologist.csproj -c Debug --nologo -v q`: 0 errors.
- `python tools/run_gd_tests.py`: 8/8 suites passed (`test_burden_unrequited`, `test_burden_unrequited_walk`, `test_burdens_ui`, `test_own_burden_knowledge`, `test_burden_corroboration`, `test_meeting_flow`, `test_workshop_live_activity`, `test_cs_tuning_parity`).
- **Golden baseline:** Intentionally diverges on seeds with Unrequited on the script (because `UNREQUITED_VISIT_CHANCE` changed `0.65 -> 1.0` and same-block visits now count as out). Needs a Linux golden re-baseline on merge.
