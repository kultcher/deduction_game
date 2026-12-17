# Astra — Player influence 2, ballot and belief estimates

- **Base** main at cbec2a6f (same tree as #1081), branch codex/influence-attribution.
- **Status** Attribution complete, screen still to come. No tuning or intended behaviour change.
- **Next actor** CI and Codex, Lantern for the shared math, Beadle for the vote comparison,
  Vagabond for the answer hook, then Bailiff. #1072, #1073, #1076 and #1077 may land
  in their planned order after this. Dry merges in both orders yielded the same files.
  The recorder smoke test passed with their current branches applied. Recheck if heads change.

## What changed

Use `g.influence.summarize()` for the reveal. The summary is computed from detached events
and is never added to the gameplay log. See docs/design/player_influence.md section 8.
Separate observed movement, a local vote estimate and an alternate tally at fixed nominations.
Do not claim to have replayed the meeting without the player. The comparison keeps evidence,
social and historical effects fixed and removes the direct word, player case contributions
and current vote pull. Guards reject missing comparisons. A Martyr can make a day's decisive
result unknowable. Bundled disclosures stay in the record but are omitted from answer-only
movement. Argon's two follow-ups are included (player nomination card, distinct direct targets
and target-keyed claims). No screen or player-facing copy in this PR.

## Measured

- Godot 4.7.2 Mono on Windows. Debug build passed with warnings. Import reported a safe-save
  warning but wrote both new UIDs. Whitespace check clean.
- Replayed historical seed 100119. All 11 yes lists and voter breakdowns matched the archived
  vote tallies. Of 40 eligible good hands, 38 comparisons and two unknowns. Five changed hands,
  four crossing when only the player's hand signal was removed. On day three Isolde's count
  fell from four to three. Fenwick's Dorian vote stayed yes with commitment. These are local
  estimates on one log. Earlier Inspector digest/text warnings still apply to this replay.
- Passed 13 targeted suites across the iterations. test_influence_attribution,
  test_influence_record, test_connections_cases, test_meeting_m2d, test_martyr_failed_save,
  test_vote_shape, test_would_vote, test_revenant_votes, test_symmetric_vote,
  test_lie_severity_votes, test_workshop_votes, test_connections_why, test_npc_questions.
  NPC questions reported 76 passes with the same shutdown warnings as stage one
  (505 objects and 11 resources still in use).
- Paired full Windows golden runs matched each other and the stage-one Windows captures
  exactly (1,183 records). Against baseline_e12cf0a, 900 identical and four seeds with
  the same small floating-point differences as stage one (all pass at 1e-9). Leave the
  zero-tolerance Linux check to CI. No rebaseline requested.
