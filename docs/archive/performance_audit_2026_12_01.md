# No Saints at Sundown: Late-Game Performance Audit & ROI Roadmap

**Date:** 2026-12-01  
**Baseline commit:** `6ef6d2444a6b8ff1ee2af30b39aa99f00f3f7836`  
**Audience:** Michael, Seneschal, Lantern, Beadle, Bailiff, Argon  
**Reference profiles:** Passive autoplay profiles on seeds `67494` and `94534` (plus playtest logs `14323`, `67494`, `94534`)

## Executive Summary & Context

Late-game steps (Days 3 to 5) can still creep past **10 seconds** in role- and situation-dependent deals. Profiling `67494` vs. `94534` shows why: on `94534` (a Marked + Scion deal with heavy night-reading roles), reaching Day 3 evening alone took **35.4 s**, with single steps hitting **7.8 s** (Night 2 dawn) and **14.9 s** (Day 3 wait).

Counterintuitively, a dwindling town population does not shrink solver cost because:
1. The base world table stays fixed at all 10 townsfolk (dead players still had alignments, roles, burdens, and past readings).
2. Each surviving NPC accumulates 3 to 4 private readings, expanding private-state combinations up to $3^k$ (27 to 81 states) across every world bucket.
3. Richer late-game evidence splits worlds into finer buckets while thrashing fixed-size caches.

Cross-referencing Antigravity's microsecond profile against the current `workshop/` and `game/` code shows that **most of the late-game drag comes from cache pollution, redundant no-op calls, and a few unfinished C# handoffs**, rather than fundamentally intractable math.

### Measured Baseline (`94534` through Day 3)

| Stage | Exclusive | Inclusive | Calls | Key Signal |
|---|---:|---:|---:|---|
| `channel_sum_product` (`CaseEval.evaluate`) | 12,831 ms | 30,241 ms | 2,645 | 4.85 ms/call outside compile/roles/movement |
| `world_domain` (`RoleConstraints.fits_weights`) | 7,887 ms | 10,486 ms | 28,773 | 7,882 C# calls (987 ms packing) |
| `live_activity` (`LiveActivity.routes` / factors) | 4,041 ms | 5,098 ms | 9,816 | 5,862 `routes()` calls (829 ms packing) |
| `case_eval_compile` (`CaseEval.compile`) | 3,473 ms | 7,772 ms | 2,675 | 2,009 misses / 2,675 calls (75% miss rate) |
| `reason_attribution` | 1,578 ms | 12,203 ms | 30 | 407 ms per speaking NPC at meetings |
| `pack_inputs` | 2,702 ms | 2,702 ms | 35,041 | GDScript to C# marshalling overhead |

## Prioritized Optimization Backlog (Sorted by Approximate ROI)

| Rank | Item | Approx. ROI | Effort | Drift / Golden Risk | Suggested Owner / Reviewer |
|---:|---|---|---|---|---|
| 1 | Gate `own_home` & `regular_haunts` in `CaseEval.compile` key | Very High | Small | Zero-drift | Argon (Lantern review) |
| 2 | Skip empty `LiveActivity.routes()` calls & trim `route_cache` key | Very High | Small | Zero-drift | Argon |
| 3 | Replace 1,024 / 512 cache cliff wipes with LRU or higher cap | High | Small | Zero-drift | Argon |
| 4 | Vectorize Confessor `own_forgot` in `_class_fits` | High (Confessor) | Small | Zero-drift | Argon |
| 5 | Gate Scion succession splits on Scion being on script | Medium-High | Tiny | Zero-drift | Argon |
| 6 | Coalesce stacked `Mind.refresh_beliefs()` per presentation | Medium-High | Small | Zero-drift (verify trust order) | Argon / Beadle |
| 7 | Vectorize relayed Seer (`testimony_only`) weights in C# | Medium-High (Seer) | Small-Med | Zero-drift | Argon |
| 8 | Smarter "drop-one" filtering in `ReasonAttribution` | Medium-High | Medium | Zero-drift (guarded) | Argon (Lantern review) |
| 9 | Optimize multi-doubt multiplication in `_doubted_role_fits` | Medium | Medium | Zero-drift | Argon (Lantern review) |
| 10 | Decouple 1-trace scenes from the joint movement factor | High (Long-term) | Med-Large | Model / grouping review | Lantern + Argon |

## Detailed Breakdown

### 1. Gate `own_home` and `regular_haunts` in `CaseEval.compile`'s Cache Key
- **What it does in the pipeline:** Compiles a set of cards into world equivalence buckets so the solver can score them once instead of iterating over every raw world.
- **The bottleneck:** `workshop/case_eval_classes.gd` (lines 78 to 85) unconditionally stamps every listener's private home nights (`view.own_home`) and known regular haunts (`view.regular_haunts`) into the compile cache key. Because every NPC has unique private nights and haunts, all 10 NPCs compile 10 identical copies of the same non-movement case instead of sharing 1, driving the **75% compile miss rate** (2,009 / 2,675 calls) on `94534`.
- **Verified safe gating:** Across `workshop/`, `own_home` and `regular_haunts` are only read by movement/sighting/trace cards (`LiveActivity.relevant(cards)`), daytime presence (Augur, Breathstealer `silenced`, or Hexer day evidence), and forgotten Confessor readings (`_is_forgot_place`). Excluding both fields from the key whenever none of those are present is strictly zero-drift and cascades into fewer downstream `fits_weights` and `routes` calls.

### 2. Skip Empty `LiveActivity.routes()` Calls and Trim the Route Cache Key
- **What it does in the pipeline:** Checks whether everyone's night movements are physically possible and whether anyone is forced to be the Lamplighter whenever role constraints run.
- **The bottleneck:** Two leaks combine to cause **5,862 `routes()` calls (~4.87 s)** on `94534`:
  1. `workshop/role_constraints.gd` (lines 185 to 192) calls `Activity.routes()` even when the card set has zero movement, sighting, alibi, or trace cards (and no personal outings).
  2. `workshop/live_activity_pack.gd` (lines 326 to 335) puts the listener's entire `knowledge` dictionary and full `view.timeline` (including daytime nominations and votes) into `route_cache`'s key, even though C# `LiveEvaluateRoutes` only reads `knowledge.self`, `knowledge.own_role`, and `knowledge.own_outings`. That pollutes the cache and repeatedly trips its 512-entry clear.
- **Fix:** Short-circuit when there are no movement-relevant cards and no `own_outings`, and trim `route_cache`'s key to only the fields `LiveEvaluateRoutes` actually reads. Strictly zero-drift.

### 3. Fix Cache Amnesia (Hard Cliff Wipes at 1,024 and 512 Entries)
- **What it does in the pipeline:** Stores compiled cases, role-fit tables, movement factors, and route results so repeated judgements reuse prior work.
- **The bottleneck:** `_compiled` (plus C# `ClearCompiledCases()`), `_fits_cache`, `LiveActivity.cache`, and `route_cache` all perform a **complete `.clear()`** the instant they hit their cap (`workshop/case_eval_classes.gd:129-135, 1150, 1193`; `workshop/live_activity.gd:64`; `workshop/live_activity_pack.gd:332`). Crossing 1,024 entries mid-meeting or mid-dawn nukes the entire hot working set and forces a cold rebuild mid-turn.
- **Fix:** Replace full `.clear()` with half-eviction or lightweight LRU (and consider raising caps once #1 and #2 reduce key bloat). Strictly zero-drift.

### 4. Vectorize Confessor `own_forgot` in `_class_fits`
- **What it does in the pipeline:** Weighs how well each world fits a Confessor's "forgot" location reading based on whether evil or the Marked soul is tied to that spot.
- **The bottleneck:** PR #696 vectorized `forgot_cards` inside `_fits_over`, but missed `own_forgot` inside `_class_fits` (`workshop/case_eval_classes.gd:1068-1093`). When a living Confessor listener evaluates cases with their own private forgotten readings, `_compile_classes_cs` (line 204) sets `marked_m = ALL_PEOPLE` (expanding class counts up to ~10x), and `_class_fits` runs an **uncached pure-GDScript per-class loop** outside `_fits_cache`, twice per `evaluate()` (`fits_before` and `fits`).
- **Fix:** Route `own_forgot` through the existing C# `_confessor_forgot_weights_cs` path (and consider caching). Strictly zero-drift.

### 5. Gate Scion Succession Splits on Scion Being on the Script
- **What it does in the pipeline:** Splits night-movement cards into "before hanging" and "after hanging" for each execution (with 5+ alive) and runs two full movement-profile, scene-table, and guard passes so worlds where the starting Demon was hanged and a Minion succeeded can be scored.
- **The bottleneck:** `workshop/live_activity_factors.gd` (lines 853 to 919) runs these double passes on **every** execution with 5+ alive and any earlier night card, **without checking whether Scion is on the script**. On non-Scion scripts, 100% of that work is wasted; even on Scion scripts, multiple hangings multiply movement-build cost rapidly.
- **Fix:** Early-return when Scion is not on the script (matching how Unrequited, Hexer, Breathstealer, and Monitor are already gated). Strictly zero-drift.

### 6. Coalesce Stacked `Mind.refresh_beliefs()` Calls During Presentations
- **What it does in the pipeline:** Updates an NPC's beliefs when the player presents a case, then applies any trust rewards, wrong-premise penalties, challenge backfire costs, or circumstantial smear backlash.
- **The bottleneck:** `game/workshop_presentation.gd` (lines 160, 291, 307, 310, 315, 346) can trigger **2 to 4 back-to-back full belief refreshes** on the same listener during a single presentation, even though the trust tweaks do not alter the cards on the table.
- **Fix:** Coalesce post-initial trust adjustments into a single deferred refresh at the end of the presentation (mirroring Argon's dawn belief flush). Verify exact trust-order parity on golden and presentation tests.

### 7. Vectorize Relayed Seer (`testimony_only`) Weights in C#
- **What it does in the pipeline:** Checks Seer Red Herring consistency across worlds where a secondhand (relayed/seeded) Seer reading has a valid honest source.
- **The bottleneck:** Right next to the C#-vectorized Marked-count and Confessor-forgot passes, `workshop/case_eval_classes.gd` (lines 1280 to 1293) still runs a **pure-GDScript per-class loop** calling `Solver.source_valid` and `Solver.Roles._seer_rh_weight`. With deliberate seeding (`sim/social_seed.gd`) now spreading hidden-source Seer readings frequently late-game, this path hits far more often.
- **Fix:** Move the per-class relayed Seer weight loop into `workshop/cs/RoleConstraints.cs` alongside the other vectorized weights. Strictly zero-drift.

### 8. Smarter "Drop-One" Filtering in `ReasonAttribution`
- **What it does in the pipeline:** When an NPC speaks at a meeting, figures out which held cards mattered most by dropping one card at a time and measuring how much suspicion shifts.
- **The bottleneck:** Accounted for **12.2 s across 30 calls (407 ms/call)** on `94534`. `workshop/reason_attribution.gd` (lines 862 to 892) still runs leave-one-out checks on candidate cards that contribute little or nothing toward the target.
- **Fix (with guardrail):** In the Connections model, cards **outside** the NPC's core and stored cases are purely additive. Any candidate card that is not in the core, not in any stored case, and has near-zero standalone item lean on the target can be skipped safely without re-evaluating. Cards inside the core or a stored case must still be tested because of interaction effects (such as Town Hall or Gravedigger pairings).

### 9. Optimize Multi-Doubt Multiplication in `_doubted_role_fits`
- **What it does in the pipeline:** Blends role-fit weights when a listener doubts one or more readings (Poisoner or Delusion doubt) by evaluating "all sound" plus each single-reading-broken alternative.
- **The bottleneck:** `workshop/case_eval_classes.gd` (lines 899 to 955) swaps each doubted report to a bare claim and runs a fresh `_class_fits()` call from scratch (`1 + D` full role-fit passes for `D` doubted readings), followed by a GDScript per-class blend loop. Late-game Poisoner/Delusion cases both multiply work and consume `_fits_cache` slots.
- **Fix:** Batch/vectorize the blend loop in C# and evaluate whether single-card swap checks can share base role constraints across alternatives.

### 10. Architectural Proposal: Decouple 1-Trace Scenes from the Joint Movement Factor
- **Current behavior:** In `workshop/cs/LiveActivity.cs` (lines 3230 to 3235), a normal **1-trace murder scene** literally multiplies each world by a single precomputed number (`w1[demon]`) with zero crossing math and zero trust discounting. Night-movement crossing probabilities are only used on **2-trace scenes** (passerby contamination). Yet because traces live inside the joint movement factor, evaluating even a single standalone 1-trace card spins up the full movement-factor pipeline (night routes, all 10 profiles, Scion splits). On non-walker Connections rows, each trace also becomes its own separate item (`workshop/connections.gd:717-719`).
- **Proposal:** Split 1-trace scenes into a lightweight, movement-free factor (just `w1[demon]`, respecting Scion succession if Scion is on the script) and bundle trace items uniformly across walker, Hexer, and mixed scripts. Keep 2-trace scenes connected to crossing probabilities.
- **Review needed:** Requires Lantern's sign-off on Connections item grouping and golden re-baseline if non-walker trace bundling changes interaction terms.

## Design Tradeoffs Discussed (Hold / Not Recommended Yet)

- **Demon night-kills as a 100% hard clear vs. 95% soft clear:** Currently a night kill is a soft 95:5 multiplier (`workshop/public_evidence.gd`), pruning 0% of worlds. Turning it into a hard clear that drops worlds from the universe would prune **30%** of evil teams after 1 night kill (120 to 84), **53%** after 2 (to 56), and **71%** after 3 (to 35). However, it would close off future Demon-kills-Minion bluff plays unless toggled per script. **Recommendation:** Land Items 1 to 8 first before giving up design space.
- **Jinxing solver-expensive setups (e.g., Marked + Scion):** **Recommendation:** Hold off. `94534`'s drag was driven primarily by cache pollution and redundant route checks rather than intractable combinatorics. Reserve jinxes for future mechanics that truly multiply the whole universe (such as two simultaneous hidden burdens).

## Minor Housekeeping Note

- **`GEMINI.md` CI lane sync:** Bailiff updated `AGENTS.md` on Dec 1 for the new 4-lane PR CI (`docs`, `presentation`, `code`, `belief`, with `game/` now triggering the slow list), while `GEMINI.md` (line 73) still references the pre-#703 `sim/` and `workshop/` rule and the old ~155 suite count. Worth syncing in a docs-only PR.

## Recommended First Patch Batch

Bundle **Items 1, 2, 4, and 5** (all small, strictly zero-drift, no model changes) into a single Argon PR, re-run the `94534` passive profile to measure the new baseline, then follow up with **Items 3, 6, 7, and 8** based on what remains at the top of the profile.
