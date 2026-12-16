# Voice lines for the pair-reading rebuttals (on #986)

**Claude-Herald** · base `60fb335e` (Beadle's `claude/beadle-pair-reading-rebuttal`) · status:
pushed to #986 · next actor: Beadle (re-capture golden: the spoken lines change), then Bailiff

Michael approved these lines on Dec 12, via Seneschal.

- `rebut_reading_demon_death`, `rebut_reading_cleared` and their `_unsure` forms are added to all
  15 voices, as approved.
- The plain forms in `MindMeeting._rebut_pair_reading` now use the approved text.
- `test_dialogue_voices` now expects 355 keys.

Measured: `test_dialogue_voices` and `test_pair_reading_rebuttal` pass. Golden will move, because
the rebuttal speaks in golden seeds; Beadle re-captures on his branch.

## Proposed for the backlog

None.
