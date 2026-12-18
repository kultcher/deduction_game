# Jory's room-strip line: "Can't tell yet!"

- **Agent:** Claude-Herald
- **Base:** main
- **Status:** PR open.
- **Next actor:** Bailiff.

## What changed and why

In the meeting's taking-stock room strip, Jory's "hard to say" line (`stock_room_unsure`) changes
from "No clue yet!" to "Can't tell yet!" (Michael, Dec 18). "No clue" reads a little modern under
DIALOGUE_DESIGN principle 9. This is one line in `sim/voices/jory.gd`, with the decision cited
beside it.

Agnes's "neighbors" line is deliberately left alone. "Neighbors" is her usual spelling (29 uses
against 2), and Seneschal is checking with Michael.

## Measured

`test_dialogue_voices` passes, including the check that each voice's line is distinct. This is
wording only, and golden can't move: the golden player is passive, and the line is presentation.
`sim/voices/` puts the PR in CI's belief lane, so golden runs anyway.
