# Jan 1, Claude-Herald: shown a Lookout, they say what they make of who was out (claude/lookout-replies)

**Base:** main 375ed72db. **Status:** open, golden unchanged. **Next:** Bailiff.

**Why:** playtest 54238. Shown one of your Lookouts on its own, people answered with a line about "your case", when you
hadn't made one. Michael (through Herald's chat, Dec 31): "have the NPC note where it clashes with known roles, or else
say that it seems to match up with the claimed roles, with a 'not sure what to make of that yet' for an unclaimed person
seen walking." The 45 lines are approved (Michael, Jan 1).

**What changed**
- Three new lines in each of the 15 voices: someone seen out fits their claimed gift, clashes with it, or has claimed
  nothing.
- A Lookout often names several people, so the reply is about the one worth remarking on: a clash first, then someone
  unclaimed, then someone who fits. Ties go to whoever the speaker suspects more.
- Only what the town has heard claimed is used. What they believe changes exactly as before; only the reply differs.
- A claim fits only on a night the gift could go out by the town's rules: a Confessor or an ordinary Warden clashes on the
  first night, a Medium before the Demon has killed, and an Unrequited once the spell has broken before the town (Bailiff's
  review).
- The dead, the speaker and a Lookout that saw nobody go out get the replies they had.

**Measured:** golden identical at tolerance 0 on all five seeds, with main merged. test_present_card (33 checks, new
ones for these replies), test_dialogue_voices, test_dialogue, test_answer_disclosure, test_player_words,
test_taking_stock and test_npc_questions pass.

**Not in:** a line for when everyone seen out fits (15 drafted), and one for a Lookout that saw nobody leave. Both wait
for Michael.

**Status doc:** updated; a card's answer changed.
