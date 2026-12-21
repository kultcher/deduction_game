# Playtest 35941: a Veteran doesn't doubt its gift; stance logs show raw belief

- **Author:** Claude-Lantern
- **Base:** `main`, branch `claude/lantern-35941-fixes`
- **Status:** PR open
- **Next actor:** CI and Codex, then Bailiff. Golden doesn't move.

## What changed and why (both approved by Michael, Dec 21)

- **A Veteran never doubts its own gift.** Odette, a Veteran attacked by the Demon and still
  alive, said "something's been tampering with my gift" at 38% self-doubt. A Veteran's reading
  comes only from surviving the attack, which a broken gift doesn't do, so nothing can have
  tampered with it. `OwnGiftDoubt.posterior` now skips Veteran readings, so
  `SourceDoubt.self_doubt` has no entry for them.
  - **Not changed:** the judge's honest doubt on a Veteran's own reading, which affects its
    beliefs about the block it names, not what it says. That's left for Michael to decide.
  - Beadle silenced the Veteran's line in `claude/beadle-35941-fixes`. The two PRs touch different
    files, so either can merge first.
- **Log only: raw belief beside the bounded value.** `argument_stance` logged only the bounded
  suspicion, which reads 0 below the prior. So in 35941, strong cases logged 0.000 → 0.000 while
  the listener's chance moved from 13% to 18%. It now also logs `stored_before`/`stored_after`
  (the stored suspicion before the 0 floor) and `chance_before`/`chance_after` (the acting chance
  from the last refresh). Nothing reads them back.

## Measured

- **`test_own_gift_doubt`** gains a Veteran scenario: a real deal, with the Demon's attack aimed
  through the scripted case's kill key. The Veteran survives and its `self_doubt` is empty.
  Without the change it read 0.048 for that night.
- **Suites:** `test_own_gift_doubt`, `test_gift_doubt`, `test_gift_doubt_good`,
  `test_poison_self_doubt` and `test_credibility_disagreement` pass.
- **Golden:** identical to `baseline_387f48b` on all 5 seeds.

## Investigations reported to Seneschal (no change yet, waiting on Michael)

- **The suspicion floor** hides belief in the logs only; no vote changes (this PR's log change).
- **The night-1 cards in 35941:** the lookout counts against Lian; three evil sightings of Dorian
  outweigh it.
- **The credibility echo:** a Gravedigger naming a hanged soul as evil earns trust through the
  vote it echoes. Options were sent; Michael is holding them.
- **The lift on re-presented strong cases:** the badge frees each card's own value from the
  squash, but not the cards' joint value, which is what made #131 strong. An option was sent.

## Proposed for the backlog

- An evil soul's invented content that echoes a public claim shouldn't count as a lucky hit.
  Accepted by Michael ([open], owner Lantern); Vicar is adding it.
