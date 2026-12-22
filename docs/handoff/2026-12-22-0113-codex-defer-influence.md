# Deferred player influence during the Grim Reveal

**Base** `6d1a2f22` on main, branch `codex/defer-influence`.
**Status** Ready for CI and review. Tested on Windows.
**Next actor** CI and Codex, Beadle for vote terms, Quill for evidence controls,
Herald for the reveal, then Bailiff. Recheck against B2 if it changes the
evaluation contract. Keep the pieces independent unless that contract changes.

## What changed and why

Michael assigned Phase 3 C2/C3 to Codex on Dec 21. Move the expensive
counterfactual for exclusive evidence off the UI vote path. The ballot still
checks the no-removal reconstruction, records the vote terms, and regrades
trimmed nominations before the board can change. No control removed or relaxed.
A first diagnostic replaying the control cold on another thread changed the
last bits of some execution priorities and lost two supported comparisons.
Keep that check on the ballot thread.

The overlay runs one detached job at a time after the game ends. Applying results
on the main thread preserves the original ballot rows. Skip and reduced motion
can show the truth grid before the panel is ready. A progress bar occupies the
panel space meanwhile. Closing waits only for the current comparison. No
concurrent solver work during gameplay because the model has global caches and
scratch state. This leaves all snapshots resident until the reveal or restart.
Headless sweeps and direct event readers remain eager. See section 10 of
`docs/design/player_influence.md` for the role-hook constraint.

## Measured

- Godot 4.7.2 .NET Debug, Windows. The paired filed Seer case preserved the
  world digest, all events including individual vote margins, and the complete
  summary across a new case and fresh worker threads.
- The reveal suite exercises immediate Skip, closing with a comparison running,
  reopening, Watch Again and reduced motion. Headless checks do not measure
  frame pacing or a real player's reading time.
- Two simultaneous captures matched at tolerance zero for 900/7, 42/7, 54875/10,
  692/10 and 98933/10. Against Linux `baseline_c7f246c` the Windows captures
  differ at zero and match at 1e-12. Leave the baseline untouched.
- Eleven suites passed after fixing progress cleanup when no jobs were queued.
  test_influence_cases, test_influence_record, test_influence_attribution,
  test_influence_evidence, test_influence_reveal, test_grim_reveal,
  test_reveal_card, test_reveal_frames, test_vote_shape, test_would_vote,
  test_workshop_votes. The Grim Reveal suite includes 60 checks.
- Active dynamic 1005, 10 NPCs, 83 commands, six ballots. A diagnostic running
  both paths on each ballot matched the full event history and summary exactly
  for all 29 comparisons, including two credited votes and zero unknowns.
  The queue serialized to 17,133,020 bytes. This is not peak RAM. The eager
  cross-check warms the solver, so disregard its subsequent replay timing.
- Separate overlapping processes, same dynamic seed and all 83 commands
  identical, one run per mode. Eager comparison time 6.231 s. Deferred ballot
  capture including controls 0.967 s, plus 5.341 s to drain without frame waits.
  This moved 5.26 s off voting on this run. No total compute win claimed.
  All 45 recorded events were byte-identical in the two completed outputs.
  Decoding both and calling summarize produced equal results. The earlier
  in-process diagnostic on the deferred run compared against pending rows
  because the eager file was not yet present. Use the completed outputs.
  These were diagnostic worker runs under load, not rendered FPS measurements.
