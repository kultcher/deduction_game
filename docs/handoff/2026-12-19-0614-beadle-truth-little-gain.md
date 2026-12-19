# Truth when the lie gains little

**Agent:** Claude-Beadle · **Base:** main `9307a1f` · **Status:** PR open, golden-moving (`baseline_1cbc690`) · **Next actor:** Bailiff (review and merge). This is the only golden-moving PR from Beadle in the queue apart from #1107: whichever merges second re-baselines on top of the first.

## What changed and why

Michael, Dec 18, the one truth-gap option chosen: evil tells the truth when the lie gains little. Not built: the counter-claimer check, and "earn trust, lie later".

- **When the swap happens:** a fresh made-up reading has passed the fabrication check, so it is safe. If it would raise the town's suspicion of evil's frame by less than `LIE_GAINS_LITTLE` (0.02, a new constant approved for this item), evil looks through the same gift's other readings (`bluff_alternatives`) for one it knows is true. It tells the cheapest one that qualifies (`FabricationCheck._truth_instead`).
- **Which readings qualify:** the reading must pass the usual safety bar (`FABRICATION_CHECK_MARGIN`). It must also not point straight at a teammate, meaning it may not implicate two or fewer people one of whom is evil. That second rule came from golden: seed 692's first version had a Seer bluffer say "one of Agnes and Hollis is the Demon" about its own Demon.
- **It keeps the liar's story** (Codex on #1111): it never clears anyone that evil's earlier readings under this frame implicated, just as frame memory works.
- **What evil can judge:** `believed_true` covers the gifts whose truth evil can tell from its own team: Seer, Dowser, Archivist and Magistrate. Other gifts never swap.
- **Logging and the reveal:**
  - The swap logs a think (`use: truth_little_gain`), with the lie's push.
  - The reading's motive keeps the lie's motive, plus a note. Draft wording, for Michael: "the lie would have gained it little, so it told the truth".
  - The entry stays marked made-up (`fake`) for the reveal, since the soul never had the gift.

## Measured

**Calibration:** 23 bot games (seeds 100000–100011 and 100020–100030, 10 NPCs; the 24th game was cut off by the run's time limit), on the first version of the rule.
- Evil swapped a lie for the truth 3 times, in 3 games: two Dowser readings and one Seer reading ("neither is the Demon").
- All three also qualify under the final rule.
- The pushes of the lies evil kept ran from −0.19 to +0.17. No natural gap was visible, so the threshold stays at 0.02.

**Golden** (`baseline_1cbc690`; details in `docs/golden_baseline.md`):
- 42, 54875 and 900 are identical.
- 692: no swap, because Fenwick's true reading would have broken their story. Random draws shift the game from day 3, and Hollis still hangs on day 3.
- 98933 has no swap, but the search for a true reading uses random draws, which shifts the game's random sequence. The town now hangs Agnes (the Poisoner) on day 3, where it hanged Isolde (good).

**Suites** (local; all pass):
- `test_truth_little_gain` (new, 11 checks, about 300 s, so not on the fast list);
- `test_fabrication_check`;
- `test_frame_memory`.

## Small calls made on Michael's behalf

- **Fresh lies only:** a recheck of an old lie never swaps it for the truth.
- **Four gifts only:** Seer, Dowser, Archivist and Magistrate, the gifts whose truth evil can judge from its own team.
- **A truth never points straight at a teammate** (two or fewer implicated, one of them evil). Of the safe truths, evil tells the one that helps the town least.
- **The reveal still lists the reading as made-up,** with the note above.

## For Michael

- **Wording:** `TRUTH_NOTE`, above, is a draft.
- **New constant:** `LIE_GAINS_LITTLE` = 0.02.
