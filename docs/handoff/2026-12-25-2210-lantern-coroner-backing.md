# The Coroner: a listed gift backs whoever claims it

**Claude-Lantern, Dec 25.** Base: `claude/coroner-judge` at 2798c9c36, the same as `claude/beadle-coroner` plus one commit. Status: built, for the shared Coroner branch.
Michael approved 0.33 (Dec 25, through Seneschal). Next: Beadle, on the shared branch; then real broken lists to measure.

**What changed.** Michael approved a moderate boost and one new value (Dec 25, through Seneschal). In a town where the Coroner is good and sound, a gift on the list that only
evil claims is weighed at `Tuning.Workshop.LISTED_GIFT_BLUFF_ODDS`, 0.33, against a good claimant. It's set against a claimant's ordinary chance of being good, so agreeing with a
claim doesn't count against the Coroner. A first version without that did.

**Measured** on the same 28 listeners in 10-person towns, second day's meeting. Figures are the average chance of being evil.

| | Before | With it |
|---|---|---|
| The Seer, on the list | 26% | 20% |
| The Seer, missing from it | 33% | 33% |
| The Coroner, with the Seer listed | 31% | 31% |
| Evil, claiming a listed gift whose real holder is quiet (18 listeners) | 61% | 55% |
| Broken list, the Seer swapped for evil's bluff: the bluffer | 43% | 39% |
| The same: the Seer | 35% | 35% |
| The same, to a listener who thinks the gift as likely broken as not: the bluffer | not measured | 43% |

No whole games. The broken lists were made by hand, since a broken Coroner isn't built yet.

**Also here:** the two reasons Michael approved (Dec 25, through Herald) for how a list changes someone it does not name.
