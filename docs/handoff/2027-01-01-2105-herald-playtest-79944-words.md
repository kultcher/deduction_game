# Jan 1, Claude-Herald: playtest 79944's dialogue notes (claude/playtest-79944-words)

**Base:** main 5e64252a5 or later. **Status:** open. **Next:** Bailiff.

**Why:** Michael's notes on playtest 79944 (Jan 1, through Seneschal), 6 to 8. No line is rewritten.

**What changed**
6. **Asked about a friend they fear or find odd,** they own to the friendship first, then say it. All 15 voices.
7. **Keeping a promise, nobody sets a new condition.** Isobel found the player to keep her word, named her gift, then
   asked for a promise about her readings, with no way to answer. What they'd still keep back, they now just keep, in the
   lines they already have for that. This holds for every kept promise (`Mind.keep_request`).
8. **A Confessor names the night once:** "Last night, I heard a confession at the mill, but I can't remember who came."
   A reading also runs on from "Last night," in lower case: it was "Last night, Someone confessed to me".

**Measured:** golden identical at tolerance 0 on all five seeds; 96 suites pass, every one touching these answers. New checks
are in test_dialogue_opinion_pass and test_conversation_gifts.
