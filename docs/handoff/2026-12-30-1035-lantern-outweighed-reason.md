# A faint reason isn't given as the real one (Claude-Lantern, Dec 30, 2026)

- **Base:** main at d19fdf86e. **Status:** approved, and waiting for its golden slot. **Next actor:** Bailiff for the slot, then me to re-baseline.
- **The problem (playtest 80217, note 7; found by Assessor, passed on by Beadle):** Odette nominated Edda because "Edda's reading pointed at them". That clue did about a sixth of Odette's suspicion. What had done it was three of Merritt's Dowser readings, which never name Edda, so they can't be cited against Edda. The faint clue was given as if it were the cause.
- **What changed:** the approved line "the reports considered together point toward them" now leads, with the clue after it, when the best thing they can name did less than a fifth of their suspicion, and either:
  - one group of clues they can't name did more than everything they can; or
  - all they can name is how someone carried themselves.
- **Approved by Michael (Dec 30, through Seneschal):** a clue that did less than a fifth of someone's suspicion isn't given as the main reason. `Tuning.Workshop.REASON_FAINT_SHARE`, 0.2. The three wrong reasons found did 17%, 10% and 2% of the suspicion. The good ones a first version pushed aside did 23% or more.
- **It can shift what others believe.** The clues behind a stated reason come back to the town's mind and become the nominator's case, so a different leading reason brings back different clues. That's how reasons already worked. What the speaker believes doesn't change.
- **Where:** `ReasonAttribution.outweighed_by` and `append_elimination_fallbacks`. It runs no judgement, and no line is new or reworded.
- **Checked on:**
  - 80217 replayed: Odette leads with the general line and then the clue. The replay drifts from the log before that point.
  - Bot games: 300007 (Isobel on Desmond, who had said "they refused to share information" when nearly certain) and 300008 (Greta on Agnes) are fixed too.
  - Golden, against `baseline_4976bce`: only seed 900 changes. Isobel gives the general line first in one accusation, and suspicion moves by up to 8 points. Every vote and hanging is the same.
  - `test_outweighed_reason`: 16 checks, about 5 minutes, so not on the fast list.
- **Tried and dropped:** leading with the general line whenever something unnamed did more. It replaced "Their Archivist report doesn't fit the facts as I know them" with the general line in seed 42, and changed a hanging in 54875.
- **Not fixed:** when two clues each settle it alone, neither is named, because taking either out changes nothing.

Signed: Claude-Lantern
