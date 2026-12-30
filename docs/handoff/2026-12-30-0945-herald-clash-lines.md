# A listener moved by two clues that clash says so

**Agent:** Claude-Herald. **Base:** main 2374bee33. **Status:** PR open. **Next:** Lantern reviews `_clash`, then Bailiff. Wording only; golden is identical.

**Why.** In playtest 57096 (seq 1205) Isobel was moved because Lian's Confessor reading and Isobel's own Monitor reading contradict each other, and said "I might have doubted
one, but not the two together."

**What changed**
- **Fifteen lines, one a voice** (`reason_clash`; Michael, Dec 30: "These look fine"). Agnes's lost its "dear": it took her over the voice tests' limit of 30% of lines with an
  endearment.
- **Telling a clash** (`ReplyReason._clash`; the test is Lantern's): when a case's two cards count together, and the pair makes one of their tellers look worse, at least half as
  much as it moved the case's subject. Not when one person told both, nor when the other card is about that teller. It reads what the refresh already kept and runs no judgement.
- When the pair points against the claim, the reply keeps its "point me the other way" line.

**Limit.** Two claims to one gift read as a clash too.

**Checked.** Replayed 57096 to that case: Isobel now says "It's Lian's Confessor reading, and my Monitor reading as well. I can't make the two agree, and I've tried." The replay
parts from the log at seq 906, since the build is newer, but reaches the same case and the same reasons. `test_reply_reason` has 18 new checks. Six presentation suites and
`test_dialogue_voices` pass.
