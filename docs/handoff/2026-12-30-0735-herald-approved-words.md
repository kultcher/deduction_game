# Two approved wording sets from playtest 97629

**Agent:** Claude-Herald. **Base:** main with #1699. **Status:** PR open. **Next:** Bailiff. Golden is identical: neither line comes up in its games.

**What changed** (Michael, Dec 29: "Approve both sets", through Seneschal)
- **A Lookout that saw only whoever was killed that night** gets its own reply in each of the fifteen voices (`question_reply_killed`), when it's shown as the
  answer to their question. It needs the one person seen to have been killed by the Demon on that same night. Any other such answer keeps the short reply.
- **A claimed Burden is called a claim.** "It's Constance's burden I can't get past" took her word for it. It's now "Constance's claim to be Unrequited",
  or "Constance's false claim to be Unrequited" when the speaker thinks it's false. Claimed gifts get "false" the same way.
- **When a speaker thinks a claim is false** (`DialoguePresentations.thinks_false`, wording only; the rule is Lantern's and Beadle's): the claimant says they
  have the speaker's own gift; they claim any Burden and the speaker holds the town's only one (Seneschal, Dec 30); or the speaker's last judgement has them more likely evil than not. Evil answers as its good self.

**Limit:** a good person lying about their gift for safety gets the plain form from anyone who thinks they're good.

**Checked.** `test_present_card` (15 checks) and `test_reply_reason` (87) cover both. `test_dialogue_voices`, `test_npc_questions` and nine presentation
suites pass.
