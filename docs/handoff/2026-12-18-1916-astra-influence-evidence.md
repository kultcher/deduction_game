# Astra - Player influence 2b, evidence credit

- **Base** codex/influence-attribution at f6013bb8 (#1083), branch codex/influence-evidence.
- **Status** Ready for review. Merge #1083 first and ensure this PR targets main afterwards.
- **Next actor** CI and Codex, Quill for receipt ownership and Lantern for the alternate
  evaluation, then Bailiff. The screen remains a separate stage.

## What changed and why

Michael requested credit for evidence brought by the player (Dec 18). See sections 3 and
8 of docs/design/player_influence.md. Use each listener's sources when the ballot is cast.
If any fact depends entirely on player cases, including explicit relays and direct
testimony copies, reassess all remaining evidence together on detached inputs. Keep the
cached path otherwise. Unknown routes keep the card. Mismatched surviving facts or an
unsupported solve suppress the comparison. No live withdrawal or gameplay changes.

The removed IDs are diagnostic. Do not describe an individual card as decisive. Social
and historical effects, surviving recency, role-specific voting modifiers and outside
circumstantial adjustments stay fixed. Unmarked retellings can undercount influence.

## Measured

- Eight suites passed on Windows with Godot 4.7.2 Mono. test_influence_attribution,
  test_influence_cases, test_influence_evidence, test_influence_record, test_connections_cases,
  test_vote_shape, test_would_vote and test_workshop_votes. Import emitted a safe-save
  warning. Both UIDs were generated and the test runner built and ran successfully.
- The private Seer test restores pre-disclosure suspicion across the cast and retains
  the report after independent confirmation. In the seven-person meeting probe, four
  joint reassessments took 23-31 ms total across three runs versus 1-2 ms on a
  known-card ballot. Estimate at the ballot to avoid retaining solver inputs. Check
  latency again on large late meetings.
- Replayed seed 100119. Same earlier archived text divergence warning. Against the
  stage 2 replay all events excluding comparison data matched exactly, including all
  11 ballots. Same 38 supported and two unknown. Five crossings became seven. Constance
  spared Dorian on day three and voted against Hollis on day four. Both additional
  crossings hurt good. Same alternate day-three result for Isolde.
- Paired Windows captures matched each other and the previous Windows run exactly
  across 1,183 records. Same four seeds with tiny Linux differences, all pass at 1e-9.
  CI checks exact Linux parity. No rebaseline.

## Lantern and Codex review, Dec 18

- Partially reduced NPC nominations now use CaseLift.grade_nomination on the
  surviving cards. This is the live juror calculation without reading or writing
  the live badge cache. Intact nominations retain their badge. Empty ones drop out.
- Synthetic burden words have owners but are outside plan.facts. Check the exact
  surviving fact IDs separately so a Marked claim cannot invalidate a ballot.
- Added regression checks in test_influence_cases, test_influence_attribution and
  test_influence_evidence. The private reading test now runs Connections.cache_verify
  through the comparison and the following real refresh.
- Full-game probe using the test_influence_cases filed nomination fixture (found
  seed 100001), then passive to game over on day five. Two isolated runs, one
  replacing InfluenceRecord.compare with an unknown result, the other using the
  production comparison with Connections.cache_verify on. All 899 JSONL records
  matched exactly, including 12 ballots. The verified run checked 3,384 hits with
  zero differences, including 1,223 hits during 31 evidence reassessments.
- Reran all four influence suites and test_connections_cases, five passes.
  Paired passive goldens after the badge fix matched each other and the prior
  Windows captures exactly on all 1,183 records. Linux matched within 1e-9.
  The subsequent fact-set guard only runs for player disclosures, so the
  passive goldens do not exercise it. The active probe and tests cover that path.

## Quill follow-up, Dec 18

- Before removing exclusive facts, run the same detached assessment with the
  original presentations, focus, withdrawals, nominations, answers and ledger.
  Require matching posterior and requested suspicion for every subject (1e-6)
  and identical execution priorities. A mismatch returns unknown. The existing
  arithmetic and actual ballot checks still apply. Added a regression that
  changes only the rebuild input while leaving the stored calculation intact.
- Explicit relayed player cases count. Unmarked hearsay remains ambiguous and
  can understate influence. Documented in docs/design/player_influence.md.
- All four influence suites and test_connections_cases passed. The five-day
  cache-verified probe retained 31 evidence comparisons and had zero mismatches
  on 4,688 cache hits. All 899 log records matched the disabled control after
  excluding the build ID. With verification off, the 31 comparison calls took
  1.073 seconds total across 12 ballots on this machine (both passes included).
- Historical replay 100119 still has the archived text warning. All influence
  events and the summary matched the first Stage 2b run, including seven
  estimated crossings and two unknowns.
