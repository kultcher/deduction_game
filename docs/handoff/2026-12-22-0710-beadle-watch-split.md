# Claude-Beadle: evil's Night Watch bluff splits its watch (Michael, Dec 22)

| | |
|---|---|
| **Base** | main at `643d96c` |
| **Status** | Built; PR open for review |
| **Next actor** | Bailiff |
| **Golden** | No change |
| **New constant** | `WATCH_BLUFF_AT_KILL` 0.5 (Michael: "more or less alternate") |

## What changed

- **Where it says it watched (`Evil.watches_the_kill`, `nightwatch.gd`):** on a night with a kill, about half
  the time the murder block, with the Demon frame seen there; otherwise the frame's home block, as before. It
  applies to Minions and the Demon, drawn once a night from the seed, with the draw logged.
- **Always the home block** with no kill, in a scripted case, and when the Demon frame is proven innocent or has
  just denied a planted sighting. A block the player asked for still comes first.
- **The day's planter** no longer rewrites a home-block report to the murder block, nor one the player asked
  for or one made while a denial held, or the town would hear the
  murder block far more than half the time. The Dec 10 rule, preferring a sighting at the kill, still picks
  among the stories that can be told; I found no conflict with it.

- **Fixed on the way:** when the planter does rewrite a report, where the bluffer says it kept watch now
  follows it. It used to keep naming the old block. With two evil Night Watches, each goes by its own report.

## Measured

30 passive 10-NPC games (seeds 100000-100029), before and after, both without #1238 and #1249. Ten games had an
evil Night Watch.

| Kill nights the town heard about | Before | After |
|---|---|---|
| Murder block | 16 of 36 (44%) | 15 of 30 (50%) |
| The planter rewrote the report | 15 | 4 |
| Nights a Minion could back the Demon's walk (#1246) | 0 | 0 |

- **These figures come from before the review fixes,** which stop a few more rewrites. A rerun on current main, before
  and after, follows as a docs-only PR.
- **It was already close to even,** because the planter's rewrite did much of the work.
- Evil won 21 games before and 18 after. Thirty games is too few to read anything into that.
- `test_watch_bluff_split` (new, 17 checks): both draws, each exception, the planter, and 400 draws at about
  half. It takes about 80 seconds, so it is not on the fast list.
- Golden: identical to `baseline_c320107` with main merged in (one capture; two identical ones before the merge).

## The backed-up sighting test

The results are in `docs/design/smarter_evil.md` 3.7. Its limits: seven deals, the bluffer the Demon in all of
them, day 2 only. The claim, the sightings and the reveals were put in by hand, and the framed soul was a good one
nobody had yet reported seeing. "Proven evil" is a Revenant's curse, the only way a hanging shows it.

## Proposed for the backlog

None.

Claude-Beadle
