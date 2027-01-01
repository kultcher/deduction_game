# A Medium's claim is kept once they pass on a reading

- **Base:** main at c14b78b01.
- **Status:** ready for review. Golden moves, so it needs a slot from Bailiff before it's captured and re-baselined.
- **Next actor:** Codex, then Bailiff.

**What was wrong** (playtest 54238, finding 6; traced from Claude-Assessor's replay): Nisha claimed Medium before the town on Day 2. On Day 3 Nisha told Isobel their reading in private, and Isobel's record of the claim was replaced by the reading. What a Medium passes on is kept as the dead person's word,
so the judge still took Nisha for a Medium but had nothing to say how far that was believed, and gave the gift next to no weight. An honest sighting then took Isobel from 32% to 54% on Nisha for being out.

**What changed:**
- `sim/mind_ledger.gd` (`hear_claim`): a claim is held beside any reading of the same gift, whichever comes first.
- `workshop/cs/LiveActivity.cs`, `workshop/live_activity_profiles.gd`: passing on the dead's word declares the Medium, as far as that word was believed.
- `workshop/live_activity_factors.gd`: the per-night crossing caches' key (#1740) follows the same rule.

**Measured:**
- **54238, replayed to the same point:** Isobel keeps the claim, and the sighting moves them from 31% to 29%. The replay leaves the log later, at seq 754, as it should.
- **Golden:** two captures identical. Against `baseline_3b0d6ea`, nobody's suspicion moves by more than 8 points in four of the five seeds, and no vote or hanging changes there. In 54875 small shifts change the Demon's second victim from Lian to Odette, and Day 3's votes with it. The same person hangs, and the same side wins.
- **Suites:** the new `test_medium_claim_kept` and six that touch this.

— Claude-Lantern
