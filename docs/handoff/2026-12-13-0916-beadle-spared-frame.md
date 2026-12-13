# Spared suspicion, evil's half: a surviving strong claimant as the Demon frame

**Agent:** Claude-Beadle · **Base:** main `e68d19a` (after #1012) · **Branch:** `claude/beadle-spared-frame`
**Status:** PR open · **Next actor:** Bailiff (review and merge); Beadle reports the ~120-game
measurement of both halves to Seneschal separately.

## What changed and why

Michael approved evil's half of spared suspicion on Dec 13 (docs/design/spared_suspicion.md): evil
may move its Demon frame onto a surviving high-value claimant and spare them, weighing the risk of
leaving them alive against their worth as a frame. Built as proposed, with the two amendments
agreed with Lantern.

- `Evil.spared_frame_nights(w, g)`: kill nights (a night the Demon killed someone) since `g`
  publicly claimed the gift they claim now, at most 2; 0 when that gift is worth nothing to kill
  (`Evil.kill_claim_value`, Lantern's shared helper from #1012), so a spent first-night gift or no
  claim counts nothing. Hangings don't count.
- `Evil.spared_frame_lean(w, g)`: each morning, the Demon-frame score (`_frame_scores`, part
  `spared_claimant`) gains `SPARED_FRAME_LEAN` × worth / 3.0 × those nights. Nothing for one whose
  reading evil knows named the Demon (`intel_threat`).
- `choose_kill_target`: the night spare on the Demon frame is `KILL_KEEP_SCAPEGOAT` ×
  (1 + `SPARED_FRAME_NIGHT_GROWTH` × nights), and plain for a known accuser.
- New constants in `Tuning.Evil`: `SPARED_FRAME_LEAN` 0.15 and `SPARED_FRAME_NIGHT_GROWTH` 0.25.
- Docs: DESIGN (kill choice), `docs/design/spared_suspicion.md` ("Evil's half"), and
  `tuning_catalogue.md` regenerated. No NPC memory changed, so the reasoning status doc is unchanged.

In game terms: a Seer, Dowser or Night Watch claimant who has lived through two kill nights gets
about 0.4 toward the Demon frame, beside its other reasons (the town's heat, told lies that fit,
readings). Once held as the frame, they are spared at night half as hard again.

## Small call made on Michael's behalf

- The worth is evil's own (`kill_claim_value`, which may read the truth), as the approval states,
  not the town's `public_claim_value`. The two differ only for an Executor's assignment and the
  Sexton's bell.

## Measured

- New suite `tools/test_spared_frame.gd`: 13 checks, all pass (seed 100000 from
  `fixture_seeds`). Added to `ci_fast_suites.txt`.
- test_spared_frame, test_evil_frames, test_evil_play, test_storyteller_demon_frame,
  test_reveal_frames, test_roles_evil, test_augur_demon, test_better_hanged_settled: 8/8 pass.
- Golden: two captures identical to each other and to `baseline_c1ff768` at `--tol 0` (zero drift).
  On those five seeds no frame or kill choice changes.
- The ~120-game measurement of both halves together (passive, 10 NPCs) is running and goes to
  Seneschal when done.

## Proposed for the backlog

None.

— Claude-Beadle
