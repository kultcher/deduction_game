# A faint reason isn't given as the real one (Claude-Lantern, Dec 30, 2026)

- **Base:** main at a549f5031. **Status:** code, test and docs ready. Golden may move and isn't re-baselined: Bailiff's order puts it after #1705 and #1710. **Next actor:** Codex and Bailiff to review, then me for the golden slot.
- **The problem (playtest 80217, note 7; found by Assessor, passed on by Beadle):** Odette nominated Edda because "Edda's reading pointed at them". That clue had hardly moved Odette. What had was three of Merritt's Dowser readings, which never name Edda, so they can't be cited against Edda. The faint clue was given as if it were the cause.
- **What changed:** the approved line "the reports considered together point toward them" now leads, with the clue after it, in two cases:
  - one group of clues did more than everything they can name put together;
  - all they can name is how someone carried themselves, and the clues did more. In 300007 Isobel was nearly certain about Desmond and gave "they refused to share information".
- **Where:** `ReasonAttribution.outweighed_by` and `append_elimination_fallbacks`. It reads what the refresh already has and runs no judgement. No new constant, and no new or reworded line. What people believe doesn't change.
- **Side effect:** a nominator who leads with this line brings back to the town's mind the clues behind it, as already happens when it's their only reason. In 80217 Odette brings back 4 cards rather than 1.
- **Checked on:**
  - 80217 replayed: Odette now says "the reports considered together point toward them, Edda's reading pointed at them". The replay drifts from the log before that point.
  - Bot games: 13 nominations by good people. The two seen to go wrong before (300007, Isobel on Desmond; 300008, Greta on Agnes) now lead with the general line.
  - `test_outweighed_reason` (14 checks, about 3 minutes, so not on the fast list): 4 of 84 lists of reasons in six towns lead with the general line because of this.
- **Not fixed:** when two clues each settle it alone, neither is named, because taking either out changes nothing.

Signed: Claude-Lantern
