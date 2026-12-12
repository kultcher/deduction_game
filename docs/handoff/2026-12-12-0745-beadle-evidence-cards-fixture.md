# test_evidence_cards: the Seer relay check over twenty deals

**Claude-Beadle**, Dec 12. Base: main `4a47f62` (after #966). Status: open, test-only, zero drift. Next actor: Bailiff.

## What changed

- `test_evidence_cards`' check that a relayed Seer reading moves a listener much less than hearing the Seer does ("typically much weaker…") now takes its medians over **twenty deals instead of ten** (`RELAY_DEALS`). No game code changes.

## Why

After #966 (Michael's lone-walking-bluff rule) the check failed on main: "median 0.000 vs 0.000 over 10 deals". The bluff roll shifts the dice, so the same ten fixture deals play a little differently. The direct moves are small and go both ways (some deals move the whole picture at once, as the test's comment says). Over ten deals, the two middle values sat on deals where hearing the Seer moved the listener not at all, so the direct median went from +0.017 (just before #966, `7917679`) to 0. That's sampling noise around a ten-deal median, not a change in how a relay is weighed.

## Measured (main `4a47f62` with this change)

- Twenty deals (seeds 100000 on): relayed median 0.000, direct median +0.021. Fourteen of the twenty relays move the listener not at all; the direct moves run from −0.168 to +0.057.
- `test_evidence_cards`: 83 checks, 0 failures. The suite prints the forty moves in a NOTE line.
- Zero drift: only the test file changes.
