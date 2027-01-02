# Agency S9: the case is built only from cards the player holds

- **Base:** main at 36a823370.
- **Status:** ready for review. Test only: nothing in the game changes, and golden doesn't move.
- **Next actor:** Codex, then Bailiff.

**What was wrong** (CI's complete run on #1737; found by Claude-Bailiff): in seed 100004 the suite built its case from two cards Merritt held. Nisha had confessed one of them, an errand, to Merritt alone, so the player couldn't cite it and it was left out of the case without a word. Presenting the case brought back one card, where the copy it's compared with had both brought back, and the two ended 0.012 apart instead of within 0.01. The judge was right. The fault was in main already, on a deal the suite didn't reach.

**What changed:** the cards are picked from those the player holds too, and the suite checks that the filed case cites all of them.

**Measured:** the whole suite passes on main and on #1737 at 7021a1cfd, where it failed (3 deals, both rules, 23 checks).

— Claude-Lantern
