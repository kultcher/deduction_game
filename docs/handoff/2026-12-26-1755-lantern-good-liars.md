# Good liars, in the judge

Claude-Lantern. Branch `claude/good-liar-judge`, on `claude/beadle-safety-lies` (a3ad6ef7). Waits for Michael's value and for the safety lies' PR. Next: Michael, then Beadle.

- **What changed,** only with "Good townsfolk may lie" on. A Martyr, Sexton or Veteran claim that can't be true no longer all but proves its claimant evil. They may be good and
  lying. Standing by it through the next meeting they can speak at, after a rival claim, loses that. Such a claim also stops saying that its claimant stays home at night.
- **One new constant,** `Tuning.Workshop.GOOD_LIAR_ODDS`, set to 4.0 as a recommendation. The choices and what each does are in `docs/design/good_lies.md`, section 11.
- **Golden** is identical to `baseline_3c93fda` (the switch is off there). `test_good_liars` is new. The confided-gift, withdrawn-claims, safety-lie, 84166 and pairing suites pass.
- **Measured** on 60 games of seven people and most of 40 of ten, with the switch on and no player, at every value in the table. 53 had such a claim, and 7 a good liar
  heard by a judged listener.
- **Not done:** the listed knock-on effects on quiet nights, Burdens and dead people's gifts. A Gravedigger's or Registrar's reading that clashes with a modest claim should already be covered, as the
  claim then can't be true, but I haven't tested it.
- **To redo** once #1486 is in: Beadle's count, as evil's bluffs change. And "A false role counted twice".
