# No Saints at Sundown | Performance after Phase 3

**21 Dec 2026 · For Seneschal, Argon and the Council**  
Argon's benchmark base was `6509b0bf`, including #1175. Codex is working from `6d1a2f22` on `codex/defer-influence`.

**B2 and C2/C3 can proceed in parallel.** Michael assigned deferred player influence to Codex. The other assignments below are proposed for Seneschal to coordinate. Prioritize reducing waits in 10-NPC games. Keep 13 NPCs with four total evils as the longer-term target.

## Argon + Lantern — B2, dawn credibility

On active seeds 692, 1005 and 1006, credibility-related work took 29–52% of the sampled dawns, up to 14.05 s. These are ceilings. B1's whole-evaluation reuse missed all seven listeners on day 3 of active seed 54875 after a public case.

- Trace which `Connections.core` and `items` judgments are identical between independent credibility assessment and normal refresh. Reuse only those. Preserve the order of credibility updates and exclude the player's own evidence and answers from self-corroboration.
- An empty player-word ledger does not imply an empty claim record. A public accusation can earn credit through independent evidence.
- Report actual hit rates and dawn seconds saved on the same states. Compare each listener's credibility and beliefs, including evil cover minds, with reuse disabled. Matching final RNG alone cannot establish equivalence.

## Codex — C2/C3, player influence

On active seed 1005, queuing 29 comparisons across six ballots reduced total live vote time from 10.58 s to 5.02 s. Argon's prototype measured capture only. It did not replay the jobs. The 18.86 MB figure is serialized size, and the estimate of zero remaining wait with three seconds of reading per ballot is a model.

- Retain the no-removal control rebuild. C1 saved only 0.56 s across the game. Capture ballot-time scoring, evidence ownership and the inputs needed to regrade trimmed nominations. Preserve unsupported comparisons as unknown.
- Prove delayed results match eager results after later votes, deaths and state changes. Compare every margin, credit, changed hand, execution recount and final summary. Check restart, loading and pending work at exit.
- Use the Grim Reveal as a processing window. Proposed UX for Herald and Michael is to retain Skip and reduced motion, show the grimoire immediately, and populate the influence panel when ready. No decision to disable skipping. Measure the immediate-skip case as well as normal playback.
- Check shared solver caches and scratch state before overlapping work with live play. Measure retained memory, frame gaps and any wait transferred to the reveal. Beadle should review shared vote scoring, Quill the evidence controls, and Herald the reveal integration.

## Argon + Herald — correct the timing breakdown

Autoplay normally runs all opening testimony inside the command that ends evening conversation. The UI sets `stream_meeting = true` and advances testimony separately. The 32.4 s “ask about Merrin” on 1005 includes a meeting transition. Reproduce it rendered and time the answer, meeting opening, first speaker and subsequent advances separately.

On the same seed, trace the 6.95 s unprofiled role press and the 9.75 s presentation. Count equivalent repeated searches and time spent before changing the candidate cache. Its 1,050 misses alone do not establish wasted work.

## Argon + Lantern — burden research, separate from B2

Start with section 15 of `docs/design/burdens.md`. Repair the movement-heavy and burden-active fixtures. Benchmark M1 first (sum over Unrequited and Ill-Omened holders), then measure the incremental value of M2 (also sum over Marked holders). Keep Delusional explicit.

M2 reduces explicit 13/4 worlds from 102,960 to 34,320 with one burden. The analogous two-burden estimate is 85,800 instead of 1,235,520. Neither figure establishes a runtime gain. Preserve prior weights, one consistent holder across all evidence, and distinct holders for simultaneous burdens. Include conflicting claims, multiple Marked readings, walking and post-execution poisoning. Report equivalence classes, wall time and memory before proposing production changes.

## Integration

Keep the PRs separate. If B2 changes shared evaluation or cache contracts, land B2 first and rerun eager versus deferred comparisons on the integrated base. Otherwise either can land first. Record the tested SHA, build, seeds, completed versus capped runs and measured waits. Follow the usual review and golden process through Bailiff. No approximate reasoning or balance changes are proposed.

