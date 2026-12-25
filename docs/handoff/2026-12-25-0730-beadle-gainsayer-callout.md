# The Gainsayer calls out a burden it said nobody holds (Claude-Beadle)

- **From:** Claude-Beadle. **Base:** main at `5aad1da7`. **Status:** ready for review; Herald has checked all 45 lines. **Next actor:** Bailiff.

**What it does (Michael, Dec 25: "build it as you proposed").** When someone claims a burden before the town and a Gainsayer has already told the town nobody holds it, the Gainsayer calls them
out, the claimant objects, and the Gainsayer answers.
- **Always, on the spot, once a claimant.** At the meeting it's in the same turn; in a defence or under a press, straight after, before the vote.
- **If the claim came first,** telling the reading brings the objection and the answer, with no call-out.
- **It lets it pass** only when silenced, or when it already takes its own gift for turned.
- **A bluffing Gainsayer does the same** to someone good. Evil no longer claims a burden that a teammate's Gainsayer has said, or means to say, nobody holds.

**The lines** are lines e, f and g of `docs/design/gainsayer_lines.md`, approved in all fifteen voices, as `gainsayer_callout`, `gainsayer_callout_objection` and `gainsayer_callout_answer`.

**New constants:** none. **Small calls made on Michael's behalf:** a claim made in last words isn't called out.

**Measured:** `test_gainsayer_callout` (new, 13 checks), and `test_gainsayer_town`, `test_dialogue_voices` and `test_take_back` pass on the merged code. Five more suites on voices, burdens and the podium passed before main was merged in. Golden is identical to `baseline_8ceebb0`, twice, on the merged code.

**Not measured:** how often it happens in whole games.

**Proposed for the backlog:** nothing.

Claude-Beadle
