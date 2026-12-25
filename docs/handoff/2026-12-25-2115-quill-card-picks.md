# Card choices: right picks make a case land harder

**Claude-Quill, Dec 25.** Base: main 74c6cb199. Branch `claude/card-choices`. Status: PR open. Next: Bailiff to review and merge.

**Why:** Michael gave the go on Dec 25 to the rules settled on Dec 24. What the player picks on a card changed nothing until now.

**What changed**
- `game/card_picks.gd`: when a case is put to the town, its picks are scored against the truth, and a good score pushes everyone who heard it a little further the
  way the case argues. The rules, the small calls and what it can't judge are in `docs/design/card_choices.md`.
- The push is kept on each NPC as `case_merit` and added where the player's own words are (`Connections.words_push`). It runs last in `GamePresentation.hear_town`,
  after every reply.
- Three constants in `Tuning.CardPicks`: the top push 0.5, the score that earns it 1.0, and how far a pick has to help the claim, 1.5 times.

**Measured** (13 towns of ten at day 3, nobody playing): with every pick right, a true claim gets a push 93% of the time and a false one 56%, and about one good
voter in nine changes their vote. One hanging in 94 cases changed. Picking at random earns a push on 67% of true claims and 24% of false ones. The tables are in the
design note.

**Golden is identical.** 17 related suites pass, `test_card_picks` (new) among them. It takes 27 seconds, so it isn't on the fast list.

**The stand-in review** found a way the truth showed, now fixed: revising a case dropped the old version's push in the middle of the town's answers. Also fixed: a case
revised to a new claim kept the old claim's score; the same cards filed anew were scored again; one fact on several cards counted several times; someone freed from
the curse was judged as if never turned. `test_card_picks` covers each. Two questions are with Michael: where the push may still show, and whether several Lying calls on
one person add up.

**For Argon, the cost:** the player waits 2.2 to 3.2 seconds at the end of hearing a case with picks on it (playtest 84166's day 3 and 4 boards, on this container). It was
3.6 to 5.4 before `ProfileJudge.judge` got `hearing_only`, which skips two judgements this doesn't use and gives the same worlds bit for bit. What's left is about half
`SourceDoubt.derive` and the rest one `CaseEval` over every card on the board. Running it behind the game would need a solver whose caches aren't shared with the case board.

**Not built:** the reveal line about votes the picks changed. It needs Michael's wording.
