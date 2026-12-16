# Phase D · Sexton and withheld readings

**Base** · main `b040abd` on `codex/phase-d-asks`.

**Status** · Ready for review. **Next actor** · CI and Codex, Beadle for the coverage review, then Bailiff.

## What changed and why

F6 groups these two users of #1016. Both stay in their original CI lists.

- Sexton uses a forced bluff on a validated seven-person script. Setup and a declined roll cannot spend the toll. A fresh deal resolves two actual nights without playing intervening days. A missing first roll or any second roll fails immediately. The test keeps the lie record, no suppression, alibi and public timing checks. For #741 it checks the private weighted candidate list on both days, replacing 40 attempts to pick the item.
- Withheld asks uses eight isolated deals and production actions. A conversation tests the private ask, boundaries and pair guard. The private answer checks the one-third probability when closed, audience, distrust, deflection, bluff delivery and eventual disclosure. The meeting tests both eligibility floors, exact chance, speaker ordering and a second eligible pair. They cover the Unrequited refusal, player Call on, volunteering and relay after death. The #588 sighting must reach a fresh bystander with the right source.
- D1 for #627. Removing the morning approach changed draw order. The old test recorded 104 then 106 refusals per 160 deals. The new test checks the willingness calculation and outcome directly. It should remain green when only unrelated draws move.
- Follow-ups to #1013 and #1016 name the #913 sample shift and the three hook entry points. Overlap now prints a diagnostic and a test checks the first expectation survives.

## Measured

- Godot 4.7.2 .NET on Linux. Five clean local runs each. Sexton 22 checks, median 8.19 s, slowest 8.55 s. Withheld 41 checks, median 9.21 s, slowest 10.69 s. These include startup under concurrent load. The old withheld CI weight is 212.2 s. No comparable local before series or Sexton weight, so no speedup ratio claimed.
- Withheld also passed in reverse order after 17 extra world draws per deal. Decision draw 30/30, seeding 1,540/1,540.
- Temporary faults in a separate copy failed as intended. Disabled pair and press caps, changed answer probability to 0.6, skipped public sighting delivery, removed the spent-toll guard and bypassed the gossip timing gate. The gossip fault alone failed day two.
- The only sim change is a comment. No local golden recapture for this PR. CI runs golden because of the path. No baseline update.
- Remaining risk is a future deal rule changing initial knowledge or gift eligibility. Fixture checks fail explicitly. These scenarios exercise specific choices and consequences, not the population frequency of those situations.

## Review follow-up · #1020 and merged #1013

Michael's Dec 13 decision applies to all three suites in this PR. The #1013 follow-up is included here. Each scenario uses `FixtureSeeds.search_deal` with at most 12 opening deals. The predicates inspect cast, private readings and prior knowledge. No action result can trigger another search. The Sexton needs a Demon bluffing an absent Sexton. Withheld asks checks the private Clerk reading, an untold Seer bluff for the bluffer and a narrow Archivist reading for the Unrequited case. Seeding uses a private Clerk with four fresh listeners for trust, exclusions, retry and relay privacy.

Only the statistical sample uses fixed seeds. The 16 deals from 9500 through 9515 include every eligible pair without replacement. The test documents expected rates, requires nonempty buckets with both outcomes and checks the Hoeffding margin. Scenario rolls do not enter those counters. The totals stayed at 52/143 plain, 27/48 boosted and 42/102 relayed. Moving the repeated gate checks out of that sample accounts for the lower assertion count.

Five clean concurrent Linux runs per suite (median / slowest seconds). Sexton 24 checks, 8.26 / 12.51. Withheld 41 checks, 11.53 / 15.11. Seeding 1,250 checks, 13.58 / 15.90. Load varied during probes. CI lanes unchanged.

- Starting 11 deals later passed all three. This exposed a valid empty gossip pool before disclosure. Day two now accepts no draw only when the picker returns null. Day three still needs the toll in the weighted options.
- A deliberately impossible cast failed at a shortened two-deal cap. Temporary faults in trust equality, ordinary relay stripping, private willingness and early gossip each triggered failures.
- Only tests and this handoff changed in the follow-up. No golden recapture. Next actor is CI and Codex, then Bailiff.
