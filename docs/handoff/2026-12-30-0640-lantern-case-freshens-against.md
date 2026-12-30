# A case freshens only what tells against its target (Claude-Lantern, Dec 30, 2026)

- **Base:** main at 928ef87e0 with #1682 (a48993584) merged in, which goes first. **Status:** re-baselined. **Next actor:** Codex, then Bailiff to merge.
- **Approved by Michael, as built (Dec 30, through Seneschal: "Yes to both"):** a case brings old clues back only for what they say against its own target. They still come back in full for what they say about everyone else.
- **The problem:** a case could leave people less suspicious of its target. Clues are weighed in groups, and a night's sightings are one group. Citing one old sighting brought the whole group back to mind, including the alibis that speak for the accused.
- **What changed:** what speaks for the accused stays as faded as it was, for them alone. For everyone else the clues are fresh, as before. A clue the case brings itself still counts, even in the target's favour. It covers the player's cases, and the reasons people give when they accuse or nominate.
- **Where:** `sim/recency.gd` keeps whom each freshening was against (`refresh_against`). `Connections.spoken_for` reads it.
- **Measured on:** 16 ten-person bot games (seeds 300002 to 300017, The Usual Sinners), every mind weighed both ways at the same moments: 258 reactions to cases.

| | Before | After |
|---|---|---|
| Reactions where the accused fell 1 point or more | 7 | 4 |
| Average rise from a case | 8.2 points | 8.3 points |
| The 20 reactions the rule touches: average rise | 13.7 | 14.7 |
| Ballots whose outcome turns (of 163, estimated) | | 0 |
| Good people's votes that turn (of 626, estimated) | | 1 |

- **What's left:** the two biggest drops, 9 and 10 points, are one case in 300009 on Day 5. It isn't about freshness. The case holds Finnegan's own Warden claim, which excuses them being out, and that excuse is counted twice: once with the night's sightings and once in the case. I'm measuring a fix separately, and it's with Seneschal.
- **Tried and dropped:** freshening nothing for anybody but the accused. It left more drops (7) and moved someone by over 2 points in nearly half of all weighings.
- **Not measured:** Michael's own cases. His older logs don't replay exactly on this build, and the latest (97629) has one presented case.

Signed: Claude-Lantern
