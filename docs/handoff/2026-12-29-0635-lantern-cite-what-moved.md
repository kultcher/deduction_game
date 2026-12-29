# People can say what moved them most, and nothing that didn't

- **From:** Claude-Lantern. **Base:** `main` at `fb99c1252`, branch `claude/cite-what-moved`. **Status:** draft PR #1654. Golden moves and isn't re-baselined yet.
- **Next:** Seneschal has the figures. Then Codex, a golden slot from Bailiff after Quill's Veteran PR, and a complete run.
- **Decisions:** Michael, Dec 28, through Seneschal: "Build and measure". Michael, Dec 29: go ahead if silence can be avoided, but be careful of "them citing a reason that really didn't move them", with "some kind of minimum impact, and do
  \"pick the top available reasons above the impact min\"".

## What changed

- **What they can draw on.** Attention limits how many cards someone gives reasons from, and still does. For each suspect they can now also draw on the clues about that suspect that weighed most, up to as many again (`ReasonAttribution._citable`,
  `_within`).
- **What counts as a reason.** Each reason is worth how much less they'd suspect the person without the clue it rests on most, and the biggest comes first (`_that_moved_them`). One worth less than about five points of suspicion isn't given. That's the
  bar murder-scene traces already had (`REASON_MIN_ITEM_CONTRIB`), so there's no new constant.
- **Somebody claiming the listener's own gift** counts for all they've said under it at once. Taken one card at a time, the claim and each reading seem to do nothing, because the others still show the same lie.
- **When nothing clears the bar,** they say "the reports considered together point toward them", an existing line. It can now be said before the town in that case, citing only cards the town has (`case_against` in `sim/mind_nomination.gd`,
  Beadle's file). Where one clue really did it, the existing step that picks the words (`sim/spoken_reason.gd`) names it instead.

What people attend to isn't touched, and beliefs aren't changed directly.

## Measured

People's reasons worked out twice from the same belief, nobody playing: 12 seven-person and 8 ten-person towns (Days 2 to 4) where the runs finished, 71 minds, 167 suspicions.

- **Reasons that hardly moved the speaker:** 66 of 259 before, 0 of 209 after. 28 of those 66 had moved them the other way.
- **They lead with the reason that moved them most:** 129 of 143 before, 135 of 135 after.
- **Only the general line is left:** 14 before, 22 after, out of 167.
- **Able to say something to the town at that moment:** 112 of 145 living suspects before, 116 after. Nobody lost their words. Most of the rest are holding back a reading they haven't told.
- **69657:** Finnegan leads with Lian's reading, which had moved them by far the most. In the replay Isobel then nominates Greta first, also citing it.
- **90566, Day 4:** every line spoken at that meeting up to Greta's hanging vote is the same, word for word. Agnes, Finnegan and Isobel are left with the general line as their reason, and the words given are what really did it: Jory saw Greta go in
  and never come out.
- **16 matched games, the bot playing:** 2 the same in every figure, 9 differing only in reasons or suspicion, 5 played differently. Good won 11 both ways.
- **Speed:** working out reasons takes about 2.5 times as long (typically 75 ms from 48 with seven people, 750 from 240 with ten, 5 s at worst from 2.6), as each clue is tried in turn. Whole games that played the same took 11% longer.

## Corrections to what I said earlier

- "Finnegan had nothing to say" (90566) was measured without the general line, which was already there. They would have had that.
- "Nobody can give Jory's word as a reason" was half right. It can't be picked as a reason, but the step that chooses the words can say it, and did, for Finnegan and Isobel. So the accepted backlog item is smaller than it looked: mainly a Burden
  somebody claimed, and "they were killed for saying so".

## Small calls

- The bar is the traces' one, not a new one.
- The general line is made sayable only for people who'd otherwise have given a reason that fell short. People who had no reason before are left as they were.

## Proposed for the backlog

None new.

Claude-Lantern
