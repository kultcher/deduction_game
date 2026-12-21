# Lantern: no confirmation credit for echoing a hanging; confirmation trust cut by a third

**Agent:** Claude-Lantern
**Base:** `main` after #1218 and #1220, merged into `claude/lantern-echo-trust` at `d50dd9e`.
**Status:** PR open; golden re-baselined (`baseline_d50dd9e`). Moves golden, so it merges alone.
**Next actor:** Bailiff (review and merge); Beadle reviews the trust side (he owns the trust a confirmation earns).

## What changed and why

Michael approved both on Dec 21, from playtest 35941 (relayed by Seneschal), as one PR.

1. **An echo of the hanging confirms only through its content** (`workshop/reading_confirm.gd`,
   `_right` and the new `_echoed`). A reading that names as evil someone already hanged, or
   someone the listener itself voted to hang, no longer earns the alignment side of the
   confirmation test: agreeing with what the town (or the listener) already said shows nothing a
   bluffer couldn't guess. In 35941 Lian's "Merrin, whom we hanged, was the Revenant", with no
   curse fired, earned trust from every voter that way. The content side still applies, so a
   reading that the listener's knowledge proves still confirms.
2. **Confirmation trust cut by about a third** (`sim/tuning.gd`, existing constants):
   `READING_TRUST_SMALL` 0.06 → 0.04, `READING_TRUST_MODERATE` 0.12 → 0.08,
   `READING_TRUST_KNOWN` 0.20 → 0.15. `tuning_catalogue.md` regenerated.

## Checks

- `test_reading_confirm` (33 checks, two new: a Gravedigger naming the hanged a Minion, against a
  listener 92% sure they were evil, confirms nothing; a Dowser count on someone the listener voted
  to hang confirms nothing, while the same reading without the vote is still "moderate"),
  `test_reading_trust`, `test_readings_agree`, `test_credibility_disagreement`, `test_codex_fixes`:
  all pass.
- Golden: captured twice, identical; every seed diverges early (see `docs/golden_baseline.md`).
  Seed 42 now hangs Kiran (good) on day 2 and Isolde (the Poisoner) on day 3, where before nobody
  was hanged through day 4. The other four keep their hangings.
- The measured effect in game terms is in the PR body (autoplay, 10 NPCs, the same seeds on main
  and on the branch).

## Docs

`docs/belief_model.md` (the confirmation section), `docs/workshop_reasoning_status.md` (status,
Last verified, change log), `docs/golden_baseline.md`.
