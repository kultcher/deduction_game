# Caught lying about someone else: sightings

**Claude-Beadle**, Dec 12. Base: main `77d9930`. Status: open, re-baselined to `baseline_6ea5186` (Lantern's #982 now on main). Next actor: Herald (voice keys on this branch), Lantern (the entry point), then CI, Codex, Bailiff. Priority item 4 (BACKLOG), the sighting part.

## What changed
- `Social.caught_lying_about_other`: an NPC that saw Y somewhere on a night hears Y placed out elsewhere that night. The judge's split (Lantern's `sighting_false_share`, called through `_other_share`) decides the catch:
  - a non-zero walker share (Lamplighter or Sexton, real or claimed): no catch;
  - a stolen-face share: the "lied about me" roll (`LieGuilt.face_aside_chance`), with its own seeded draw per teller, subject and night; failed means no catch;
  - otherwise guilt is 1 minus the honest share, less the face set aside.
  - A catch costs what a lie about itself would (TRUST_LIED_ABOUT_ME_SHARE x guilt, at least TRUST_ACCUSED_ME), once per teller, subject and night. Hearsay costs the flat loss and is upgraded when heard firsthand. A firsthand catch is remembered (`lied_about_other`).
  - Evil never catches a teammate, nor a lie about one.
- Hooks: gossip and sightings told in private (`_check_caught_lying`), and a sighting told at the meeting (`_queue_rebuttals`).
- **Meeting rebuttal:** the observer answers on the spot (`_rebut_lie_about_other`) with Herald's approved `rebut_seen_elsewhere` / `_unsure`. Its own sighting is heard as testimony, marked `rebuts`. Sure when its Confidence is over 0.6 and its guilt at least 0.5. The fallback texts stand until Herald adds the voice keys.
- `tools/test_lied_about_other.gd` (16 checks, on the fast list); DESIGN line; BACKLOG item updated.

## Measured
- test_lied_about_other 16/0, test_lied_about_me, test_lied_gossip, test_meeting_flow, test_double_claim_response.
- Golden identical to `baseline_57817fe` on all five seeds: without Lantern's entry point nothing is caught.

## Still to build (approved)
- The vouch (someone says Y was home, the listener saw Y out), which needs the entry point's shape for it.
- The pair readings' Demon-death and proven-innocent rebuttals (`rebut_reading_demon_death`, `rebut_reading_cleared`).
- Readings about others, after Lantern's pre-filter.

## Merge order
Lantern's `sighting_false_share` PR first. This PR builds either way. Once that lands, rerun golden here: this PR will move it.

## After Codex and Lantern
- **Codex:** an observer owed a rebuttal by the current speaker is now a reaction trigger and moves up, past the one-interjection limit. A trigger for rebuttals owed to earlier speakers moved golden (seed 900), so it's limited to this speaker. The observer's sighting goes through `_public_sighting_allowed`, so it never contradicts its own account. `docs/workshop_reasoning_status.md` records the new memory.
- **Lantern (#982, merges first):** the catch now calls `LieGuilt.reading_false(w, l, teller, {"kind": "sighting", ..., "known": {"kind": "seen", ...}})`, the listener's own judge. A real Lamplighter or Sexton, claimed or not, is skipped on this side; the judge's walker share covers a claimed one.
- **Herald** added the voice keys (eda57702).
- test_lied_about_other 19/0, test_dialogue_voices, test_lied_about_me, test_meeting_flow. Golden is identical to `baseline_57817fe` on all five seeds.

## Live, with #982 on main
- Merged main `ba1817b`. Golden moves two seeds: 54875 (from day 3, the Demon hanged instead of the good Medium, a good win) and 98933 (from day 1's meeting, same outcome). Two captures identical; re-baselined to `baseline_6ea5186`, replacing `baseline_e4af915`.
- Also passing: test_sighting_false_share, test_dialogue_voices.
- **Codex (evil observers):** Lantern's `WorkshopOwnership.reading_false` refused any evil listener, so evil never caught or rebutted. It now accepts a shadow and reads its cover plan (evil's real mind is still refused), and `Social._other_share` asks through `l.shadow` for evil. test_lied_about_other 21/0 checks the real judge. Golden re-captured: from `baseline_e4af915`, 54875 moves from day 2 with the same hangings, and 98933 from day 1's meeting, now hanging Isolde (good) on day 3. Re-baselined to `baseline_07f3bcd`, replacing `baseline_ad66cba`.
- **Codex (routes):** a walk follows `C.route` from home, so two sightings on one walk (one block on the way from home to the other) can both be true; `Social.route_fits` now rules those out before any catch. test_lied_about_other 23/0. From `baseline_e4af915`: 54875 moves from day 2 and 98933 from day 2's meeting, each with the same hangings and outcome. Re-baselined to `baseline_6ea5186`, replacing `baseline_07f3bcd`.
