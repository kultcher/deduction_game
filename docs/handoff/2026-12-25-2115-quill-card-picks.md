# Card choices: right picks make a case land harder

**Claude-Quill, Dec 25.** Base: main 74c6cb199. Branch `claude/card-choices`. Status: PR open, on hold for Michael's answer on the cost of a wrong pick.

**Why:** Michael gave the go on Dec 25 to the rules settled on Dec 24. What the player picks on a card changed nothing until now.

**What changed**
- `game/card_picks.gd`: when a case is put to the town, its picks are scored against the truth, and a good score pushes everyone who heard it a little further the
  way the case argues. The rules, the small calls and what it can't judge are in `docs/design/card_choices.md`.
- The push is kept on each NPC as `case_merit` and added where the player's own words are (`Connections.words_push`). It runs last in `GamePresentation.hear_town`,
  after every reply.
- Three constants in `Tuning.CardPicks`: the top push 0.5, the score that earns it 1.0, and how far a pick has to help the claim, 1.5 times.

**Wrong picks (Michael, Dec 25):** a blank answer is free, and a wrong pick can weaken the case. As built, it costs as much as a right one gains, but can only undo what the case
did to each listener (`CardPicks.heard`, `Tuning.CardPicks.MISS_SHARE`). **That cost waits for his approval.** Several Lying calls on one person now count once.

**Measured** on 199 cases in 21 towns of ten at day 3, nobody playing. The tables, the options for the cost and the draft wording are in the design note.

**Golden is identical.** 17 related suites pass, `test_card_picks` (new) among them. It takes 27 seconds, so it isn't on the fast list.

**The stand-in review** found a way the truth showed, now fixed: revising a case dropped the old version's push in the middle of the town's answers. Also fixed: a case
revised to a new claim kept the old claim's score; the same cards filed anew were scored again; one fact on several cards counted several times; someone freed from
the curse was judged as if never turned. `test_card_picks` covers each. Michael accepts that the push may show in what people do next.

**For Argon, the cost:** the player waits 2.2 to 3.2 seconds at the end of hearing a case with picks on it (playtest 84166's day 3 and 4 boards, on this container). It was
3.6 to 5.4 before `ProfileJudge.judge` got `hearing_only`, which skips two judgements this doesn't use and gives the same worlds bit for bit. What's left is about half
`SourceDoubt.derive` and the rest one `CaseEval` over every card on the board. Then each listener is brought up to date three times, about half a second in all; the count is
the same for every score on purpose, so that the wait gives nothing away. Running it behind the game would need a solver whose caches aren't shared with the case board.

**Next, as their own PRs:** the reveal line for votes the picks changed (mine, once Michael has chosen the wording), and the tooltips, filing note and manual text (Herald's).
