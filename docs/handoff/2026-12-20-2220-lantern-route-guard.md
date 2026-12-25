# The exact route guard for batched doubted readings (zero drift)

- **Author:** Claude-Lantern
- **Base:** `bda35dfa` on `argon/perf-58715-part2` (#1175 plus my cache-key fix), branch
  `claude/lantern-route-guard`, so this PR is stacked on #1175
- **Status:** PR open. Merge #1174, then #1175, then this.
- **Next actor:** CI and Codex, then Bailiff. It's a speed change with no golden drift.

## What changed and why

#1175 evaluates a listener's doubted readings in one C# call (`fits_weights_batch`). That
batch reads one set of routes for every swap: `okay` and `forced_lamp`, taken from the
unswapped cards. The old path (`_fits_over`) routes each card set afresh, three ways:
- the swapped cards, neutral;
- the swapped cards, personal;
- their all-claims declaration set.

Turning a route report into a claim can change those routes. Route reports here are Night
Watch, Sexton, Warden, Medium, Monitor, Veteran and Confessor readings. To stay exact, #1175
kept the batch away from any card set holding an unquoted route report, and also skipped
"sole route" swaps. Seneschal relayed the option for Michael's speed work: replace that
blanket bar with an exact check.

- `RoleConstraints.batch_routes_match` computes every route the old path would read for each
  swap: neutral, personal, and the declaration set (neutral and personal). A swap joins the
  batch only when each of those matches the routes the batch uses. A swap that fails takes
  the old path, unchanged.
- `CaseEval._doubted_role_fits` drops the blanket bar and the sole-route heuristic, and
  filters the batch through that check.
- Under `cache_verify` (`verify_shortcuts`), every batched swap is recomputed on the old path
  and compared bit for bit. Any difference counts as a wrong cache answer.
- `CaseEval.batch_swaps` counts batched swaps, those the guard sent down the old path, and
  batched swaps beside route reports. `Caches.clear_all` resets it.

## Measured

- **Golden:** identical to `baseline_2246dbe` on all 5 seeds at `--tol 0`.
- **Exactness, with cache_verify on and passive games:**
  - Seed 900 (7 NPCs, to day 3): 299 swaps batched. 68 of them sit beside route reports.
  - Seed 692 (10 NPCs, to day 2): 454 swaps batched. 226 of them sit beside route reports.
  - Every batched swap equalled the old path bit for bit, and none was routed out.
- **58715 replay timings (`tools/replay_log.gd --time`):** on this container, with two other
  Godot runs alongside in every run, so compare the columns rather than the absolute numbers.

  | Dawn | main `d189e718` | #1174 + #1175 + key fix | + this guard |
  |---|---|---|---|
  | Day 3 (seq 579) | 21.3 s | 20.8 s | 16.7 s |
  | Day 4 (seq 956) | 44.1 s | 37.3 s | 32.2 s |

- **Suites (all 8 pass):** `test_connections_cache`, `test_movement_cache_order`, `test_case_eval`,
  `test_evil_frames`, `test_connections_core`, `test_connections`, `test_cache_clear_all` and
  `test_roles_secrets`.

## Tests

`test_connections_cache` now also checks, in its cache_verify games, that doubted readings
beside route reports are batched. Each of those batched readings is already checked against
the old path there.

## Dependencies / overlap

Stacked on #1175 (`argon/perf-58715-part2`), which is stacked on #1174. It touches
`workshop/case_eval_classes.gd`, `workshop/role_constraints.gd` and `workshop/caches.gd`.
Argon: please leave the `_doubted_role_fits` batch gate to this PR until it merges.
