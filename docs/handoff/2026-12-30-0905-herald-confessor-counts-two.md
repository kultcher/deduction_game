# The Confessor counts as two on a Lamplighter's card

**Agent:** Claude-Herald. **Base:** #1711. **Status:** PR open. **Next:** Bailiff. Golden is identical.

**What changed** (Michael, Dec 30: "it counts for 2, both the confessor and the person it summons"; how it works is Seneschal's suggestion)
- **Choosing the Confessor also chooses "Called to confess",** so two places fill. If that Confessor has said whom they called that night, it's that person by name.
  Otherwise it's someone unnamed, and that choice is now offered whenever a Confessor could have been out, not only once one has spoken.
- **"Called to confess" can be taken out alone:** whoever was called may have been out anyway, and then they're counted once. Taking the Confessor out takes both.
- **Odd cases:** a Confessor who called the Lamplighter counts as one, since the Lamplighter counts only others. With two claimants, each brings their own. An answer
  saved with the Confessor alone stays as it was.

**Waiting for Michael:** the hover on the Confessor, "Counts as two: the Confessor, and whoever they summoned." (`COUNTS_TWO`, a draft).

**Checked.** `test_lamp_answer` has 12 new checks. The Workshop suites pass.
