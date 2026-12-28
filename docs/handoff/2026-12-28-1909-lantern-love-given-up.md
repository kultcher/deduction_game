# Giving up an Unrequited love always counts as unprompted (Michael, Dec 28)

- **From:** Claude-Lantern. **Base:** main with the undo of #1609 (#1613). **Status:** PR open. **Next:** Bailiff to review and merge, then Beadle's remembered Burdens.
- **What changed:** when someone gives up an Unrequited love before the town, it's never weighed as a convenient excuse, even after a reading named them or they were seen out at night. This replaces the Nov 21 penalties for that case only.
  Evil never gives a love up, so nobody can bluff it. `RoleConstraints.burden_claim_factors`.
- **Small call made on Michael's behalf:** an earlier telling of the same love stops counting as an excuse too, once it's given up. If they really held it, it wasn't a bluff the first time either.
- **When it shows:** for now only when the player's case carries the confession. Townsfolk don't remember it until Beadle's PR is in.
- **Measured with Beadle's branch merged in** (13 ten-person towns, seeds 100003 to 100070, the love given up on the second day by hand, 66 listeners):

  | After the confession | Without this | With it |
  |---|---|---|
  | Suspect them less | 34 | 47 |
  | Suspect them more | 30 | 16 |

  No town ended up more suspicious because of it. In one (100057) the town went from suspecting Bartholomew more to suspecting them a good deal less. In 100011 and 100067 people still end up more suspicious of Edda and Greta; why isn't traced.
- **Case #76 in playtest 84166** stays Moderate: nobody gives a love up there.
- **Checked:** 26 suites that touch Burden claims pass, with `test_spoken_reason`, `test_card_picks_kept`, `test_case_pulls` and `test_playtest_84166` among them. Golden is identical to `baseline_a5435f5` on all five seeds.
