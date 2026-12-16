# Phase D · Scoped decision draws (H1 and H2)

**Base** · main `9eabff1` on `codex/scoped-decision-rolls`. Independent of #1013.

**Status** · Ready for review. No baseline change.

**Next actor** · CI and Codex, Lantern and Beadle for review, then Bailiff for merge. Land this before the withheld-asks and Sexton scenario conversions.

## What changed and why

The old static `Mind.forced_decisions` skipped a draw and could affect later worlds in the same process. Both users now install a one-action expectation on their own world. The game still consumes its normal draw, compares it to the real threshold and writes the usual decision log. A changed outcome can change later control flow. RNG alignment holds when the calls match.

The meeting test checks the nominee and side and rejects rolls for an indifferent speaker or prior accuser. The fake Sexton test controls only the bluffing Demon's first night and leaves the following nights alone. The RFC appendix inventories the other streams. No Storyteller, daily mood or keyed roll changes.

## Measured

- Linux Godot 4.7.2 .NET. All passed, with 28 checks in `test_decision_draw`, 27 in `test_meeting_m2c` and 13 in `test_sexton_fake_toll` (100000).
- Temporary seed 900 probe returned all 91 original decision draws after deal. The capture matched byte for byte with and without the callback and with tracing off. The two traced runs had 1,590 events each. Only wall-clock `data.elapsed_ms` varied.
- Ran #1013's seeding suite on this branch as an integration check. All 1,540 checks passed in 17.2 s. Its code remains in the separate PR.
- Two parallel captures matched each other and `baseline_c1ff768` at `--tol 0` across all five seeds (1,200 records).
