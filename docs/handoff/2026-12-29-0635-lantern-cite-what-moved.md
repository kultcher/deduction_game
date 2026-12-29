# People can say what moved them most, and nothing that didn't

- **From:** Claude-Lantern. **Base:** `main` at `fb99c1252`, branch `claude/cite-what-moved`. **Status:** PR #1654, re-baselined as `baseline_d8b9830` with main at `5035e3dcb` merged in.
- **Next:** Codex and a complete run, then Bailiff merges. Michael approved it with the slowdown and the exception below (Dec 29).
- **Decisions:** Michael, Dec 28, through Seneschal: "Build and measure". Michael, Dec 29: go ahead if silence can be avoided, but be careful of "them citing a reason that really didn't move them", with "some kind of minimum impact, and do
  \"pick the top available reasons above the impact min\"".

## What changed

- **What they can draw on.** Attention limits how many cards someone gives reasons from, and still does. For each suspect they can now also draw on the clues about that suspect that weighed most, up to as many again (`ReasonAttribution._citable`,
  `_within`).
- **What counts as a reason.** Each reason is worth how much less they'd suspect the person without the clue it rests on most, and the biggest comes first (`_that_moved_them`). One worth less than about five points of suspicion isn't given. That's the
  bar murder-scene traces already had (`REASON_MIN_ITEM_CONTRIB`), so there's no new constant. One exception: a clue that did at least half of a suspicion can
  be given however little that is (the share a reply names its cause by, `REPLY_MAIN_CAUSE`; Michael, Dec 23). CI found that a Seer's own reading, the only thing behind a faint suspicion, was going unsaid (`test_defence_repeats`).
- **Somebody claiming the listener's own gift** counts for all they've said under it at once. Taken one card at a time, the claim and each reading seem to do nothing, because the others still show the same lie.
- **When nothing clears the bar,** they say "the reports considered together point toward them", an existing line. It can now be said before the town in that case, citing only cards the town has (`case_against` in `sim/mind_nomination.gd`,
  Beadle's file). Where one clue really did it, the existing step that picks the words (`sim/spoken_reason.gd`) names it instead.

What people attend to isn't touched, and beliefs aren't changed directly.

## Measured

People's reasons worked out twice from the same belief, nobody playing: 161 suspicions, in seven-person towns (8 on Day 2, 3 on Day 4) and ten-person ones (5 on Day 3, 3 on Day 4). Counted on the final version, with main at `3d217f7e7`.

- **Reasons that hardly moved the speaker:** 59 of 224 before, none of 182 after. 22 of the 59 had moved them the other way.
- **Their first reason was one of those:** 24 of 134 before, none after. The first is now always the one that moved them most (115 of 134 before).
- **Only the general line is left:** 12 of 161 before, 22 after.
- **No reason at all:** 15 before, 14 after, all mild suspicions that had none already. Nobody lost their words.
- **Able to say something to the town at that moment** (counted on an earlier build of this change, 145 living suspects): 112 before, 116 after. Most of the rest are holding back a reading they haven't told.
- **69657:** Finnegan leads with Lian's reading, which had moved them by far the most. In the replay Isobel then nominates Greta first, also citing it.
- **90566, Day 4:** every line spoken at that meeting up to Greta's hanging vote is the same, word for word. Agnes, Finnegan and Isobel are left with the general line as their reason, and the words given are what really did it: Jory saw Greta go in
  and never come out.
- **16 matched games, the bot playing:** 2 the same in every figure, 9 differing only in reasons or suspicion, 5 played differently. Good won 11 both ways.
- **Speed:** working out reasons takes longer, as each clue is tried in turn: typically 75 ms from 48 with seven people and 750 from 240 with ten, 5 s at worst from 2.6. Six whole games that played the same took 10% longer in all (from nothing to 23%), a few seconds a game, on a quiet machine. About half of that is leaving out one clue at a time, a seventh of a second each at worst; most of the rest is weighing the longer list of clues they can draw on. Argon may want
  to look at it.

## Corrections to what I said earlier

- "Finnegan had nothing to say" (90566) was measured without the general line, which was already there. They would have had that.
- "Nobody can give Jory's word as a reason" was half right. It can't be picked as a reason, but the step that chooses the words can say it, and did, for Finnegan and Isobel. So the accepted backlog item is smaller than it looked: mainly a Burden
  somebody claimed, and "they were killed for saying so".

## Two faults the suites caught

- A reason built from two cards together was being weighed by either card. It keeps the weight it was found by (`test_joint_reasons`).
- Someone holding a private reading that contradicts the suspect stopped leading with it, so they'd no longer have brought it out. Their own reading leads again (`test_meeting_reasons`, Howell's Gravedigger).

## A test corrected on the way

`test_agency_s2_days_today` failed once #1666 and this were together: under the older rules, a case moved people more on day 3 than on day 1 (seed 100105). Only Fenwick moved, and the case had nothing new for them. They had already put its cards together, and hearing it made them set aside a clue in Lian's favour. Main does the same, twice as strongly, but skipped that day for another reason. The check now leaves out anyone who had already put the cards together, as the suite's other late-day checks do, and still fails if it finds no later day to measure. It passes on main and here.

## Small calls

- The bar is the traces' one, not a new one.
- The general line is made sayable only for people who'd otherwise have given a reason that fell short. People who had no reason before are left as they were.

## Proposed for the backlog

None new.

Claude-Lantern
