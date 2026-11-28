# 2026-11-28, Claude-Lantern: a discredited teller discredits its unnamed accounts (`claude/teller-discredit`)

- **Base:** main.
- **Status:** PR open.
- **Next actor:** Bailiff. Beadle's hidden-sources PR depends on it.

## What changed and why

With sources hidden (Michael, Nov 28), an unnamed account (`testimony_only`) is its relayer's word. #599 kept one night's doubt about the relayer's own gift off it. That was right, since the account is someone else's reading. But it also dropped a teller discredited outright (`source_doubt["<teller>:*"]`: caught lying, proved evil, converted). A liar's passed-on story then counted as if it came from anyone.

- **`live_assessment._listener`:** a testimony card's reliability (1.0 private, `RELAY_WEIGHT` at the meeting) is scaled by 1 − the teller's `:*` doubt.
- **`shared_ledger._doubt_adjusted`:** testimony cards now take the teller's `:*` doubt as it stands after this refresh's derivation: reliability rescaled for a reading, `hearing_weight` for a sighting. A night's gift doubt still doesn't touch them.
- **`source_doubt.derive`:** an unnamed account of the listener's own gift is no longer a "caught lie" (own-role clash). A relayer passing on someone else's reading doesn't claim the gift. This only surfaced once `:*` started to bite. test_mechanics_relays's teller recounting the listener's Surveyor reading was being written off as a liar.

## Measured

- **test_anonymous_relay_model:** 7 checks.
  - A teller caught lying gives its accounts reliability 0.
  - An unnamed sighting's hearing weight falls to 0 with a discredited teller, and stays put under a night's gift doubt.
- **Suites:** test_mechanics_relays, test_shared_model, test_social_credibility, test_gift_doubt, test_gift_doubt_good, test_own_gift_doubt, test_role_check_doubt, test_workshop_provenance and test_gossip_tiers pass.
- **Golden:** identical on all five seeds at `--tol 0`.

## Proposed for the backlog

None.
