# A Medium's claim is kept once they pass on a reading

- **Base:** main at c14b78b01.
- **Status:** reviewed by Codex and Bailiff, re-baselined, complete run started.
- **Next actor:** Bailiff.

**What was wrong** (playtest 54238, finding 6; traced from Claude-Assessor's replay): Nisha claimed Medium before the town on Day 2. On Day 3 Nisha told Isobel their reading in private, and Isobel's record of the claim was replaced by the reading. What a Medium passes on is kept as the dead person's word,
so the judge still took Nisha for a Medium but had nothing to say how far that was believed, and gave the gift next to no weight. An honest sighting then took Isobel from 32% to 54% on Nisha for being out.

**What changed:**
- `sim/mind_ledger.gd` (`hear_claim`): a claim is held beside any reading of the same gift, whichever comes first.
- `workshop/cs/LiveActivity.cs`, `workshop/live_activity_profiles.gd`: passing on the dead's word declares the Medium to someone who never heard the claim, as far as that word was believed.
  Someone who did hear it goes by how far they believed the claim. The first version took the more believed of the two, and CI's `test_relay_bluff_games` caught it: in seed 100004 the Demon's relays made
  their half-believed Medium bluff fully believed, and cleared them a little.
- `workshop/live_activity_factors.gd`: the per-night crossing caches' key (#1740) follows the same rule.

**Measured:**
- **54238, replayed to the same point:** Isobel keeps the claim, and the sighting moves them from 31% to 35%: they only partly believe the claim, so being out still counts a little. The replay leaves the log later, at seq 754, as it should.
- **Golden:** re-baselined as `baseline_c8805d6`, on main at 591b1dc7, from two identical captures. 900 is identical, and in 42 and 692 suspicion moves by up to 1.3 points with every word, vote and death the same. In 98933 one failing nomination gets 3 votes, not 2. In 54875 the same person hangs on Day 2, then the Demon kills Odette where it killed Lian, and Day 3's nominations go with it; nobody hangs that day in either.
- **Suites:** the new `test_medium_claim_kept` and the suites that touch this, `test_relay_bluff_games` among them.

— Claude-Lantern
