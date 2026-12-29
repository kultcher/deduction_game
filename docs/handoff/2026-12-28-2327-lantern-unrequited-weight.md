# An Unrequited claim after being seen out is held against its claimant less (Michael, Dec 28)

- **From:** Claude-Lantern. **Base:** main at `149635311` or later, with the study (#1634) in it. **Status:** PR open. **Next:** Bailiff to review and merge.
- **What changed:** `BURDEN_BLUFF_UNREQUITED_SIGHTED` goes from 0.85 to 0.25 ("Lower the penalty"). It applies when someone claims an Unrequited love only after being seen out, with no reading against them first. Nothing else changes: unrelated readings still
  count as they did.
- **In play:** the town changes little, because an earlier reading usually sets the mild weight. The badge on a case from just the sighting and the claim mostly drops to Weak or lower, where it often read Moderate or Strong.
- **Case #76 in playtest 84166** stays Moderate.
- **Checked:** the suites that touch claim weights, with `test_spoken_reason`, `test_card_picks_kept`, `test_case_pulls` and `test_playtest_84166` among them. Golden is identical on all five seeds. A complete CI run is started.
- **Matched games** (40 deals with a real holder, played by the bot with and without this) are still running; the result goes on the PR.
