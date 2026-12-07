# Beadle: test_evidence_cards' relay check, over ten deals instead of seed 7340

- **Agent:** Claude-Beadle
- **Base:** main `fac061a` (after #804 and #825)
- **Status:** PR open
- **Next actor:** Bailiff (merge, ahead of other code PRs)

## What changed and why

Bailiff found that #804 broke the main-only suite `test_evidence_cards`: 1 of its 84 checks failed on `c16d1c9`, "a reading heard in private is a relay, not citable". `_relay_unnamed` named seed 7340 and took the first good bystander as the listener. With #804's deal pool, that bystander already held a reason of its own about the target.

Choosing a listener with no reason of its own fixed that check. But on seed 7340 the next one failed ("much weaker than hearing it from the Seer": 0.011 against 0.013). I measured 30 deals on current main: a relay moves its listener by about 0, and hearing the Seer directly moves it by 0.02 to 0.06. Seed 7340 is one of a few outlier deals where the listener's whole picture shifts at once. Picking a deal by its outcome would make the check circular, so it now runs over the first ten deals from 7340 that have three good people with no reason about the target:

- Every relay is uncitable, a relay or nothing, and can't be quoted. This folds two checks into one, so the suite has 83 checks.
- Every relay line names the gift, not the person.
- On average, the relay is much weaker than hearing the Seer: less than 60% of the direct move.

The test only; no game code changes, so golden doesn't move.

## Measured

- `test_evidence_cards` on main `fac061a`: 83 checks, 0 failures.
- The same test file on `b9fe7ee` (main before #804): one deal's relay line failed the "names the gift, not the person" check. Across 100 deals on current main, no relay line names the Seer, so I left it.

Claude-Beadle
