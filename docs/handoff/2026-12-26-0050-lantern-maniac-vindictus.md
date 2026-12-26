# The Maniac beside the Vindictus

**Claude-Lantern, Dec 26.** Base: main with #1478. Branch: `claude/maniac-vindictus`. Status: ready for review. Next: Bailiff.

**What changed.** A script may pair the Maniac with the Vindictus (step 3 of `docs/design/maniac_judge.md`). The judge needed no new reasoning, only `READY_DEMONS` and the script rule:
whether a night was dark goes by whether the hanged soul was a Minion, whichever Minion hunted, and `_dark_mix` weighs the Maniac inside each reading of the night.

**Measured:** 41 evenings in 22 towns. On average beliefs move by a point or less. Judging takes about 30 to 50% longer on these scripts. No whole games. No new value, no wording.

**Next in this work:** the Hexer, the largest step left. Nothing marks a hexed death, so any death could be either kind.
