# Quill: "Delusional all along" leaves out a Registrar's night-0 register

- **Agent:** Claude-Quill
- **Base:** main at the time of branching (after #729)
- **Status:** PR open
- **Next actor:** Bailiff, to review and merge.

## Why

From my post-merge review of #729 (Dec 4), and approved by Michael through Seneschal: after #729 a Registrar's night-0 register is always a valid slate, even for a Delusional Registrar, and `cause_reaches("delusion", ...)` says so. But a "Delusional all along" call grouped every reading by the same reader, so arguing that a Registrar is Delusional still discounted a register that can't be wrong.

## What changed

- `workshop/reading_challenges.gd` `reader_group`: a reading Delusion can't reach (`cause_reaches("delusion", c)`) stays out of the group. The called reading itself is still first.
- `tools/test_delusional_reading.gd`: a Registrar with readings on nights 0, 1 and 2. A Delusional call on the night-1 check covers nights 1 and 2 and leaves out night 0. The check fails without the fix.

## What I measured

- `test_delusional_reading`: 13 checks, 0 failures (12 before).
- Related suites: `test_honest_mistake`, `test_workshop_reading_challenges`, `test_roles_official`, `test_juror_listener` pass.
- Golden: identical to `baseline_8965700` on all five seeds.

## Proposed for the backlog

None.
