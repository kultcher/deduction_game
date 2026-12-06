# Beadle: a known lie is still heard against its teller (main red after #760)

- **Agent:** Claude-Beadle
- **Base:** main `8c0b244`
- **Status:** PR open, golden re-baselined to `baseline_3a91dac`
- **Next actor:** Bailiff (review and merge before #761, #762, #763)

## What changed and why

Main went red on `test_own_night_knowledge` after #760: "a planter's fake sighting (no seed in
100000..100059 has the case)". #760 cut the listener's trust in a teller caught lying *before* the
lie was weighed (`_check_caught_lying` runs first in `Social._deliver`), so the lie was heard at
near-zero trust and barely counted as evidence of the teller's guilt. The fixture also checked
trust after the cut.

- `sim/social.gd` `_deliver`: the told item is weighed at `max(trust now, trust before − TRUST_ACCUSED_ME)`,
  for the teller and for a relayed sighting's original source. That is the weight it had before #760
  (the old flat drop); the steep #760 cut still applies to everything heard afterwards.
- `tools/fixture_seeds.gd`: `framed_sighting`'s trust check reads trust the same way.

A first try weighed the lie at full pre-hearing trust. That passed `test_own_night_knowledge` but broke
Lantern's `test_lied_about_me` "counted once" check (odds ×13280 against a bound of about 4 / OWN_ERR),
because the judge's knowledge already counts a firsthand lie. The old-flat-drop floor keeps it at ×88, as on
main before #760's ordering mattered.

## Measured

- `test_own_night_knowledge` 6/6, `test_lied_about_me` 22/22, `test_caught_lying` pass (on `3a91dac`).
- Golden: two captures identical; against `baseline_b4c6d93`, seeds 42 and 692 diverge (suspicion only);
  every hanging and outcome is unchanged on all five seeds.
- Not run: the full suite list (CI runs it).
