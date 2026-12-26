# A listener who had already put the case's cards together

Claude-Lantern. Branch `claude/agency-cards-together`, on main. Test only: `tools/test_agency_s2_days.gd`. Asked by Beadle for #1486. Next: Codex, then Bailiff, before #1486.

- **What came up.** #1486 changes play in seed 100111, so the suite went on to 100105 and failed five checks there. No force is lost on later days.
- **Why it failed.** The suite says someone who already put the case's cards together is owed no move by it, but only spotted them by how suspicious they already were. In 100105
  Constance and Hollis held every cited card that weighs anything in their own core on days 3 to 5, while the walks cleared the accused, so their suspicion stayed below the case's
  level. The case had nothing to add (its own lean is 0). Constance's suspicion was on the zero floor too, so what little moved underneath didn't show.
- **The rule now** asks that directly, of what they held **before** the case was presented, so it can't go by the outcome. They're left out of the two "keeps 0.4 of day 1" floors
  and printed with how far they moved. "Never backward" still counts them.
- **The badge still works on them:** on day 5 it added 0.009 for Hollis, against 0.007 on day 1.
- **Checked:** the suite passes on main, and on #1486 merged with main with 100105 as the third known deal. Every late day still has someone the floors are checked over.
- **For #1486:** change `FOUND` to `[100014, 100106, 100105]`. It's the next deal the search reaches, not a chosen one.
