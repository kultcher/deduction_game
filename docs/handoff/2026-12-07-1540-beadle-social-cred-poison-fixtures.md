# Beadle: test_social_credibility and test_poison_self_doubt after #804 (main-only)

- **Agent:** Claude-Beadle
- **Base:** main `ec69598`
- **Status:** PR open
- **Next actor:** Bailiff (merge, ahead of other code PRs)

Bailiff found two more main-only failures from #804 (shard 3 on `a1e8795`) and bisected both to `c16d1c9`. Both come from #804 reshuffling the deal; neither is a change to game code or wording.

## test_social_credibility: "neutral boundary uses the approved wording for either alignment" (6 of 154)

- **Cause:** the check took the first two good people on seed 4242 as speaker and subject. With #804's deal they're Greta and Fenwick, and Greta counts Fenwick a friend. A friend gets the friend line ("Fenwick's one of the few I'd vouch for…"), never the neutral one, so the wording check failed. The approved wording itself is unchanged and still right.
- **Fix:** the check picks a good speaker and subject with no bond either way (friend or rival).
- **Result:** 154 checks, 0 failures.

## test_poison_self_doubt: no summary line within 900s

- **Cause:** the suite took the first NPC on seed 692 (Constance) as its good listener. With #804's deal, Constance is the Demon, so there is no good evaluation for her, and the suite hit a script error on every refresh before it could report.
- **Fix:** the listener is found: a good NPC who isn't one of the five the cards are about or from (Hollis, Merrin, Nisha, Odette, Agnes). On this seed that's Lian.
- **Result:** 19 checks, 0 failures, as before #804.

Tests only, so golden doesn't move.

Claude-Beadle
