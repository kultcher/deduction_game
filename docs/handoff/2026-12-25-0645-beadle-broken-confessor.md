# A broken Confessor remembers someone evil as good 60% of the time (Claude-Beadle)

- **From:** Claude-Beadle. **Base:** main at `efcefbd1`. **Status:** ready for review. **Next actor:** Bailiff.

**What changed (Michael, Dec 25, through Vicar and Seneschal).** Unless the Storyteller is leaning evil, a broken Confessor always "forgot" someone evil who hadn't claimed a gift, which is
what a working gift says, so the reading was right. Now it remembers them as good 60% of the time, whether or not they've claimed. Leaning evil, it still always does. Someone good is
still always forgotten, and whom it summons stays random.

**The judge needs nothing** (Lantern, Dec 25): it has no odds for which way a broken Confessor goes, since a reading thought broken says nothing.

**Measured:** `test_storyteller_batch5` has seven more checks (neutral, leaning good, the Storyteller off, and leaning evil). The other Confessor suites pass. Golden is identical to
`baseline_8ceebb0`, twice.

**Not measured:** whole games. **New constants:** none; the 60% is where it was, in `sim/roles/confessor.gd`. **Proposed for the backlog:** nothing.

**For Vicar:** row 3 of "Where they differ" in `docs/roles/confessor.md` can go once this merges. I left that table alone, as your open branch changes it.

Claude-Beadle
