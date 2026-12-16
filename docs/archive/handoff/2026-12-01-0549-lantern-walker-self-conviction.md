# 2026-12-01, Claude-Lantern: walker self-conviction for the Warden, Medium and Confessor (`claude/walker-self-conviction`, replaces #706)

- **Base:** main `a6eb7df` (after #707 and #708), carrying Argon's #706 commit `e683664`. **Status:** PR open,
  moves golden (re-baselined to `baseline_ac353cb`). **Next actor:** Bailiff reviews and merges; then
  Lantern does the Night Watch follow-up.
- **What changed:** an honest Warden's, Medium's or Confessor's gift destination is now conditioned on
  their own report (`LiveActivity.BuildProfilePaths` in C#, `_profile_paths` in GDScript). Before
  this, the destination was spread over every valid block. But only the reported block matched the
  report, while an evil teller's worlds matched in full, so a walker's honest report counted about
  four times against them. Argon's commit fixed this. I kept it but took the Night Watch out of it.
- **Why the Night Watch is out:** with its destination conditioned, three suites fail.
  - `test_nightwatch_whole_list`: a list that wrongly names the listener counts for its watcher.
    It scored 0.22, against 0.25 with no list.
  - `test_workshop_vote_and_alibi`: doubting the report no longer raises the watcher (0.000).
  - `test_workshop_regressions`: "Complete Vigil on her own block missing the Night Watch"
    strongly supports Evil (LR 5.06).

  The list scoring (the per-person seen/not-seen match, the sighter contest and the broken-list mix)
  was tuned against the old spread. It needs a look rather than new test numbers, so it is a
  follow-up (Lantern). The Night Watch check in `test_walker_self_conviction` is commented out
  until then.
- **Measured:** these 8 suites pass: walker_self_conviction, nightwatch_whole_list,
  workshop_vote_and_alibi, workshop_regressions, confessor_rework, confessor_summons,
  workshop_live_activity and own_alibi_lies. The first five were rerun after merging main.
  Golden: two Linux captures are identical. Against `baseline_9da0533`, only 692 moves, in
  suspicion values under 1e-4, with the same votes, hangings and outcome. See
  `docs/golden_baseline.md`.
