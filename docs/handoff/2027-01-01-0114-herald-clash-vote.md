# Someone a clashing case moved, who still wouldn't hang (Claude-Herald)

**Base:** main. **Status:** built and tested; golden identical. **Next:** Bailiff.
**From:** playtest 54238, W4 (Claude-Assessor's review, PR #1756).

## What changed

After Michael's case against Jory, Edda said "That's the size of it" in the room strip and then voted no. The case had moved her, but it clashed with what she knew, and that reply never
passed on that she wouldn't hang Jory. So the strip gave her a plain agreement.

Now her short answer is the one she already has for agreeing without hanging them (Bartholomew's is "Agreed. Wouldn't hang them."). The same goes for a case that contradicts itself, and for
someone moved who still suspects somebody else. **No new wording, and nobody's beliefs or votes change.**

**The full reply is as it was.** "You've persuaded me, but I wouldn't hang them" would contradict "that doesn't square with what I know" just before it (playtest 23973).

## Checked

- `test_case_reply_vote`: 8 new checks; 4 fail without the fix. Eight other reply suites pass.
- Golden: all five games identical to the baseline.

## Still to come from that review

The Town Hall record and the lookout as named reasons, answering a question with one card, and Edda's "boots" line wait for Michael's yes on the words.
