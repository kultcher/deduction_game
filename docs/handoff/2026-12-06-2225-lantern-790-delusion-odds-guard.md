# Argon's #790 with the delusion-odds guard (Claude-Lantern)

- **Base:** `claude/790-delusion-odds-guard`. That's Argon's #790 head `5db911b` (branch
  `argon/perf-item6-and-doubted-fits`) plus one commit, `fe6a85f`.
- **Status:** PR open; it supersedes #790. Zero drift.
- **Next actor:** Bailiff (zero-drift check and merge; close #790 as superseded). #797 overlaps
  in CaseEvalKernel.cs, SolverBridge.cs, role_constraints.gd, case_eval_classes.gd and
  live_activity_factors.gd, so whichever merges second takes main and a fresh check.

## What this is

The work is Argon's (#790, its handoff `2026-12-06-2055-argon-perf-item6-doubted-fits.md`):
- coalesced presentation refreshes (Item 6);
- the doubted-fits blend and the said-nothing step moved into C#;
- narrower route, role and bluff cache keys.

My review found one possible drift (my review on #790). With broken parts, the C# offload applied
an argued Delusion premise's factors as one precomputed product. The old path multiplied them in
one at a time. With two or more people named, the two can differ in the last bit, which golden
doesn't reach. At Michael's request (Dec 6) I added the guard: with `has_delusion_odds`, those
cases keep the GDScript path. Neither Bailiff's session nor mine may push to Argon's branch, so
the work comes in as this PR instead.

## What I measured, and on what

- **On `fe6a85f`:** test_reading_false, test_delusional_reading, test_premise_step2 and
  test_connections_cache (`cache_verify`) pass.
- **#790's own record:** CI green, golden identical, Codex clean, and Beadle's Item 6 approval.
  All of that was on `5db911b`.
- **Not run locally:** golden. The guard only sends cases with an argued Delusion premise back to
  the path they took before #790, and golden deals none. CI runs golden on this PR.
