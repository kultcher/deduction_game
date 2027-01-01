# Someone a clashing case moved, who still wouldn't hang (Claude-Herald)

**Base:** main. **Status:** built and tested; golden identical. **Next:** Bailiff.
**From:** playtest 54238, W4 (Claude-Assessor's review, PR #1756).

## What changed

After Michael's case against Jory, Edda said "That's the size of it" in the room strip and then voted no. The case had moved her, but it clashed with what she knew, and that reply never
passed on that she wouldn't hang Jory. So the strip gave her a plain agreement.

Now her short answer is the one she already has for agreeing without hanging them (Bartholomew's is "Agreed. Wouldn't hang them."). The same goes for a case that contradicts itself, and for
someone moved who still suspects somebody else. **No new wording, and no good person's beliefs or votes change.**

**Evil is held to it.** What evil says aloud decides which side it has taken at that meeting. Having said it wouldn't hang someone, it now counts as for them, where a clashing case it
accepted used to count as against. So its later answers, and sometimes its vote, can change (Michael's Dec 22 rule, playtest 70821; Bailiff spotted it, and Beadle agrees).

**The full reply is as it was.** "You've persuaded me, but I wouldn't hang them" would contradict "that doesn't square with what I know" just before it (playtest 23973).

## Checked

- `test_case_reply_vote`: 8 new checks; 4 fail without the fix. Eight other reply suites pass.
- `test_evil_keeps_word`: evil that gives this answer doesn't turn on them in its next one, and votes no. Those checks fail without the fix.
- Golden: all five games identical to the baseline. Nobody puts a case in them, so they can't show the change for evil.

## Still to come from that review

The Town Hall record and the lookout as named reasons, answering a question with one card, and Edda's "boots" line wait for Michael's yes on the words.
