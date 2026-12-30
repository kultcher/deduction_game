# No Saints at Sundown | Reasoning styles and selective world pruning

**Design and performance review · 29 December 2026 · Codex**  
For Michael, Seneschal, Lantern, Argon, Assessor, Beadle, Quill, Vicar and Herald

**Status** — Research proposal for discussion. The styles experiments have run. The selective pruning experiment below has not. No implementation, balance sweep or change to a settled design decision is authorized by this report.

## Decision in brief

**Test one reversible assumption per listener before building a general system for pruning worlds.** Begin with an NPC who has a specific reason to trust someone and provisionally sets aside the possibility that they are evil. Let a player challenge that assumption. Measure whether this creates an understandable disagreement and whether the C# kernel can actually skip expensive work.

Two decisions can be made independently. Lantern can establish whether a mistaken assumption makes for a better investigation using a full calculation as a reference. Argon can establish whether skipping the affected classes would repay the cost of selecting them. A good result on either question is valuable. Neither guarantees the other.

| Question | Recommendation |
|---|---|
| Keep the existing styles? | Keep the corrected 1.5× version as the comparison. Finish the proposed stronger-discount check. |
| Turn up the preferred evidence again? | Low priority. The 2× test changed confidence but produced the same count of changes in first place. |
| Restore the faulty grouping? | No. Its useful lesson is how much disagreement appeared when people drew on different evidence. |
| First approximation to investigate? | One provisional clear chosen from yesterday’s information, with a stated reason and a way to reopen it. |
| First engineering question? | How much time is spent on classes a cheap listener-specific mask could skip, before the expensive work runs? |
| What would justify proceeding? | Different, explainable theories that the player can challenge, or a measured end-to-end saving within a separately agreed behavior budget. |

## 1. What we are trying to improve

Michael’s concern is that the town often works out the **whole evil team** before the player does. Agreement on a single obvious suspect can be entirely appropriate. The revealing moment is what happens once that person is hanged. Does everyone already know whom to hang next? Does anyone need the player to reconnect old testimony with the death?

A useful wrong belief has three properties. The player can discover why someone holds it, can present evidence relevant to it, and can watch that person reconsider. An arbitrary mistake gives the player little to do. An NPC who spots a connection the player missed can also be valuable, especially if the NPC says what they spotted.

### Case 90566 as a reference investigation

The original log ran on `8ccf2c7e4`. The replay reproduced all 37 eligible good-listener suspicion values at nine ballots to floating-point precision. The first text mismatch concerned the player’s private prediction display. These are observations from one historical build. Subsequent changes to roles, including Vindictus, matter if the team replays the deal on newer code.

| Moment | Michael’s reasoning | What the replay showed |
|---|---|---|
| Day 2, case #86 against Jory | Desmond might be framed. A Changeling or Marked could explain some evidence. An execution also buys a Gravedigger reading. | All five good listeners hearing the case made Desmond their leading suspect. The Clerk/Warden record was the largest new contribution against him. |
| Day 3, case #131 against Merritt | A Greta–Merritt partnership made little strategic sense. Michael explicitly considered Howell instead. He was about 50/50 on Merritt and wanted to resolve a world. | All four eligible good listeners grew more suspicious of both Merritt and Greta. Three voted for Merritt. Jory then tried to execute Greta. |
| Jory dies overnight | His challenge to Greta’s Wakeman story deserves another look. | The same movement cards and context for each survivor acquired much more weight. Finnegan and Isobel moved sharply before new testimony. |
| Day 5, case #181 against Howell | Michael had already identified the original evil trio by Day 4. The Square lookout and Veteran report made Howell compelling. | Finnegan still trusted Howell that morning. The presentation moved Finnegan and Isobel by about 44 points each. This is the player agency to preserve. |

**Suspicion on the gameplay scale, rounded to 0–100.** These are separate checkpoints and subjects. They are distinct from the solver’s underlying probabilities and the Workshop badge.

| Listener | Desmond, before → after #86 | Greta, Day 3 close → Day 4 morning | Howell, before → after #181 |
|---|---:|---:|---:|
| Agnes | 23 → 54 | 51 → 65 | 49 → 67 |
| Finnegan | 17 → 46 | 25 → 54 | 14 → 58 |
| Kiran | 27 → 68 | — | — |
| Isobel | 23 → 48 | 22 → 54 | 19 → 63 |
| Merritt | 20 → 46 | — | — |

For Greta, the movement contributions in log-odds rose from 1.61 to 3.47 for Agnes, 0.94 to 2.66 for Finnegan and 0.83 to 2.93 for Isobel. Their movement groups contained 12, 12 and 11 cards respectively. The changed public state can rationally change the meaning of old evidence. The human question is who would spontaneously revisit all of it. The replay did not isolate Jory’s death from every other overnight change.

**Separate issue for Quill and Lantern.** In a replay at filing, #181 scored Moderate at 2.93× odds against a Strong threshold of 3.5×. Removing the Veteran report left 2.90×. Removing the lookout left 1.17×. The two together gave 2.68× against 2.66× for the lookout alone. The report’s small incremental effect merits a separate check. Preserve this distinction when testing styles. An average juror’s grade and the actual movement of three people with differing histories answer different questions.

**Interpretation.** Michael entertained the correct team before committing to it. A nomination can be a way to learn, a compromise the town might accept, or an attempt to dislodge someone already on the block. Treating each nomination as the player’s highest suspicion would misread this game.

## 2. What the styles experiments establish

The reviewed experimental head is `mock/styles-sweep-on` at `e5f380bd9`. Mixed towns assign Simplifier, Empiricist, strong Conspiracist and ordinary reasoning by position, with every third seat also Stubborn. The styles operate mainly on evidence contributions after evaluation. Stubborn carries part of yesterday’s view forward, with exceptions for proof and adjustments for firsthand information. Mercenary remains a separate voting proposal.

Michael’s latest decision permits early cases to land differently according to style. For ten NPCs, style strength is full with at least nine alive, 75% with eight, 50% with seven, 25% with six and zero at five or fewer. The earlier exemption for fresh player cases is off. Preserve that choice in the comparison. The seven-person settings are still a design question.

### Corrected results supplied by Seneschal

Share agreeing on a leading suspect across five games with nobody playing. The faulty row is included only to explain the change in direction.

| Version | Day 1 | Day 2 | Day 3 | Day 4 | Day 5 |
|---|---:|---:|---:|---:|---:|
| Existing town | 60% | 70% | 75% | 80% | 75% |
| Corrected 1.5× | 46% | 67% | 75% | 73% | 83% |
| 2× preferred evidence | 49% | 87% | 78% | 81% | — |
| Earlier faulty grouping | 51% | 49% | 59% | 60% | 88% |

- Eight bot games, holding clues fixed, produced **13 of 167** changes of top suspect at each strength, about 7.8%. Check whether the same 13 changed and whether the replacement suspects were the same. Equal totals can conceal different effects.
- On Day 4, the average number of people each listener judged at least 70% likely to be evil fell from **2.1 to 1.3**, roughly 38%. This could leave room for the player after the obvious execution. Check how many of those people were actually evil and whether the uncertainty survives the next refresh.
- The corrected five-game comparison had eight good executions against five, with good winning one game in each arm. This sample cannot establish a balance effect. The 167 observations also share games and listeners, so they are not 167 independent deals.
- The earlier five-deal work lists 90566, 70821, 54667, 69657 and 76676. Record the exact build, seeds, surviving games per day and denominator for the corrected runs before combining reports. The supplied summaries do not establish all of those details.

### What the faulty version taught us

A single average over a mixed movement group could reduce a lookout’s contribution against Nisha simply because nine unrelated cards did not mention her. It could also implicate someone as a participant in a supposed frame who had only mentioned their own alibi. The correction uses relevant cards for each person where available. The Conspiracist still estimates source contributions within a group, so verify that a person mentioned in a dispute really contributed an accusation before blaming them.

Assessor’s earlier four paired bot games used `10de0a477` and `0bcb39271`, before the latest case and Stubborn changes. In 300006, Empiricist Isobel preferred hanging Howell after two sightings, one supplied by the Demon. A single vote altered the execution. In 300004, Stubborn delayed Greta’s response to a lie she could personally check. These are useful behavioral fixtures even though their rates do not describe the current head.

## 3. Why large multipliers can leave the same person in first place

A multiplier scales an evidence contribution in log-odds. If one clue takes belief from 30% to 60%, weighting the clue at 0.5× yields about 44.5%, and 1.5× yields about 73.7%. Those are meaningful shifts. A ranking depends on the difference between two people’s scores.

For a simplified comparison between Agnes and Desmond, let R be the difference from the remaining reasoning, G the difference from gift reports and P the difference from physical clues. Positive favors suspecting Agnes. The score gap is **R + gift weight × G + physical weight × P**. The full game also has grouped interactions, reconciliation, attention and acting adjustments.

| Illustrative gap | Ordinary | Gifts 0.5×, physical 1.5× | Gifts 0.1×, physical 1.5× |
|---|---:|---:|---:|
| Both kinds favor Agnes. R = 0, G = 0.4, P = 0.2 | +0.60 | +0.50 | +0.34 |
| Evidence conflicts. R = 0, G = 1.3, P = −1.0 | +0.30 | −0.85 | −1.37 |
| Same conflict, plus a common lead. R = 1.5 | +1.80 | +0.65 | +0.13 |

In the last row, a 15-fold preference for physical evidence leaves Agnes ahead. Removing gift evidence entirely produces a tie. In the middle row, both settings already favor Desmond. A stronger multiplier has little additional room to change the winner.

**A second limitation is timing.** Two clues might each contribute 0.1 alone and 3.0 together. Scaling a combined result after evaluation can leave much of the joint inference intact even when an NPC is meant to disregard one clue. The current code groups evidence and has separate core and case interactions. The size of this effect in actual games remains unmeasured.

**Cheapest diagnostic for Lantern.** On the existing matched observations, report which person each evidence family favors, how often those leaders differ, and how much of each leading margin comes from baseline, firsthand/core, reports, movement, case interactions and remaining terms. Re-rank all candidates at 1.5× with disfavored weights of 0.5, 0.1 and zero. Keep mixed contributions separate where attribution is ambiguous. Compare a small sample with actual omission of a clue before evaluation. The difference estimates how much a late multiplier misses.

If the categories largely agree, further multiplier tuning has limited scope. If the categories conflict often but rankings barely move, inspect shared baseline and joint deductions before adding styles.

## 4. What the solver can skip

There are three distinct operations. Exact grouping evaluates indistinguishable worlds once and preserves their combined weight. Approximate grouping deliberately ignores selected distinctions. Selective pruning sets aside some possible explanations for a particular listener. Only the last two can change beliefs when implemented correctly.

In the December 21 burden study, each evil team could have one Demon and one good holder of one of four burdens. The raw count for that configuration is C(n,e) × e × (n−e) × 4. Other scripts and questions can omit dimensions.

| Historical fixture at `abc97154` | 10 NPCs, 3 evil | 13 NPCs, 4 evil |
|---|---:|---:|
| Possible evil teams | 120 | 715 |
| Teams with a designated Demon | 360 | 2,860 |
| Raw worlds with four burden choices | 10,080 | 102,960 |
| Compiled classes without evidence | 360 | 2,860 |
| Classes for two sightings | 2,880 | 28,600 |
| Classes for three Seer reports | 2,124 | 16,720 |
| Classes for five sightings, claims and all fixture reports | 5,400 | 52,360 |

The previous GDScript prototype reduced rows by 25% but took **309 ms against 200 ms** across the gameplay sample. Treat these as historical examples. Current runtime needs fresh profiling. Sampling raw worlds uniformly can also discard whole small classes while oversampling large, redundant ones.

### What one assumption could remove

For a good listener who knows their own alignment, with g additional known-good people and b specified evils, the unrestricted combinatorial count becomes C(n−1−g−b, e−b). The following numbers precede all other evidence and feasibility checks. They count original evil teams, including dead members, without modeling conversions.

| Extra assumptions | 10 NPCs, 3 evil | Reduction | 13 NPCs, 4 evil | Reduction |
|---|---:|---:|---:|---:|
| None | 84 | — | 495 | — |
| One good | 56 | 33% | 330 | 33% |
| Two good | 35 | 58% | 210 | 58% |
| Three good | 20 | 76% | 126 | 75% |
| One evil | 28 | 67% | 165 | 67% |
| One evil and one good | 21 | 75% | 120 | 76% |
| One evil and two good | 15 | 82% | 84 | 83% |

**These are opportunity counts, not predicted speedups.** A trusted candidate may already occur in few expensive surviving classes. A cheap class and a costly movement class are very different savings. If only 30% of elapsed time is skippable and one third of that work disappears, the ideal time saving is 10% before overhead. Measure that fraction first.

### Where Argon should look

- `workshop/cs/WorldDomain.cs` and `SolverContext.cs` enumerate and cache a shared universe with packed team and holder identities. Keep its order and reuse.
- `workshop/case_eval_classes.gd` compiles classes shared across listeners. They already distinguish evil teams. A provisional clear can be tested against the team bitmask without splitting a class by holder. Verify the specific alignment and time represented for each route.
- `workshop/cs/RoleConstraints.cs`, `LiveActivity.cs` and `CaseEvalKernel.cs` are candidates for measuring which expensive steps occur after a listener is known. Shared work already paid for cannot be credited as a saving. Compare a simple early branch against an active-index list only if profiling warrants it.
- `workshop/connections.gd` evaluates separate items, a core, case interactions and acting adjustments. `game/workshop_bridge.gd` and `workshop_ownership.gd` carry listener state. Keep the assumption fixed across comparable calculations. Include it in affected cache keys. Keep shared class data immutable.
- Check whether a supposed saving is just deferred to explanation, case inspection, influence attribution or an unmasked fallback. Preserve the unmodified average Workshop juror for the first experiment.

## 5. Proposed first experiment — one provisional clear

**Question for the player.** Could I discover that Finnegan trusts Desmond, show him why that trust is misplaced, and watch him reconsider Jory too?

### Selection and lifetime

1. At a day boundary, take a snapshot of what the listener believed before today’s new evidence. Start with no clear on Day 1. No more than one living person may be provisionally cleared.
2. Require an identifiable reason available to that listener, such as a trusted firsthand observation or a prior public defense supported by a clue. Exclude self, mechanical clears and anyone already ruled out by hard knowledge. Allow no selection. Never use hidden alignment, the true deal or the player’s private notes.
3. Hold the choice stable during the day. Record the person, reason, age and trigger for release. Use deterministic tie-breaking. Do not let the resulting reduced suspicion renew its own justification tomorrow.
4. For a first diagnostic, compare an unrestricted view with the same evidence under the assumption. Keep the prior and evidence comparisons consistent. Conditioning a verdict after all work is complete can establish behavior but saves no computation. Verify how conditioning affects the item baseline, joint contributions and final reconciliation.
5. Reopen when hard facts conflict, no viable world remains, the player explicitly challenges the clear, or the assumption expires. Test a full reconsideration before selecting again. Start with no new clears at the existing late-game cutoff. Thresholds and exact triggers remain Michael’s decisions.

### The main failure to prevent

A hard cut gives the omitted possibility zero support. Multiplying by even powerful new evidence cannot bring it back. **Release must run before evaluating the challenge.** A trigger that depends on the pruned solver concluding its own assumption was wrong can never be trusted.

Keep proof flags, public knowledge, permissible testimony and the listener’s private working assumption separate. A temporary clear must never create public proof, leak an alignment, block a nomination mechanically or be repeated as an independently verified fact. A hard cut is useful as an extreme diagnostic. If it produces artificial certainty, test a small, deterministic reserve of counterexamples or a soft alternative. A soft weight on every world is a behavioral control and ordinarily saves no CPU.

A challenge should restore consideration of the alternative. It need not win the vote. This preserves Michael’s decision that styles may soften a case early. Test direct accusations, indirect contradictions such as the Jory case, weak irrelevant cases and repeated filings. Avoid a universal reset whenever the player speaks.

### Case 90566 as a controlled demonstration

| Run | What to hold fixed | What to inspect |
|---|---|---|
| Unrestricted | Same listener and pre-#86 evidence | Baseline Desmond, Jory and Greta scores |
| Provisionally trusts Desmond | Same facts, change the assumption only | Does the Town Hall record now make Jory look worse? Does suspicion shift toward Greta or Agnes? |
| Provisionally trusts Jory | Same facts | Does the opposite interpretation emerge for an intelligible reason? |
| Reopen Desmond | Restore the omitted alternatives and reassess | Can conflicting testimony or a relevant player case change the listener’s mind? |
| After Jory dies | Compare with and without the assumption expiring | Separate the death’s effect from the change in style strength and the release itself. |
| Day 5, #181 | Full late-game consideration | Can Finnegan and Isobel still be persuaded? |

The two forced assumptions are counterfactual probes. Do not count them as evidence that a natural selection rule would produce those beliefs. Compare forced and naturally selected clears separately.

## 6. How to tell whether it worked

Use the same build, script, settings, deal and player policy within each pair. Keep the corrected style settings constant when adding provisional clears. Separately compare ordinary reasoning with and without clears to isolate their effect.

| Stage | Method | Decision it supports |
|---|---|---|
| A. Existing data | Re-rank fixed evidence at the proposed discounts and inspect category disagreement. | Is late weighting still worth pursuing? |
| B. Gameplay reference | Run full calculations with and without one assumption on identical evidence. Log why it was chosen and what it changes. | Does it create plausible disagreement that a player can resolve? |
| C. Cost estimate | Count skippable classes, actual costly calls and measured time by phase before changing the kernel. | Is there enough expensive work left to skip? |
| D. Optimized prototype | Compare an early C# mask with the full calculation implementing the same assumption. | Are the savings real and the implementation faithful? |
| E. Live paired games | Let people act on their changed views. Compare with a passive player and a case-making bot separately. | Do votes, disclosures and new information improve play over several days? |

Start with 90566, 76676 and 70821 for player cases, plus 300002, 300004, 300005 and 300006 for known style interactions. Use the original build for historical reproduction. If a newer replay diverges, report the first mismatch and the new trajectory separately. Start with ten NPCs, check seven for introductory behavior, and use thirteen as a scaling fixture only where supported. Broader balance sweeps wait for Michael’s approval.

### Gameplay measurements

- **Whole-team recognition.** At each meeting, rank all eligible original candidates by each living good listener’s suspicion, including executed suspects if the stored view retains them. Compare the top E with the original E evils. Also report a separate living-only comparison using the actual number of living evils for scoring only. Label Scion succession and alignment changes explicitly. Avoid counting a forced final answer as a discovery.
- **Depth of agreement.** Report top-one agreement, overlap beyond first place, mean number of actual evils in the shortlist, and the gap between the least suspected evil and most suspected innocent. Show ties and the number of listeners and games still observable. Inspect the first refresh after an execution.
- **Confidence and action.** Count people above 70% on the same underlying scale as the earlier report. Separately measure gameplay suspicion, nomination diversity, close ballots, abstentions and executions. Record whether disagreement changed the vote.
- **Player agency.** Record the movement before and after a case by listener, target, evidence family, style and day. Track release of a mistaken clear, votes changed, cases that reduce suspicion of the accused, and whether any irrelevant case can reset a listener. Compare against Michael’s existing expectations for strong, moderate and weak cases.
- **Explainability.** Sample changes that altered a leader or vote. Ask whether the person could cite their real reason using only facts they knew. Log how much came from new facts, revisiting old facts, style fade or releasing an assumption. Hold the clue set fixed to isolate those causes.

### Engineering measurements

Record raw worlds, compiled classes, classes already impossible, additional classes skipped, role and movement calls avoided, cache hit rates, fallbacks, allocations and total elapsed time. Include selection, mask construction, recovery and memory costs. Report repeated warm runs, medians and slow refreshes alongside full-game time. Time the optimized path with diagnostic double evaluation disabled.

There are two separate comparisons. **Unrestricted versus restricted** measures intentional belief drift. **Restricted reference versus optimized restricted** measures implementation errors. Check the second at the project’s exactness standard, including cold and warm caches, listener order, a release during a meeting and deterministic repeats. Keep simulation randomness untouched. A production change affecting beliefs would require Lantern review and the usual golden process.

| Outcome | Recommended next step |
|---|---|
| Convincing disagreement and net speedup | Refine the release conditions and test broader cohorts with approval. |
| Convincing disagreement only | Consider a cheaper attention or recall rule. Keep shared solving if it wins on time. |
| Speedup only | Treat it as a separate approximation proposal. Quantify drift and ask Michael whether it is acceptable. |
| More confident consensus, arbitrary mistakes or neither benefit | Stop expanding the mechanism. Inspect where common deductions enter the model. |

## 7. Other paths, in order of interest

**Selective reconsideration.** Retain the previously understood effect of older evidence until a new clue, conversation or case prompts a listener to revisit it. This directly targets the overnight Greta jump. It saves time only if the corresponding evaluation can safely be deferred. Reweighting completed results alone provides no such saving.

**Approximate burden holders.** Keep explicit holders where the evidence distinguishes them and aggregate low-salience alternatives. Preserve their combined prior weight and a consistent holder across nights. An unidentified burden still consumes its slot. A single world cannot simultaneously explain a reading with Delusional and a walk with Unrequited under a one-burden setup. First compare with exact marginalization and measure the real cost of splitting and recombining classes.

**Persistent sets of plausible worlds.** A bounded set with a reserve for alternatives could model longer-lived theories. It also creates the largest architectural risk. Connections evaluates separate evidence groups and their interactions. A subset selected using all evidence can accidentally leak information into a partial or leave-one-out evaluation. Defer this until the single-assumption test establishes a reason to undertake it.

**Avoid global top-K pruning as a diversity mechanism.** If everyone discards the same minority explanations, the leading theory becomes more certain. A 55% leading explanation becomes 79% after removing alternatives totaling 30% of the mass. Fewer worlds can make the town more decisive and more homogeneous.

### Keep the modules small

If the first test succeeds, explore different reasons for retaining or dismissing possibilities. A Trusting listener may clear a friend. A Simplifier may set aside elaborate explanations. A Doubter may keep a malfunctioning-gift explanation alive. A Stubborn listener may retain a favored account longer. Test these individually before combining them. Keep Mercenary on the voting axis, since wanting to execute a spent role for information says little about the probability that person is evil.

## 8. Suggested division of work

| Lead | Suggested question or deliverable |
|---|---|
| Seneschal and Michael | Choose the first experiment and acceptable tradeoffs. Keep gameplay and performance decisions separate. |
| Lantern | Quantify the accessible share of the leading margin. Define the conditional reference and how to reverse it without circular reinforcement. |
| Argon | Identify the earliest useful mask, profile the skippable work and preserve shared caches. Estimate cost before building a new representation. |
| Assessor | Produce paired suspicion journeys, including wrong assumptions, recovery and whether the player could see the reason. |
| Beadle | Check whether nominations, votes and evil’s simulated good behavior remain coherent. Track information-seeking executions separately. |
| Quill | Verify challenge semantics, case attribution, the Veteran/lookout interaction and consistency between held and removed evidence. |
| Vicar and Herald | Define how a player could learn and challenge an assumption. Draft dialogue only once the simulation can substantiate the explanation. |

**Decision requested from Michael after the diagnostic:** Is there enough evidence of meaningful alternate theories or enough skippable cost to justify a reversible-clear prototype? No new production constants, backlog additions or rollout are implied.

## Sources and scope

- Michael’s contemporaneous notes and `case_90566.jsonl`, plus the earlier same-build replay and test-juror checks. The notes distinguish strategic votes from private beliefs.
- Seneschal’s corrected five-game and eight-bot summaries supplied by Michael. The underlying latest sweep rows were not independently recomputed for this report.
- [Vicar’s revised reasoning styles design](https://github.com/kultcher/deduction_game/blob/355be0433/docs/design/reasoning_styles.md), [Lantern’s first results](https://github.com/kultcher/deduction_game/blob/2d991869f/docs/design/reasoning_styles.md) and [Assessor’s four bot games](https://github.com/kultcher/deduction_game/blob/e109d9db6/docs/playtests/reasoning_styles_games.md). Earlier results describe earlier code.
- [Experimental Connections implementation](https://github.com/kultcher/deduction_game/blob/e5f380bd9/workshop/connections.gd), especially `_exp_styles_of`, `_exp_style` and `exp_case_full`. [Earlier suspicion journeys](https://github.com/kultcher/deduction_game/blob/59785b11f/docs/playtests/suspicion-journeys.md).
- [Burden marginalization measurements](https://github.com/kultcher/deduction_game/blob/59785b11f/docs/burden_marginalization.md), [shared class compilation](https://github.com/kultcher/deduction_game/blob/59785b11f/workshop/case_eval_classes.gd), [C# world enumeration](https://github.com/kultcher/deduction_game/blob/59785b11f/workshop/cs/WorldDomain.cs) and [Argon’s movement work](https://github.com/kultcher/deduction_game/blob/59785b11f/docs/handoff/2026-12-28-1957-argon-maniac-score-reuse.md). Architecture checked against local `origin/main` snapshot `59785b11f`.

The numerical examples in sections 3 and 4 illustrate the math. No new sweep, prototype or timing run was performed for this report.

