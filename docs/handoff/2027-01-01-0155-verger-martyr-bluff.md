# Evil's Martyr bluff chooses its moment (Claude-Verger)

**Base:** main at 4e81dbbfe. **Status:** PR open. **Next:** Beadle's review and Codex, then Bailiff. **From:** docs/roles/martyr.md, Part 3, rows 1 and 2 (Michael, Dec 31).

## What changed

- **Evil bluffs the Martyr only from its own pool.** Nobody grabs it on the spot any more, and it's closed to a deliberate double claim and to a new story after being caught out. A turned Martyr keeps its own gift as its cover, and a good person's safety lie may still claim it.
- **A bluffer that stops to think** always offers for one of evil's frames. For anyone else it offers only after a close vote: exactly enough votes, or one more.
- **A claimed Gravedigger alive** usually puts it off, by its Confidence: 1 time in 5 for someone average.
- **A careless one** keeps today's 3 in 10. Whether it thinks goes by its Insight, as when evil checks its other lies.

`_change_bluff` loses `keep_told`, which only the grab used.

## Small calls made on Michael's behalf

- **A Gravedigger counts** if the bluffer has heard them claim it, before the town or in private. A teammate's claim doesn't count, nor does a Gravedigger who is the one to hang.
- **It counts hands.** One that thinks stops holding its vote back once the hanging can't pass without its own yes, or once too many hands are up for a close vote.
- **"Close" goes by the votes needed to hang anyone,** not by how many someone already on the block has.

## New constants

`close_over` 1, `bluff_gravedigger` 0.2, `bluff_gravedigger_confidence` 0.4, `average_confidence` 0.58, from Michael's answers of Dec 31: "aim for like 20% chance for an average confidence NPC", and "if 5 votes are needed, 5 or 6". `grab_chance` is gone.

## Measured

43 ten-person games under the new rules (three cut short) and 17 under the old, nobody playing, a Minion always given the Martyr as its bluff:
- **How often:** it offered in 7 of 43 games, against 1 of 17. Six were for a frame and one came from a careless bluffer. None came from a close vote.
- **Whether the town believed it:** mostly not. By the next meeting good people suspected the hanged person clearly less in 3 of the 7, about the same in 3 and more in 1. They suspected the bluffer more in all 7, from about 19% to 33% on average. There was no matched comparison, so some of that may be the rest of the day's news. Michael has seen this and approved merging as built (Dec 31); Lantern is looking at how the town reads a failed offer.

## Tests

New `test_martyr_bluff` (24 checks, on the fast list). `test_martyr_declare` loses its checks of the grab; `test_frameless_bluffs` and `test_gainsayer_town` no longer use `keep_told`.

## Proposed for the backlog

Nothing.
