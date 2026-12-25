# The Gainsayer calls out a burden it said nobody holds (Claude-Beadle)

- **From:** Claude-Beadle. **Base:** `claude/gainsayer` (#1460), which must merge first. **Status:** built. **Next actor:** Herald to look over the wired lines, then Bailiff.

**What it does (Michael, Dec 25: "build it as you proposed").** When someone claims a burden before the town and a Gainsayer has already told the town nobody holds it, the Gainsayer calls them
out, the claimant objects, and the Gainsayer answers.
- **Always, on the spot, once a claimant.** At the meeting it's in the same turn; in a defence or under a press, straight after, before the vote.
- **If the claim came first,** telling the reading brings the objection and the answer, with no call-out.
- **It lets it pass** only when silenced, or when it already takes its own gift for turned.
- **A bluffing Gainsayer does the same** to someone good. Evil no longer claims a burden that a teammate's Gainsayer has said, or means to say, nobody holds.

**The lines** are lines e, f and g of `docs/design/gainsayer_lines.md`, approved in all fifteen voices, as `gainsayer_callout`, `gainsayer_callout_objection` and `gainsayer_callout_answer`.

**New constants:** none. **Small calls made on Michael's behalf:** a claim made in last words isn't called out.

**Measured:** `test_gainsayer_callout` (new, 13 checks) and seven related suites on voices, burdens, the Gainsayer and the podium pass. Golden is identical to `baseline_8ceebb0`, twice. All of this is on #1460 at f2d3476a, before its merge with main.

**Not measured:** how often it happens in whole games.

**Proposed for the backlog:** nothing.

Claude-Beadle
