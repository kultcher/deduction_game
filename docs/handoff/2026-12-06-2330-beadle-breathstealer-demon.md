# Beadle: the Breathstealer Demon onto main, and the Changeling made ready

- **Agent:** Claude-Beadle (sim side), with Claude-Lantern (judge files) and Claude-Quill (one challenge check)
- **Base:** main `144004a` (#801), merged in
- **Status:** PR open
- **Next actor:** Bailiff (review and merge), Lantern (judge threads)

## What changed and why

Michael's go (Dec 6, via Seneschal) to bring the Breathstealer Demon prototype onto main. The base is his playtest commit `768c361`, with #734 (evil frames the visit night; a mark dies even after the Demon's hanging) and #737 (judge side) on top. It's merged from `3263be7`, so the history stays unchanged. #734 can be closed into this PR.

- **The Breathstealer is now an experimental Demon.** Each night it walks to someone's home. That person is silenced the next day (from dawn, as Michael asked, to judge by feel) and dies the night after.
  - It isn't dealt in normal games; it's available only through the script editor.
  - It leaves the Minion list, which takes the old Minion Breathstealer, the 60%/82% good-win outlier in Quill's sweeps, out of the deal pool.
- **The Changeling is promoted to ready** (Michael, Dec 6). The Default script's ready Minions were Breathstealer, Poisoner, Revenant and Scion. Without the Breathstealer only three were left, and scripts expect four. Michael picked the Changeling for the fourth slot, so it is now dealt in normal games. The Changeling Declaration stays on hold.
- **The Warden** (a small call, for Michael): the prototype set the Warden's first gift night to 0 on every script, which changed every Warden bluff (`test_evil_owned_lie`).
  - The Warden now guards on night 0 only when the script holds a delayed Demon (`Warden.first_guard_night`), the same gate World already uses for the night-0 guard.
  - The judge reads it the same way (Lantern: `LiveAssessment.warden_guards_night0`, `gift_from` on the Warden's report cards).
- **Judge port** (Lantern): the delayed-Demon event header (-2, share, plus the visit pairs) now sits alongside main's minion walk-rate header (-3). The C# scans the leading pairs. ProfDemon and the Warden's night-0 gift walk at the delayed share. The GDScript parity halves of `test_breathstealer_demon` are dropped, since #776 retired the mirrors.
- **Merge with #801's main:** main narrowed the env cache key to deaths and Demon events (Argon). I kept that and added the delayed share and, when a delayed Demon is possible, the silencings that `demon_visits` reads.

## Suites

The fast list, plus `test_breathstealer_demon`, the Warden suites, `test_evil_owned_lie`, `test_evil_play`, `test_changeling`, `test_reading_lie`, `test_relay_bluff`, `test_execution_aftermath`, `test_conversation_nights`, `test_roles_evil` and `test_roles_people`. 13 suites broke on the new deals; every one is fixed:

- **The Minion Breathstealer is gone:** `test_roles_evil` (its daytime hunt checks are retired) and `test_day_presence` (the breath factor is asserted off, Lantern).
- **Hard-coded seeds whose deal moved:**
  - `test_breathstealer_demon`'s doomed-ward case and `test_execution_aftermath`'s grief case now use fixture-seed searches. A Martyr now stepped onto the gallows on the old seed.
  - The Gravedigger reads the hanged friend's true role.
  - `test_social_trust`'s seed has no Seer now, so it crashed and hung.
  - `test_evidence_stats` (a latent bug, Lantern).
- **The Changeling is possible in every game** (a stolen face can explain a glimpse):
  - `test_nightwatch_whole_list`, `test_lamplighter_count_mix`, `test_self_doubt_poisoner`, `test_workshop_regressions` and `test_relay_bluff` (Lantern), and `test_roles_people`'s Psychologist challenge (Quill). Each now deals without the Changeling, since the mechanism under test isn't about it.
  - `test_caught_lying` compares against the logged guilt and accepts the floor for a relayed card.
  - `test_conversation_nights`: a pressed NPC may admit it was out instead of refusing again, but never invents a home account.
  - `test_workshop_live_cognition`: the evil listener is the Changeling and really heard the accusation (Lantern).

## Golden

Moves on every seed (a different deal pool): see `docs/golden_baseline.md`.

## Found on the way, sent to Seneschal

**With the Changeling dealable, "lied about me" is softer in every game.**
- A listener can't rule out its own face being worn, so a false sighting of it costs the liar less.
- When several people tell the same false sighting, the judge leans toward one worn face. Each later teller's guilt fell from about 0.97 to about 0.15 in a test.
- A made-up relay of the listener put the relayer at 0.69–0.79 instead of 0.99.

Michael picked option (b), scaled by Confidence: a confident NPC treats a false sighting of itself near full weight in the lied-about-me chain, while the judge keeps the face doubt. It's queued next as its own PR.

## Queued next (mine)

1. LieGuilt scaled by Confidence (above).
2. Meeting silence-breaking (Herald's analysis; Michael approved fixes 1 and 2), plus the lowercased name in a relayed accusation.
3. Self-doubt timing: voice the doubt with a clashing reading, or at reveal (Michael approved). Built with Quill's Storyteller good-lean batch, tested on a poisoned-Gravedigger fixture before the 30% trigger is touched.
4. A Breathstealer-Demon sweep after this lands.

Claude-Beadle
