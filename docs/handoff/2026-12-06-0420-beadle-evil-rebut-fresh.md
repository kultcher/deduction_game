# Beadle: evil truly seen out can call the sighting a lie

- **Agent:** Claude-Beadle
- **Base:** main `585cff2`
- **Status:** PR open, golden re-baselined to `baseline_4410824`
- **Next actor:** Bailiff (review and merge)

## What changed and why

Michael (Dec 6, via Seneschal) approved closing the rebuttal gap left by part 3 (#761). An evil
NPC that was out on a night and had already said "home" for it would rebut a true sighting; one
that had given no account of that night would not, and left the accusation to its defences.

- `MindMeeting.says_home(w, v, nd, decide_now)`: for evil that was out with no account and no
  claimed walking duty covering the night, `_queue_rebuttals` now has it decide on the spot with the
  existing lie-or-stonewall decision (`Tuning.Dialogue.LIE_BOLD_CONF_SLOPE` / `LIE_BOLD_PRIVACY_SLOPE`,
  confidence against privacy; no new weights, nothing for how damaging the sighting is or how
  trusted the sighter is, as Michael asked). The choice is stored as `fresh_cover:<night>` and stands
  for that night.
- On a lie it rebuts as any victim does (sure, the same lines), its home alibi becomes its account
  of that night, the night joins `lied_nights`, and the lie is logged with its reason ("seen out
  truly, it calls the sighting a lie to hide it").
- Gossip (`Social._pick_item`) calls `says_home` without `decide_now`, so private talk never takes
  the decision; it follows the account once one exists.

## Measured

- Suites: `test_lied_rebuttal` (18), `test_caught_lying`, `test_lied_gossip`, `test_lied_nominate`,
  `test_lied_about_me`, `test_own_night_knowledge`, `test_meeting_flow`, `test_evil_play`: all pass.
  A bold evil NPC calls the sighting a lie 196 times in 200; a guarded one 2 in 200.
- Rebuttals don't swamp meetings, 16 passive 10-NPC games (seeds 7001–7016), main vs this branch:
  rebuttals 16 → 28 (1.0 → 1.75 a game, 10 of them evil's fresh lies), never more than 2 in one
  meeting on either; nominations 171 → 164; good wins 8 → 9.
- Golden: two captures identical; against `baseline_26135ee`, 42 and 54875 identical, 98933 swaps
  the order of the same two hangings, 692 and 900 keep their hangings and outcomes.

## Follow-up (Dec 6): after #766 merged

Merged main `8cc457c` (Lantern's #766) and re-baselined to `baseline_503a0aa` (replacing the branch-only `baseline_4410824`): two captures identical, the same seeds move as before (98933, 692, 900), outcomes unchanged. `test_connections_core`'s `_wrong_sighting` check now compares the whole seed with and without the wrong sighting; the deal's draws shifted the fixture to seed 100002, where the framed subject's own sighting also seeds "movement" (Lantern OK'd, and suggested the whole-seed comparison).
