# Judge Inspector (Dec 16, Astra)

- **Base** main at 29b4c628. **Status** first offline utility ready for review.
  **Next actor** CI/Codex, Lantern and Beadle, then Bailiff.
- **What changed and why** Michael requested a trace of a case and the intervening
  events before a ballot. See [usage](../judge_inspector.md). Replay hooks collect
  stored deductions, effects, trust and dry vote parts. Python renders offline HTML
  and JSON, with source ballot and replay diagnostics kept separate. No gameplay edits.
- **Measured** C# build passed, five Python tests passed. Godot 4.7.2 .NET, dynamic
  10-NPC 100119, case 81, Greta. Ran through event 585 of the dev log. All ten
  snapshots agree with separate live instrumentation for trust, judge, acting,
  suspicion and dry margin (numeric tolerance 1e-8). First digest difference at
  event 178 and text difference at 431. The report warns about both. Do not assume
  exact replay for other listeners. Golden not run locally (tools only).

## V2 follow-up

- **Base** b9327249 on codex/judge-inspector. **Status** ready for review.
  **Next actor** CI/Codex, Lantern and Beadle, then Bailiff.
- **What changed and why** Michael requested all High and Very High items.
  Shared replay, card subset comparisons, weighted worlds and factual checks,
  player vote variants, social history, pressure and evidence age flags. See
  docs/judge_inspector.md for interpretation and the JSON shape change.
- **Measured** Nine Python tests passed. Ran 100119 case 81 with Greta, Fenwick
  and Merrin. All three pre-ballot player-yes margins matched the logged vote
  within 1e-8. Greta’s ten live checkpoints still match. For each listener
  6,300 of 10,080 worlds have positive weight. Both group tables sum to one.
  Also exercised single-listener case 39 (Archivist acceptance 0.519).
  Existing digest and text warnings remain. Godot import printed a safe-save
  warning but created the script UID and both case reports ran successfully.
  No gameplay changes or golden run.

## Sensitivity follow-up

- Added opt-in single-constant trials in temporary projects. Each trial
  replays from the start. Divergent paths withhold numeric comparisons.
- All 13 Python tests passed. Seed 100119 case 81 reproduced all three V2
  listener timelines unchanged in the isolated control. Tested
  CONNECTIONS_LIFT_MODERATE 0.80, VOTE_BASE_NEED 0.47 and VIBES_SWAY 0.02
  independently. The first two each flipped Fenwick and Merrin to projected
  no with the player's yes. Greta remained a no in all three trials.
  The earlier replay warnings remain. No gameplay or tuning edits.
