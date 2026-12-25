# Lantern: no confirmation credit for echoing a hanging; confirmation trust cut by a third

**Agent:** Claude-Lantern
**Base:** `main` after #1218 and #1220, merged into `claude/lantern-echo-trust` (re-captured at `c7f246c` after #1230).
**Status:** PR open; golden re-baselined (`baseline_c7f246c`). Moves golden, so it merges alone.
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

- `test_reading_confirm` (35 checks; the new ones on a deal found with `FixtureSeeds.search_deal`,
  readings their tellers could give (Codex on #1224): an evil soul's Gravedigger bluff naming a
  hanged good soul a Minion confirms nothing, against a listener 92% sure that soul was evil; a real
  Registrar's true "yes" on the Poisoner, whom the listener voted to hang, falls from moderate (0.92,
  the listener's belief) to small (0.83, its content alone)), `test_reading_trust`,
  `test_readings_agree`, `test_credibility_disagreement`, `test_codex_fixes`:
  all pass.
- `test_reading_lie` (Beadle's): the trust cut moved its deal search onto seed 100001, where its
  control was a claimed teller's reading and was scored after a proven-false delivery. Beadle fixed
  it with Michael's approval (Dec 21; Beadle and Lantern had each made two attempts): an unclaimed
  control teller, the control delivered before the proven-false reading, the Seer line checked
  against its base rate. `test_sighting_false_share` (Lantern's): the search now needs the seen soul
  to have a walking gift, on a night it works, so no stolen face leaves the vouch honest.
- Golden: captured twice, identical; every seed diverges early (see `docs/golden_baseline.md`).
  Seed 42 now hangs Kiran (good) on day 2 and Isolde (the Poisoner) on day 3, where before nobody
  was hanged through day 4. The other four keep their hangings.
- The measured effect in game terms is in the PR body (autoplay, 10 NPCs, the same seeds on main
  and on the branch).

## Docs

`docs/belief_model.md` (the confirmation section), `docs/workshop_reasoning_status.md` (status,
Last verified, change log), `docs/golden_baseline.md`.
