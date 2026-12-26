# Card picks: a wrong pick always costs something

**Claude-Quill, Dec 26.** Branch `claude/card-picks-cap`, from `main` at 202333c9 or later. Status: PR open. Next: Bailiff.

**Why:** Michael, Dec 26, on Bailiff's recommendation. Everything the picks do for one person was added up and then capped at one full push. So with two cases that had earned the
full bonus, a third case's wrong pick changed nothing.

**What changed** (`CardPicks.held_push`): the bonuses are capped at one full push first, and then the costs come off, by one full push at most. Each case's cost is still limited to the
ground that case won with that listener.

**As before:** within one case, right and wrong picks are set against each other before anything is capped. So a case with more than a full push's worth of right picks can still hide a
wrong one of its own.

**Docs:** `card_choices.md` records the blank-case workaround as left open on Seneschal's call, and a second small gap from the review of #1496: a revision that drops a wrong pick another
case still tells.

**Checked:** `test_card_picks_kept` (68 checks), `test_card_picks`, `test_picks_reveal`. Golden is identical to `baseline_c227cc2`, though nobody picks anything in those games.
