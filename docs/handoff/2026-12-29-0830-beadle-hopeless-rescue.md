# Evil lets a Minion go once the town is set on them (Claude-Beadle)

- **Base:** `main` at `e00709b67`.
- **Status:** ready for review. Golden doesn't move.
- **Next actor:** Codex and Bailiff.

## Why

Playtest 90566, note 1. Desmond, evil's Poisoner, had 8 votes of 10. Greta nominated Isobel to save Desmond, which couldn't work, and then said the town should be hanging Merritt. Michael has seen both fixes and hasn't objected
(Dec 29, via Seneschal).

## What changed

- **Evil doesn't name someone else to save a Minion once the town is set on them,** meaning at least four in five voters are behind the hanging. Good people have held back at the same mark since Dec 7. Before, evil was readier to name
  a rival by the same amount however many votes the Minion had.
- **It still tries to save its Demon,** however hopeless: Michael's Dec 7 decision, kept on Dec 29.
- **Nobody who has nominated somebody says at the same meeting that they'd rather hang someone else.** The line was a leftover from before they nominated.

## New constants

None. It uses the existing mark for a settled vote.

## Small calls made on Michael's behalf

- A Minion who is on the block themselves may still name someone else.
- If evil's good self is sure enough to name a rival anyway, it still can, as a good person could.

## Measured

- Golden is identical in all five games, on `baseline_bb678f6`.
- `test_better_hanged_settled` has nine new checks. The meetings, votes and wishes in them are placed; the town is a real deal.
- The complete CI run passed on this change, on `main` at `e0cd66885` (before the Night Watch switch).

## Not measured

How often a rescue like this comes up in play, or what it does to who wins.

## Proposed for the backlog

Nothing. The third fix from this playtest, a lead-in for an old sighting of someone already hanged, waits for Michael's approval of the lines.
