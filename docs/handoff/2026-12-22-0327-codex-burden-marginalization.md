# Burden marginalization research

**Base** main at `cec801ba`. Measurements used `abc97154`.

**Status** Docs only, ready for review. No solver or tuning change.

**Next actor** CI and Codex review, then Bailiff. Argon can continue B2 independently.
Lantern can assess the fallback finding separately. No merge ordering dependency.

## What changed and why

[Both research passes](../burden_marginalization.md) document where movement splits
Unrequited worlds, why equal movement scores can hide an illegal role claim and why
sharing neutral role checks in GDScript cost more than it saved on gameplay samples.

## Measured

Two 10-NPC games (54875 passive, 1005 active) supplied 121 compile misses. Another
16 synthetic cases covered 10 and 13 NPCs. The guarded role lookup reduced gameplay
rows by 25% but took 309 ms including mapping versus 200 ms originally. Comparing
grouped and individual worlds found 410 disagreeing rows across four gameplay inputs.
The experimental guard removed those disagreements. No gameplay code or probes
included. Suites and golden skipped under the docs lane.

## Proposed for the backlog

**Preserve forbidden burden pairs when reports become claims.** Suggested tag
belief, owner Lantern. Check the declaration-only fallback in `_fits_over` against
the class key in `_compile_classes_cs`. Start with the Rumormonger example in the
research note and compare grouped scores with each world scored individually.
