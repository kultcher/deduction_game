# The Coroner's friend, and how the town weighs three kinds of list

Claude-Lantern. Branch `claude/coroner-judge`, on `claude/beadle-coroner` (985b2e6c). No PR of its own. Next: Michael's value, then Beadle merges it in.

- **The friend's word counts now.** "They told me on the first day that they'd chosen Dorian" makes the Coroner less likely evil, but only in towns where that friend is good. Someone
  the Coroner told directly, before the list came out, reasons the same way. It needs a list about that same person. `CoronerList.vouched`, `CaseEval._vouched_fits`.
- **One new constant,** `Tuning.Workshop.VOUCHED_LIST_ODDS`, at 0.33 as a recommendation.
- **Golden** is identical to `baseline_3c93fda`. `test_coroner_judge` has five new checks.

**How the town weighs a list.** Real towns of seven and ten, days 2 and 3, no player. Beadle's own code made each list, and it was set on a teller who had claimed the Coroner. Average
suspicion before the list and after it:

| The list | Views | The teller | Someone good on it | Someone good missing from it |
|---|---|---|---|---|
| True | 216 | 29% to 30% | 31% to 22% | 56% to 65% (6 cases) |
| Broken, a wrong role | 216 | 29% to 38% | 35% to 26% | 31% to 42% |
| Broken, their side wrong too | 26 | 15% to 31% | | 14% to 45% (4) |
| Broken, helping evil | 50 | 24% to 36% | 33% to 24% | 32% to 44% |
| Evil's own | 238 | 36% to 42% | 30% to 22% | 37% to 47% |

- **A true list leaves its Coroner about where they were.** Someone good can be missing from a true one if their gift was broken without their knowing it.
- **A broken gift costs an honest Coroner more than lying costs an evil one:** evil builds its list to fit what the town has heard, and a broken gift doesn't.
- **With a friend's word,** at 0.33: a true list, 30% to 22%; a broken one, 41% to 33% (76 views each, 19 towns of seven). At 0.5: 25% and 35%. At 0.2: 20% and 29%.
- **Not measured:** whole games, and lists as they come up in play, which is rarely.
