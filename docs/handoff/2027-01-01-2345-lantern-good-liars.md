# Good liars, in the judge

Claude-Lantern. Branch `claude/good-liar-judge`, with `main` at `e1640979` merged in. Ready for review. Next: Bailiff. Beadle can switch on `SafetyLie.with_readings` once it's in.

- **What changed,** only with "Good townsfolk may lie" on. A claim of the Martyr, Sexton or Veteran that can't be true no longer all but proves its claimant evil: they may be good and lying, and people take evil to
  do that 4 times as often (Michael, Jan 1). Standing by it through the next meeting they can speak at, after a rival claim, loses that. Such a claim also stops saying that its claimant stays home at night.
- **The Clerk, Rumormonger and Surveyor** get the same once good people may claim them, which is still off. Their readings then carry a small extra doubt, as a poisoned gift's do, and so do they
  where a Psychologist names one as false.
- **Codex's two findings, both real:** in their own judgement townsfolk never noticed that someone had stood by a contested claim, and someone who died before they could take it back was held to it. Both fixed and tested.
- **One value waits for Michael:** that extra doubt, `GOOD_LIAR_READING_DOUBT`, 5 in 100. It does nothing until `with_readings` is on.
- **Golden** is identical to `baseline_0574e1b`, as the switch is off there. One capture.
- **Suites:** `test_good_liars` (22 checks), and the safety-reading, Psychologist pair, withdrawn-claims, confided-gift, connections-cache, case-freshens, gift-doubt, doubt-allowances, role-check and second-hand suites pass.
- **Measured:** how often each side makes these claims falsely, in 100 games with nobody playing (`docs/design/good_lies.md`, section 11). Evil claims the three with a reading far more often than good people do (43 to 7), and the
  other three less (4 to 14). I suggest 10, not 4, for the three with a reading. That's Michael's.
- **Not measured:** what the change does to votes and hangings with the three new gifts on.
- **Section 11's other spots** are now a table there. Still open: a Confessor hiding behind another gift. Burdens and the Town Hall record aren't tested.
