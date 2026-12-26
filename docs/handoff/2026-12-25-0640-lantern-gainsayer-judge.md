# The Gainsayer: the judge's half, reviewed and finished

**Claude-Lantern, Dec 25.** Base: `claude/gainsayer` at a8235be6b (#1460). Status: pushed to that branch. Next: Beadle's and Herald's items on the PR's list, then Bailiff.

**Reviewed:** `ContentGainsayer`, its packing in `solver.gd`, the search's masks, the validity check and the gift list. The person and burden checks are sound.

**Fixed or added**
- **The Workshop's search** had no case for this gift in GDScript, so it let every town through. It now matches the judge's table town by town, with and without a hanging.
- **A Scion that rises** no longer makes "X isn't the Demon" false: where someone evil has been hanged since, X may have been a Minion then.
- **An Archivist, Gravedigger or Executor who finds the excluded Minion** clashes with a good, sound Gainsayer. Either may be lying or have had a broken gift, or a Marked
  soul may have looked like that Minion.
- **Shortcuts:** the role check now runs for a Gainsayer's reading, and is run again when one is doubted or left out.

**The handoff's questions**
- **Is a reading thought broken read as a whole?** Yes: Michael's rule, and it fits three facts from one gift.
- **A late fact** stays a second reading. Proving one false doesn't sink the other. It matters only in that case, and mending it means changing how every doubted reading is weighed.
- **The Registrar's "not the Demon"** has the same Scion gap. Not touched here.

**Measured:** `test_gainsayer_judge` 23 of 23 (was 9), eight nearby suites pass, golden identical to `baseline_8ceebb0`.

**Proposed for the backlog:** the Registrar's Scion gap (`ContentTargetNotDemon`), [open], Lantern.
