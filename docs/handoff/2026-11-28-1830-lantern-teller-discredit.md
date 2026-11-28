# 2026-11-28, Claude-Lantern: a discredited teller discredits its unnamed accounts (`claude/teller-discredit`)

- **Base:** main.
- **Status:** PR open.
- **Next actor:** Bailiff. Beadle's hidden-sources PR depends on it.

## What changed and why

With sources hidden (Michael, Nov 28), an unnamed account (`testimony_only`) is its relayer's word. #599 kept one night's doubt about the relayer's own gift off it. That was right, since the account is someone else's reading. But it also dropped a teller discredited outright (`source_doubt["<teller>:*"]`: caught lying, proved evil, converted). A liar's passed-on story then counted as if it came from anyone.

- **`source_doubt.derive`** now returns a `dishonest` map beside `honest`: the share of each teller's all-nights doubt (`<teller>:*`) that comes from dishonesty. That covers being caught lying (a false reading, a caught alibi, a failed lying challenge, a curse reveal, an impossible Gravedigger account, an own-role clash) and being proved evil. Seeded `:*` doubt counts as dishonest. Honest doubt (a poisoned or mistaken gift) never discredits a teller's passed-on stories, and a stronger honest doubt no longer hides a caught lie (Codex, round 3).
- **`shared_ledger._doubt_adjusted`** applies that dishonest share once, after the route cap: reliability × (1 − d) for a reading, `hearing_weight` × (1 − d) for a sighting. A night's gift doubt still doesn't touch unnamed accounts.
- **`live_assessment._listener`** keeps testimony reliability at 1.0 private or `RELAY_WEIGHT` at the meeting. The teller discount lives only in the adjust pass, so it isn't applied twice.
- Every caller that evaluates the ledger passes `doubt.get("dishonest", null)` (credibility, profile_judge, workshop canvas, ownership and its cache key, why). Without it, the ledger falls back to the source star minus honest doubt.
- **`source_doubt.derive`:** an unnamed account of the listener's own gift is no longer a "caught lie" (own-role clash). A relayer passing on someone else's reading doesn't claim the gift. This only surfaced once `:*` started to bite. test_mechanics_relays's teller recounting the listener's Surveyor reading was being written off as a liar.

## Measured

- **test_anonymous_relay_model:** 16 checks. They include a sound Gravedigger account leaving its teller undoubted (Codex, round 4), a teller settled sincere losing its dishonesty, a discredited teller's passed-on meeting and evening accounts losing their hearing weight (round 5), a caught lie under a stronger honest doubt (it still discounts, 0.4 × 0.45) and derive's seeded caught lies counting as dishonesty.
  - A teller caught lying gives its accounts reliability 0.
  - An unnamed sighting's hearing weight falls to 0 with a discredited teller, and stays put under a night's gift doubt.
- **Suites:** test_mechanics_relays, test_shared_model, test_social_credibility, test_gift_doubt, test_gift_doubt_good, test_own_gift_doubt, test_role_check_doubt, test_workshop_provenance, test_gossip_tiers, test_anonymous_sighting, test_workshop_live_cognition, test_workshop_action and test_poison_self_doubt pass (round 3: 12/12).
- **Golden:** identical on all five seeds at `--tol 0`.

## Proposed for the backlog

None.
