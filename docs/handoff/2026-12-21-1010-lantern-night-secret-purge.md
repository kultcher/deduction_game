# Lantern: night secrets purged from the judge

**Agent:** Claude-Lantern
**Base:** `main` at `edcca191`.
**Status:** PR open; golden re-baselined (`baseline_6f73c18`, rounding only). Moves golden at `--tol 0`, so it joins the queue.
**Next actor:** Bailiff.

## What changed and why

Michael (Dec 21, through Seneschal): night secrets were abandoned for strictly mechanical
solutions, so excise any remnants. The only remnant was in the judge's movement model: the
generic "secret errand" (any good soul about 10% likely to be out on an errand of its own, at a
0.55 walk rate), switched off since Nov 21 (`SecretErrand = false`) with its share kept home.
Nothing turned it on.

- `workshop/cs/LiveActivity.cs`: removed `SecretErrand`, the `ProfSecret` profile and its rate;
  a good soul's profiles are now home and walking gift only, with the retired share kept home by
  construction. The Unrequited claim's visit rate (0.05 to 0.55 as far as the claim is believed)
  stays, now labelled as such.
- `workshop/cs/SolverBridge.cs`, `workshop/solver_backend.gd`: `ConfigureTuning` loses the
  secret share; `ActivitySetSecretErrand` removed.
- `workshop/live_activity_profiles.gd`: the GDScript mirror (`good_walk_chance`,
  `unclaimed_walk_chance`, the claimed-still rate), `secret_errand`/`set_secret_errand` and
  `_without_errand` removed; `PROFILE_RATES.secret` renamed `unrequited_claim`.
- `sim/tuning.gd`: `WALKER_CLAIM_SECRET` (0.02) removed and folded into `WALKER_CLAIM_HOME`
  (0.03 → 0.05). `tuning_catalogue.md` regenerated. `tools/test_cs_tuning_parity.gd` follows.
- Docs: `docs/workshop_reasoning_status.md` (section 4, Last verified, change log),
  `docs/belief_model.md` ("a burden that walks (the Unrequited)" for "a secret that walks"),
  `docs/golden_baseline.md`. Vicar handles DESIGN.md and docs/design/ on its own branch.

Not touched, as mechanical: the sim's Unrequited "errand" (visits, confessions, podium and
defence paths, `sim/burdens.gd`), Rumormonger "secret" readings, confessed-burden cards.

## Checks

- Suites: `test_cs_tuning_parity`, `test_movement_cache_order`, `test_night_sighting_rebuttal`,
  `test_burden_unrequited`, `test_connections_cache`: all pass.
- Golden: two captures identical; against `baseline_5912c2c` every seed matches at `--tol 1e-9`
  (same records, words, votes, hangings, outcomes); at `--tol 0` only last-digit rounding.
