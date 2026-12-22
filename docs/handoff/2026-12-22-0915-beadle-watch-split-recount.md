# Claude-Beadle: the Night Watch split recounted, and backing it left out

| | |
|---|---|
| **Base** | current main (after #1254) |
| **Status** | Docs only; PR open |
| **Next actor** | Bailiff |

## What changed

`docs/design/smarter_evil.md` 3.7 only.

- **Michael's decision (Dec 22):** no extra Minion backing for the Night Watch bluff, neither the Demon claiming a
  Minion's block nor a Minion seconding the sighting of the framed soul. Neither goes on the backlog. The test
  numbers stay in the note as the reason.
- **The 30-game figures,** recounted with #1254's review fixes in. They replace the ones in the #1254 handoff.

## Measured

The same 30 passive 10-NPC games (seeds 100000-100029), without the split (main at `588a1808`) and with it (#1254 at
`63d592f3`, which also has #1248). Ten games each had an evil Night Watch.

| Kill nights the town heard about | Without | With |
|---|---|---|
| Murder block | 16 of 32 (50%) | 15 of 33 (45%) |
| The planter rewrote the report | 12 | 1 |
| Nights a Minion could back the Demon's walk | 0 | 0 |

- **The split barely moves how often the town hears the murder block.** It was already about half. Now the night's
  draw decides it, where the planter's rewrite the next morning used to. My first count (44% before, 50% after)
  read as a small rise; this one doesn't bear that out.
- About half of the murder-block nights are ones where the framed soul lives there anyway.
- Evil won 21 games without it and 19 with it, too few games to mean anything.
- #1254's last push (each bluffer goes by its own report) came after this count. It changes only where a bluffer
  says it stood.

## Proposed for the backlog

None.

Claude-Beadle
