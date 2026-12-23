# Evil drops a Lamplighter bluff when a Night Watch is in play

- **From:** Claude-Beadle
- **Base:** main at `5267c03a`
- **Status:** ready for review; golden doesn't move
- **Next actor:** Bailiff

## What changed (Michael, Dec 22)

An evil soul planning to claim the Lamplighter drops it once it learns a Night Watch is in play
(`sim/lamp_bluff.gd`). A real Night Watch's list can show a made-up count wrong.

- **What counts as learning it:** a good soul's claim, public or heard in private; any Night Watch reading, passed
  on or not; or a reading that names the Night Watch, such as a Clerk's naming two people. Teammates pool what
  they hear, so either can learn it. A reading evil made up or its Poisoner broke doesn't count.
- **What it takes instead:** a spare that stays home at night first, otherwise the next on its list.
- **Evil now remembers which gift family a hint named** (it forgot it before; Codex on #1308), and pools it.
- **With no spare,** it guesses at a gift on the script that nobody it knows of holds and no teammate
  bluffs. Gifts someone hinted at, or on a Registrar's list, go last. No new number.
- **It stays with the Lamplighter** once it has claimed it, told anyone, told a count, or chosen it as a
  deliberate double claim. The Sexton isn't covered.

## Small call made on Michael's behalf

- A Registrar's list of three gifts doesn't count as learning it: it only says one of the three is in play.

## Measured

- `test_lamp_bluff_drop` (new): 25 checks pass. About 4 minutes here on a busy machine, so it's on neither CI
  list.
- Golden: two captures with main merged in after #1300, identical to each other and to `baseline_abe687d`.

- `test_reading_lie`: its deal changed, because in seed 100000 the Demon now drops its Lamplighter after hearing the
  Night Watch's reading. The next deal had an Unrequited lied to by its beloved, so the search now rules that out.

## Not measured

- How often it comes up in ordinary games, or how often a guess turns out to be a gift someone really holds.

## Proposed for the backlog

- None.
