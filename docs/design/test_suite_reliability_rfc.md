# Test suite reliability and runtime

**Status (Michael, Dec 13):** accepted for building. Astra builds the overhaul piece by piece from
this RFC plus the combined lead review ([test_suite_reliability_rfc_review.md](test_suite_reliability_rfc_review.md)).
Michael reverses his Dec 1 decision that main and the nightly run keep their own suite split, so
change B may put full runs through the PR picker. The RFC below is as written by GPT Astra.

**Seeds and outcomes (Michael, Dec 13), now in CLAUDE.md's Tests rule:** scenario tests use
bounded, setup-only searches with `tools/fixture_seeds.gd` (finding the cast or conditions, never
the outcome); behavioural outcomes are exercised deterministically through controlled inputs and
the scoped decision draws (#1016); statistical tests may use a documented fixed seed cohort, stating
its size, expected rate and tolerance, and asserting a non-zero eligible count; historical
regression tests may keep a specific seed, citing the playtest or PR and failing loudly if the deal
no longer reproduces.

**Deduction Village Game · Testing RFC · Review draft · 12 December 2026**  
[Project repository](https://github.com/kultcher/deduction_game) · [Health-check baseline](https://github.com/kultcher/deduction_game/tree/9e5d02d9) · Implementation pending review

## Decision requested

Approve two independently reversible changes first. Measure and balance the full CI run. Then convert the expensive search in `test_self_sighting` into explicit scenarios while retaining a small played-game check. Use the pilot results to decide how much shared fixture code to build and whether any production randomness needs an injection point.

**The rule for new tests is to construct the conditions, run the real decision, and observe its consequences.** If a test asks whether a lie *can reach* its subject, let the game deliver it. If it asks what the subject *makes of* the lie, give them the evidence directly. Both questions matter. Making the second depend on the first makes a failure hard to interpret.

No gameplay retuning, solver rewrite, golden baseline update, blanket test removal or relaxation of required checks is proposed.

## 1. What prompted this

The December 12 health check reported the following observations. These are historical samples from the review, with no fresh benchmark run for this RFC.

| Observation | Implication |
| --- | --- |
| 7 of 8 distinct failures, accounting for 17 of 18 occurrences, were attributed to fixture or sampling assumptions. | Record cause separately from the failing assertion. The sample is too small to estimate a long-term failure rate. |
| 382 suites, about 130 cumulative minutes, median 4.6 seconds. | Start with the expensive tail. Cumulative seconds measure compute cost. The last shard to finish determines elapsed suite time. |
| Run #973 ranged from 18.9 to 56.9 minutes across shards. | Equal suite counts leave capacity idle. At 130 minutes across four workers, even perfect balance would take about 32.5 minutes before overhead. |
| Self-sighting varied from roughly 1–17 minutes and separately hit the 40-minute limit. Connections pairings varied from about 3–13 minutes. | Inspect search work and script errors separately. A timeout alone cannot identify the cause. |

A seed reproduces a run on a given build. Adding an unrelated random draw can change every later choice. The existing [fixture search helpers](https://github.com/kultcher/deduction_game/blob/main/tools/fixture_seeds.gd) improved on fixed lucky seeds by finding games with the right events. They still pay for every unsuccessful game. Worse, a search that selects a game *because the expected decision happened* can conceal a regression in how often it happens.

## 2. Which kind of test belongs where?

| Kind | Question | Setup and assertion | Default placement proposed |
| --- | --- | --- | --- |
| Unit | Is the local rule right? | Minimal inputs. Check boundaries, exclusions and exact outputs. | Fast PR list when within budget |
| Scenario | Given these facts, what does the NPC do? | Small valid world, explicit knowledge, real decision or evaluation. Check the relevant change and a negative control. | Fast or belief PR list by measured cost |
| Integration | Do the systems connect? | Start upstream of the handoff. Generate, deliver and consume a real event. Verify identity, timing and downstream state. | Relevant PR lane plus full run |
| Simulation | Does the behavior emerge at the intended rate in play? | Predetermined seed cohort, unmodified RNG, explicit denominator and range. Report misses as well as hits. | Full run, with larger exploratory batches scheduled separately |

These categories describe intent. Keep current PR selection, changed-suite coverage and full-run membership during migration. Preserve golden comparisons, cache invalidation tests, complete game flows and genuine transmission tests. A rare event missing from a sample is a failure if the test promises reachability within that cohort. A setup search miss in an inference test is a fixture failure. Both stay visible.

## 3. Pilot — the sighting that could not have happened

[Current suite](https://github.com/kultcher/deduction_game/blob/main/tools/test_self_sighting.gd) · [Reasoner](https://github.com/kultcher/deduction_game/blob/main/workshop/reasoner.gd)

A good NPC knows they stayed home on Night 1. Someone says they saw that NPC on the hill. Does the listener distrust the speaker? A second question matters just as much. Which innocent explanations does the listener think are possible?

**Keep the constructed direct checks.** A plain sighting and a Medium relay survive initial filtering. A Night Watch list is set aside when the model cannot weigh a potentially broken list and retained when the live model can mix those possibilities. Preserve the mix-disabled control, all three dialogue objections and the absence of objections when the listener knows they went out.

**Replace the inference searches with named cases.** Construct one legal script per condition. Hold the listener's accessible information constant across comparisons. Keep hidden alignment out of the listener's inputs unless a real rule reveals it.

| Case | Vary just this | Required result |
| --- | --- | --- |
| Framed listener | Add one firsthand false sighting to a clean control. | The planter's evil log-odds increase within that night's evidence. Verify that exactly the intended card changed. Log the overall posterior for diagnosis. |
| Sleepwalker (proposed addition) | Use a legal outing and an honest witness. Reproduce the listener's uncertainty about their own movement. | The suite header mentions this case but its entry point does not run it. Confirm coverage elsewhere or add a comparison against a listener certain they stayed home. Agree on the expected ordering before implementation. |
| Invented relay, Changeling excluded | Use an impossible relay with the existing alternative explanations controlled. | Preserve the current posterior floor of 0.80 for the relayer in this case. |
| Invented relay, Changeling possible | Evaluate absent, relayed and firsthand versions with the same speaker. | Relay raises suspicion above absent and is at least firsthand minus 0.02. Test both script variants every run. |

The numeric bounds above come from the current relay assertions. They are local regression contracts pending design review. Do not apply them to arbitrary deals. In one historical framed case, suspicion rose from 0.17 to 0.42. A final threshold of 0.60 would have called that a failure even though the evidence pushed in the intended direction.

**Keep the delivery path covered.** Identify an existing integration test that proves a planted report reaches its subject with the right source, subject and night. If none does, add one bounded played-game case using the real transmission path. Do not insert the delivered card in that test. Record the exact replacement for each old assertion before deleting a search.

**Prove the pilot can fail.** Locally suppress the sighting contribution and confirm the framed case fails. Separately interrupt delivery and confirm the integration check fails while the inference case still passes. Revert both deliberate faults. Repeat the clean pilot with unrelated RNG consumption before setup and with cases in reversed order.

## 4. Smallest useful fixture API

Proposed location is `tools/fixtures/test_scenario.gd`. Both local and CI discovery treat top-level `tools/test_*.gd` files as executable suites. Keep the helper out of that glob. Start with local functions in the pilot and extract only the setup shared by a second suite.

Illustrative GDScript, with proposed names. Each evaluation starts from an independent copy of the same inputs.

```gdscript
var scene = TestScenario.home_on_night("agnes", 1)
scene.allow_minion("changeling", false)
scene.add_witness("jory")
scene.validate_or_fail()
var control = scene.build_fresh()
var framed = scene.build_fresh()
framed.give_sighting("agnes", "jory", "agnes", 1, "hill")
var before = control.evaluate_night("agnes", "jory", 1)
var after = framed.evaluate_night("agnes", "jory", 1)
check(after.used_card_ids.has(framed.sighting_id), "sighting was weighed")
check(after.log_odds > before.log_odds, "sighting implicates Jory")
```

- **Construct legal state.** Use production constructors and evidence formats. Validate IDs, script eligibility, phase, role and burden compatibility, source, recipient and dates. A missing required role fails setup immediately. Explicitly label malformed inputs used to test rejection.
- **Separate truth from knowledge.** Declare what happened and what each NPC learned. Never infer that a listener knows a role from its presence in the world. For belief tests, run the production evaluator with fresh caches. For cache tests, preserve the cache and exercise real invalidation.
- **Keep the expected result independent.** Helpers may expose cards, scores and recorded actions. They may never compute the expected verdict by reimplementing the judge, inject the conclusion being tested, or silently retry until a check passes.
- **Keep failures local.** Print the case, actor, phase, script differences, relevant card IDs, before/after values and failed prerequisite. Bound remaining searches by attempts and log seeds tried, hits and elapsed time. Stop with a failing result on exhaustion.

### Controlling a random decision

First use existing deterministic inputs. For example, [social seeding](https://github.com/kultcher/deduction_game/blob/main/sim/social_seed.gd) already derives a local roll from the world seed and decision parts. It does not require replaying a village to exercise the trust gate.

If a case still needs control, inject a **roll** scoped to a single world and keyed by decision, actor, recipient and event identity. Force a value below or above the real threshold. Production code still checks eligibility, computes the chance, compares the roll and applies consequences. Never force the answer to “share” or “refuse.”

For an eligible attempt expect exactly one matching draw. For an ineligible attempt expect zero. Fail on unused required overrides, repeated draws or unexpected keys in the controlled scope. Other decisions retain their normal behavior. Clear overrides with the fixture. No global queue, serialized switches or changes to normal RNG order. Require a clean golden diff before merging any production hook.

### Which draws a fixture controls

The per-world callback replaces `Mind.forced_decisions` (review H1 and H2). Only `Mind.decide`, `decision_roll` and `decision_pick` use it. They consume the real shared-stream draw first. The fixture substitutes a float for a probability or a valid integer index for a choice. Matching call sequences keep the same RNG state. A different outcome can still lead to different calls later.

Use `tools/fixtures/decision_draw.gd` for a single action. Capture the world, day, phase, actor, topic, target and event when installing the expectation. Supply a phase explicitly if the command advances into it. Keep the fixture alive and assert `finish(w)` immediately after the action. Pass `eligible=false` to check that no draw occurs. Only one expectation can be active per world.

For local keyed rolls, choose the seed and inputs. For daily mood, choose the actor, day and traits. For broken readings, run the scenario under each Storyteller mode (off, neutral, evil, good) and call `read_town`. The decision callback leaves all three alone. See the appendix for other independent streams.

## 5. CI and diagnosis

[Workflow](https://github.com/kultcher/deduction_game/blob/main/.github/workflows/ci.yml) · [Runner](https://github.com/kultcher/deduction_game/blob/main/tools/run_gd_tests.py) · [Shard picker](https://github.com/kultcher/deduction_game/blob/main/tools/ci_pick_suites.py) · [Historical weights](https://github.com/kultcher/deduction_game/blob/main/tools/ci_suite_times.txt)

1. **Measure first.** Pass `--timings logs/test-run/timings.json` per shard. Upload JSON alongside text logs even on failure. Persist after each suite using atomic replacement and record the active suite before launch. Keep existing seconds and pass fields. Add status, exit code, shard and commit. Distinguish startup/build failure from an empty successful run.
2. **Reuse the PR scheduler.** Full runs currently distribute by index and append `test_meeting_stream` to shard four. The comment suggesting isolation is misleading. Feed the complete discovered list through the existing longest-first picker, including that suite once. Check whether it has a real isolation dependency before removing special handling. If pinned, charge its weight to that shard first. Assert that shard union equals discovery and intersections are empty. Handle empty shards without invoking the runner with no names, which would run everything.
3. **Refresh weights.** Start with recent successful Linux full runs. Use a rolling median of five comparable results when available, retain the existing 15-second fallback for unknown suites, and flag timeouts separately. Compare predicted and actual shard totals. Refresh through a reviewed diff after major conversions. Avoid CI commits on every run.
4. **Expose hangs.** The runner currently captures output until exit and can lose stderr on timeout. Stream both channels to per-suite logs. On a fatal script error, record the first error and allow a short grace period for ordinary exit before terminating a stuck process and draining output. Preserve ordinary assertion collection and existing nonzero/printed-failure detection. Retain the 2,400-second CI safety limit during measurement.
5. **Classify honestly.** Machine status distinguishes pass, assertion, explicit setup miss, script error, timeout and infrastructure failure. During triage add the confirmed cause, such as gameplay regression, stale expectation, invalid fixture or sample variance. Leave unknown causes open. Never turn a red result green through automatic retries or classification.

Test the runner with tiny subprocesses that print a failure and exit zero, write a script error to stderr and hang, emit partial output then time out, or exit cleanly. Verify exit status, retained logs, partial timings and continuation to the next suite. Test scheduling with duplicate list entries, new suites and fewer suites than shards.

## 6. Migration order after the pilot

| Priority | Suite | Replace or isolate | Coverage to retain |
| --- | --- | --- | --- |
| P1 | `test_sexton_fake_toll` | Set up an eligible bluffing night and an ineligible control. | Real decision, once per case, lie record, duty story, delayed disclosure and no actual suppression. |
| P1 | `test_withheld_asks` | Supply claim age, known readings and eligible asker. Separate private and meeting paths. | Pair/day and meeting limits, private recipient, deferral or deflection, bluff response and later refusal resolution. |
| P1 | `test_connections_pairings` | Split by evidence family. Compare each card alone, both and a mismatched partner. | Real grouping and downstream belief effects, including movement and Demon-type interpretation. Keep a cross-family integration case. |
| P2 | `test_own_gift_doubt` | Test below, at and above the trigger. Separately supply conflicting evidence to the real judge. | Confirm evidence raises doubt above the prior and the NPC uses it for the correct night. Track natural incidence separately. |
| P2 | `test_seeding` | Separate trust and eligibility checks from chance, Demon boost and relay sampling. | One attempt per reading/listener even after failure, source privacy, actual relay and a fixed-cohort probability check. |

Reorder by measured cost and recent breakage. For probability tests, document the population, number of independent eligible trials, expected probability, tolerance and rationale before running. Count attempts separately from successes. Never widen limits merely to fit the latest seeds.

## 7. Merge plan and acceptance

| Change | Evidence required before merge |
| --- | --- |
| A · Instrumentation | Per-suite timings and both log streams survive failure. Capture a comparable baseline before changing scheduling. |
| B · Full-run scheduling | Identical suite membership, no duplicates, unchanged PR lanes and golden rules. Compare old and new assignments on the same recorded times, then verify on CI. |
| C · Self-sighting pilot | Assertion mapping, both relay branches, delivery coverage, deliberate-fault results and before/after timings. No seed search in the inference cases. |
| D · Remaining conversions | One suite or tightly related family per review. Introduce a production roll hook only in a separately reviewable change with evidence it is necessary. |

**Proposed targets for review.** Aim for the pilot's deterministic cases to fit the existing roughly 15-second fast-suite budget on Linux. Compare medians over five comparable runs and report the slowest run. Aim for the longest full shard to finish within 25% of the mean shard time. Track cumulative suite time separately. These are investigation thresholds, not permission to drop coverage. An indivisible long suite may set a higher floor.

For each conversion record the old check, replacement, retained integration path, measured seconds, failure evidence and remaining risk. If coverage is disputed, keep the old check while resolving it. Scheduling can revert independently of fixture changes. A gameplay or golden change blocks this maintenance work until explained.

## 8. Questions for reviewers

1. **Behavior and coverage.** Which proposed fixtures could create impossible knowledge or bypass the very handoff being tested? Name the smallest played-game check that would catch each gap.
2. **Belief model.** Are the relay floor and firsthand tolerance intentional design guarantees? If a threshold is incidental, propose a stronger invariant and a counterexample that distinguishes it.
3. **Architecture.** Which existing constructors or fixture helpers should the pilot reuse? Can the first two conversions avoid a production RNG hook entirely?
4. **CI.** Does meeting-stream require isolation for a reason beyond runtime? Which slow suites have caught unique regressions and should stay on the PR path?

Please return each finding with **section, severity, concrete failure example, proposed change and verification**. Identify blockers separately from follow-up ideas. The first implementation decision is whether to proceed with A–C. Broader migration depends on what the pilot demonstrates.

## Appendix · Random draw audit

Snapshot of main `9eabff1` with the H1 replacement. Paths are relative to `sim/` with the `.gd` suffix omitted. Recheck with `git grep -nE 'RandomNumberGenerator.new\(|rng\.randf\(' -- 'sim/*.gd'`. This inventory covers those matches, plus the daily hash and the integer choice.

| Stream | Files and lines | Fixture control |
| --- | --- | --- |
| World decisions | world_base 149 and the integer draw in `decision_pick` | Scoped callback after consumption |
| Other world draws and initialization | world_base 16, 141 · world 168, 253, 327 · world_night 663 · evil 127, 708, 1219, 1267, 1411, 2450 · mind_cases 243, 349 · presentation_reply 163, 171 · roles/breathstealer 66 · roles/confessor 60 · roles/warden 41 · social 344, 364 · social_approaches 58 | Real world seed and state |
| Local keyed | burdens 75, 260, 296, 316, 399, 503, 642 · confront 40 · evil 168, 434, 2058 · evil_frames 123 · lie_guilt 58 · mind_dialogue 551 · mind_meeting 742, 749, 751 · social 764 · social_approaches 356, 374 · social_seed 27 · social_tavern 78, 373 | Fixed keys and seed |
| Daily mood | mind_dialogue 240 | Actor, day and salt |
| Storyteller | storyteller 95, 237, 293, 363, 394, 402, 443 · roles/archivist 207 · roles/clerk 101 · roles/psychologist 264 | Set the lean and world inputs |
| Independent deal, shadow and town hall streams | storyteller_deal 83 · mind_shadow 53 · world_base 323 | Stable world and actor inputs |
| Script builder | script_builder 133, 164 | Explicit nonzero script seed |
