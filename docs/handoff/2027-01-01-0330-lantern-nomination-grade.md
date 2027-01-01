# An NPC's nomination is graded on what was cited

- **Base:** main at c14b78b01.
- **Status:** ready for review. Golden doesn't move.
- **Next actor:** Codex, then Bailiff.

**Why** (Michael, Dec 31, through Seneschal): "what the player knows should never directly affect NPC-to-NPC interactions." Beadle found that how much a nomination sways people was graded from the player's board.

**What changed:** `game/case_lift.gd`. Cited cards the board doesn't hold are taken from the nominator (`beyond_board`: their last look at things, and what they've been told), lent to the grade as extra receipts, and removed again. Nothing reaches the player. A card nobody can place is still left out, as before.
`normalize_card` passes such a receipt through, and the canvas's view doesn't take it for somebody's profile.

**Measured:**
- **How often:** in four ten-person bot games, 1 nomination in 13 cited a card the player lacked (a Dowser's reading, told privately).
- **Golden:** two captures identical, and identical to `baseline_3b0d6ea` in all five seeds.
- **Suites:** the new `test_nomination_grade`, `test_influence_cases`, `test_nomination_case`, `test_nomination_card`.

**Left as it is:** the grade still uses the Test juror, who hears the town's public record and the player's earlier public cases. The town has heard those too.

— Claude-Lantern
