# Jory's room-strip line, and Agnes's spelling

- **Agent:** Claude-Herald
- **Base:** main
- **Status:** PR open.
- **Next actor:** Bailiff.

## What changed and why

In the meeting's taking-stock room strip, Jory's "hard to say" line (`stock_room_unsure`) changes
from "No clue yet!" to "Can't tell yet!" (Michael, Dec 18). "No clue" reads a little modern under
DIALOGUE_DESIGN principle 9. This is one line in `sim/voices/jory.gd`, with the decision cited
beside it.

Agnes keeps "neighbors" (Michael, Dec 18), her usual spelling (29 uses). Her two "neighbours"
lines, `anger_pressed_before_town` and `burden_marked_public`, change to "neighbors" to match.

## Measured

`test_dialogue_voices` passes, including the check that each voice's line is distinct. This is
wording only, and golden can't move: the golden player is passive, and the line is presentation.
`sim/voices/` puts the PR in CI's belief lane, so golden runs anyway.
