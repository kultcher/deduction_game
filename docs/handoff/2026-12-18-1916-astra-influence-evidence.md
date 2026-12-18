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
