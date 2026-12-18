# Astra — Player influence, first pass (Michael, Dec 17)

- **Base** `main` at `82bf3780`, branch `codex/influence-record`. Includes Vagabond's stage 1 questions.
- **Status** Recording and design decisions only. No screen, scoring or gameplay changes.
- **Next actor** CI and Codex, Vagabond for question hooks, then Bailiff. If #1072, #1073, #1076
  or #1077 overlap, land those in their planned order first. Preserve the observations around
  the answer itself, separate from any subsequent disclosure. Astra takes vote attribution next.

## What changed and why

The reveal and future Storyteller can read `g.influence.events` without parsing private logs.
Each case owns detached observations. Dawn, pre-execution and final samples retain the actual
living audience. The record links to the game's frozen prediction IDs, ward saves remain on
the world, and an actual Martyr sacrifice is distinct from the condemned person.
The Workshop records assessed named headlines for good listeners, excluding evil covers.
An unchanged cached repeat has no assessment. Selected facts and a nominator's citations
show overlap, not causation. Questions preserve rapport and each named claim, including pairs.
Only the settled ballot is saved here. Capture extra inputs at decision time for PR 2 before
estimating attribution. Never subtract a log-odds push directly from a vote margin.

Michael chose the existing truth screen, conditional evidence highlights, equal eligibility
for mistakes and successes, and prediction milestones without a daily guess table.
See `docs/design/player_influence.md` for P0 through P2.

The NPC question suite passed 76 checks but printed shutdown warnings (505 leaked objects,
11 resources still in use). No root cause assigned. The new record keeps no Game or NPC references.


## Measured

- .NET Debug built. Godot 4.7.2 Mono import emitted an editor safe-save warning.
  Both script UIDs were generated. Git whitespace clean.
- Passed test_influence_record, test_connections_cases, test_npc_questions, test_grim_reveal,
  test_meeting_m2d and test_martyr_failed_save across the iterations. The last citation change
  was checked with the recorder and connections suites (126 connections checks).
- Replayed historical 100119 through the day-three Dorian ballot. All four good listeners'
  before/after suspicions matched the logged stances for case 123. Fenwick's nomination created
  no new facts but repeated two of seven selected IDs. The player voted no. This is a targeted
  check, not a claim of full replay identity.
- Windows paired captures on all five standard seeds agreed exactly (1,183 records).
  Against Linux baseline_e12cf0a, 900 exact, four with small floating-point differences
  (all pass at 1e-9). After the citation fix repeated 900 and 42 in parallel and compared
  with a paired local control without recorder hooks. All 346 records identical at zero
  tolerance. Linux CI owns the exact gate. No baseline change requested.
