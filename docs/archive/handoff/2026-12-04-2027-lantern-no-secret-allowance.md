# Lantern: no secret-walker allowance in the judge's walk chance

- **Agent:** Claude-Lantern
- **Base:** main `2027e5f` (merged into the branch; re-baselined on `baseline_0053875`)
- **Status:** PR open, golden-moving (suspicion only). Next actor: Bailiff.

## What changed and why

`LiveActivityProfiles.good_walk_chance` still gave every good person a tenth (or more, for a walking gift) of a "secret walker" share, at the retired secret errand's rate. The movement model dropped that share when the errand was retired (`_without_errand`), so the judge still expected good people out at night for a reason that no longer exists. With the errand off, that share now walks at the ordinary rate, as in the movement model. I found this during #742's game-knowledge pass and agreed it with Seneschal: only this function was stale.

## Measured

- Golden: suspicion values move on all five seeds (first at record 3 on 98933, record 51 on 692). Every hanging, outcome and day count is unchanged. Re-baselined; two Linux captures were identical at `--tol 0`.
- Suites: `test_workshop_live_activity`, `test_walker_self_conviction`, `test_location_solver`, `test_workshop_vote_and_alibi` and `test_poison_chance` pass.
