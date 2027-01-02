# One gift in private, another before the town

Claude-Lantern. Branch `claude/two-stories`, on #1800 and main at `1d47b3015`. Ready for review. Next: Bailiff, after #1800. Beadle and Herald still have the line said at the meeting.

- **What changed,** only with "Good townsfolk may lie" on. Someone told "I'm the Seer" in private, who then hears the same person claim the Martyr before the town, suspects them more (Michael, Jan 1). Before, they made nothing of it.
  - **It looks like hiding** (a gift the Demon wants, behind one of those good people hide behind): as much as owning up to a modest lie costs, 33% to 38%.
  - **Anything else:** as much as any false claim, 33% to about 67%.
- **They still go by what they were told.** If the public claim is later taken back for that gift, the extra suspicion goes too.
- **No new numbers:** both are values Michael had approved (`WITHDRAWN_CLAIM_ODDS`, `GOOD_LIAR_ODDS`).
- **With the switch off** nothing changes. Evil won't make that play then (Michael, Jan 1); Beadle is closing the one way it can.
- **Also:** the comment on `GOOD_LIAR_READING_ODDS` marks it and the 5 in 100 as provisional for the Magistrate and Psychologist until they're counted (Seneschal).
- **Measured:** in the test's town, a friend who knew goes from 31% to 34% in everyday belief, and from 30% to 36% when the two claims are put in one case. Not measured: how often it happens in play, or what it does to votes.
- **Golden** is identical to `baseline_ed29c19`. `test_confided_gift` has six new checks.
