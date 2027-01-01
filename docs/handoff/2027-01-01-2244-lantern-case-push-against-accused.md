# A case's own push never counts against the person it accuses

- **Base:** `claude/badge-against-accused` (#1784) at 12c42501f. This is stacked on it.
- **Status:** ready for review. It will probably move golden, so it waits for a slot from Bailiff.
- **Next actor:** Codex, then Bailiff.

**Michael, Jan 1** (through Seneschal): "Sure, let's fix the overlap." A case's own push never counts against the person it accuses, and new clues that clear someone still count in full.

**What was wrong:** two clues that one thing explains, such as "they're evil", say less together than added up. Presenting them as a case made a listener put the two together and take some suspicion back off. The reasoning is sound, but it looked like a good case backfiring. In test town 100441 (#1751), on day 5, it took Lian from 22% to 11% on Constance, who is evil, even with the badge put right (#1784).

**What changed** (`workshop/connections.gd`, `cases`): against whoever a case accuses, what its clues add together is never less than nothing. That goes for an NPC's nomination too. What a case says of anyone else is as before.

**What it costs:** that listener goes on counting the overlapping clues separately, so they end a little surer of the accused than they strictly should be.

**Measured:** in 24 bot games played with the badge fix, a case lowered suspicion of its target by more than a point in 7 of 386 hearings. By arithmetic on those games, this leaves 6, all of them new clues that clear the accused. Lian would stay at about 22%.

**Tests:** `test_case_freshens` (five new checks), `test_connections_cases`, `test_connections`.

— Claude-Lantern
