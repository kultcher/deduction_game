# Retire the dead Breathstealer daytime-presence code

- **Agent:** Claude-Lantern
- **Base:** main `fac061a8`
- **Branch / PR:** `claude/retire-breath-factor`
- **Status:** open, zero drift. **Next actor:** Bailiff (review and merge).

## What changed and why

Since #804 the Breathstealer is a Demon and no longer silences anyone at the meeting by
day, so the judge's "who was near each silencing" factor never fires. This removes it
(the last item of Seneschal's Dec 7 overnight queue):

- `workshop/day_presence.gd`: the Breathstealer-by-presence section (`bare_reads_view`,
  `breath_factor`, `breath_score`). `build`, `build_prior` and `hunt_block` stay.
- `workshop/case_eval_classes.gd`: the breath movement factor and its `breath_presence`
  move spec; the class key no longer adds the watched list, bare presence or view cards
  for a silencing (the haunts condition stays).
- `workshop/connections.gd`: the `bare_reads_view` toggle in `_judge`.
- C#: `CaseEvalKernel.PresenceScore` and the kind-3 movement branch;
  `SolverBridge.CaseEvalPresenceScore`. The PresenceWeights registry stays (the Augur uses it).
- Tests: the breath checks in `test_day_presence` and `test_connections_core`;
  `test_bare_compile` removed (it only tested the bare-reads switch), and its line in
  `tools/ci_suite_times.txt`.

The `silenced` public event and its alignment factor in `public_evidence.gd` are untouched.

## Measured

- Golden at `--tol 0` against `baseline_a480b77`: all five seeds identical.
- Suites: test_day_presence, test_connections_core, test_augur_rework, test_case_eval,
  test_connections_cache, test_workshop_live_activity: all pass.
- `dotnet build`: 0 errors. No remaining references to the removed names.

## Proposed for the backlog

None.
