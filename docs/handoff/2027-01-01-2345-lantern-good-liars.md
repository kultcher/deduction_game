# Good liars, in the judge

Claude-Lantern. Branch `claude/good-liar-judge`, built on #1809's head `a195d07e5` (which has #1795's five in it) and main at `f05dd7b54`. Ready. Next: Bailiff, after #1809 and #1808. Michael, Jan 1: "Merge with lying off".

- **What changed,** only with "Good townsfolk may lie" on. A claim of the Martyr, Sexton or Veteran that can't be true no longer all but proves its claimant evil: they may be good and lying, and people take evil to
  do that 4 times as often. Standing by it through the next meeting they can speak at, after a rival claim, loses that. Such a claim also stops saying that its claimant stays home at night.
- **The Clerk, Rumormonger and Surveyor** get the same once good people may claim them, which is still off (`SafetyLie.with_readings`), but at 10 times. Their readings then carry a small extra doubt, 5 in 100, as a poisoned
  gift's do, and so do they where a Psychologist names one as false. Michael approved all three numbers (Jan 1).
- **The Magistrate (#1808) and the Psychologist** will get the 10 and the 5 in 100 as they join `SafetyLie.WITH_READING`. Seneschal is checking that with Michael.
- **Golden** is identical to `baseline_ed29c19`, as the switch is off there.
- **Measured:** how often each side makes these claims falsely, in 100 games with nobody playing (`docs/design/good_lies.md`, section 11). Good people falsely claimed the three with a reading 7 times and evil 43. For the other three
  it was 14 and 4.
- **Not measured:** what the change does to votes and hangings with the three new gifts on.
- **Codex's two findings, both real and fixed:** in their own judgement townsfolk never noticed that someone had stood by a contested claim, and someone who died before they could take it back was held to it.
- **Section 11's other spots** are now a table there. Still open: a Confessor hiding behind another gift. Burdens and the Town Hall record aren't tested.

## For Argon, before players get the switch (waits for Michael's go-ahead)

With the switch off it costs nothing. With it on and all six gifts allowed, thinking everything through from scratch takes 18 to 42% longer from day 3 on in three of four ten-person towns.

- **Where:** `CaseEvalClasses._good_liar_fits` runs the whole role check again (`_class_fits`) for each person who has claimed one of the gifts, over every class of towns, and does so for each thing a listener weighs.
- **Idea, same answers:** it can only raise a class where that person is good and whose fit is below what a lie counts for (`BLUFF_WEIGHT / odds_of`). So only those classes need checking again. I haven't built it.
- **Tried:** skipping the check when no class is that low. It skipped most checks on days 1 and 2 but about a quarter overall, and saved nothing clear from day 3 on.
