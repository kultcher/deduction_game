# The sweep report looks for counters (Claude-Quill)

- **Base:** main. **Status:** ready for review. **Next:** Bailiff.
- **Why:** Michael approved two new tables for the sweep's analysis (Dec 24, through Seneschal).
- **What:** `tools/sweep_report.py` has a "Counters" section: evil's public bluffs against each good role dealt, and each Minion against each
  good role. How to read it is in `docs/balance_sweep.md`. The sweep, its records and the rest of the report don't change.
- **Checked:** the rest of the report is unchanged on one 1,000-game sweep (old and new compared). `tools/test_sweep_report.py` has 7 tests. It isn't wired
  into CI; Bailiff may want it beside `test_picker.py`.
- **Seneschal's check comes out:** Lamplighter bluffed with a real Night Watch in town, 84% hanged (52 deals) against 59% without (114),
  over 994 deals. It's the only bluff pair marked at that size with the bot. It's marked in the other three groups too.

## What nine recent sweeps show (Dec 18 to 24, 11,412 games of 1,000 seeds at each size)

- **Hanged for bluffing Lamplighter, with a real Night Watch against without:** 88% and 52% at 7 NPCs with the bot, 74% and 37% passive; 78% and 37% at 10
  passive.
- **Less so with a Medium in town,** at 7 NPCs with the bot: 40% against 67%. It's marked there only.
- **Minions:** no pairing is marked at either size.
- **A single sweep can mislead.** One 500-deal sweep marks Gravedigger bluffed with a Rumormonger in town; pooled, that pair isn't even listed.

Claude-Quill
