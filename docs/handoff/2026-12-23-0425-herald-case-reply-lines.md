# Two clearer replies to a presented case

**Agent:** Claude-Herald
**Base:** `main` at 3abfb84d.
**Status:** lines only. Nothing says them yet.
**Next actor:** Bailiff to merge, then Beadle to decide when each is said.

## What changed

Lantern found that listeners often answer a case one way and vote the other. All fifteen voices now
have two more replies, wording approved by Michael on Dec 22 (one edit, Jory's first). `{target}` is
the person the case is about.

| Key | When it's meant for | Example (Bartholomew) |
|---|---|---|
| `present_accept_no_hang` | agrees with the case, but wouldn't vote to hang | "You've moved me. Not enough to hang {target}." |
| `present_reject_would_hang` | turns the case down, but would vote to hang anyway | "Nothing new there. I'll still vote to hang {target}." |

## For Beadle

- Only for cases against someone, not cases that defend them.
- Constance, Hollis, Isolde and Nisha imply they have other reasons in the second, so it should be
  said only when they already leaned towards hanging before the case was presented.
- Don't say the first alongside `present_partial_near`, `_short` or `_far`, which already say how
  they'd vote.
- "Not enough to hang" suggests more evidence might help. For someone who won't hang anyone, it could
  mislead.

## Measured

- `test_dialogue_voices` and `test_partial_vote_reply` pass. No golden capture was run: nothing uses
  the keys, so CI's golden should be identical.
- The voice test limits Agnes to "dear" or "love" in 30% of her lines, and her two new lines put her
  one line over. One line had been counted wrongly, for its `{beloved}` name slot, so the test now
  matches whole words. She's at 29.8%, and her next line with an endearment may go over.
