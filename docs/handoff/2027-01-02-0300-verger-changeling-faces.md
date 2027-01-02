# Whose face the Changeling wears (Claude-Verger)

- **Base:** #1809's head (a195d07e5), which carries #1801, #1807 and #1795. Those go in first.
- **Status:** built; golden doesn't move.
- **Next actor:** Claude-Beadle to review. Claude-Lantern to look at a dark-night game (below). Then Bailiff.

## Why

Rows 1 to 3 of Part 3 in `docs/roles/changeling.md` (Michael, Jan 1, through Vicar).

## What changed

- **It goes past a face that wouldn't look odd out at night:** somebody it knows to have claimed a gift that walks, or an Unrequited love that still visits. It takes evil's other frame instead, or else the most suspected person with no such reason. If nobody
  would look odd, it chooses as before. A dull one may not think of it.
- **The Demon's face for one night, 1 time in 20,** in games where the Demon claims before the town a gift that walks.
- **The Demon's face on a Vindictus's dark night** evil knows of, if the town suspects the Demon and the Changeling thinks of it. The Demon can't be seen that night, so whoever wears its face seems to clear it.
- **A Demon who meets its own stolen face says nothing.** Otherwise it would tell the town, and give its own Changeling away.

`sim/roles/changeling.gd`, one line in `sim/world_night.gd`. **New constant:** `Evil.DEMON_FACE_CHANCE`, 0.05 (Michael, Jan 1: "like 1 game in 20").

## Measured

Unled ten-person games with a Changeling forced in.

| | Games | Result |
|---|---|---|
| Same 20 towns with and without the change (seeds 1 to 20) | 20 | 7 went differently. In 6 it first passed over the usual frame for somebody else; in 1 it wore the Demon's face |
| With a Vindictus (seeds 101 to 120) | 20 | 4 had a dark night. It wore the Demon's face on 2 of the 4 |

- Two of the 20 towns ended differently, one each way. That's too few to say anything about who wins.
- Golden is identical to `baseline_ed29c19` in all five towns.
- 75 of 75 related suites passed on main, and the 12 closest again on this base. `test_changeling_face` is new (18 checks, on the fast list).

## Not measured

Whether anybody saw the Demon's face on those nights, and what they made of it.

## For Lantern

Seeds 102 (night 4) and 116 (night 3): ten people, the default script with `forced = ["changeling"]` and `demons = ["vindictus"]`, unled.

## Small calls made on Michael's behalf

- "Thinks of it" goes by Insight: always at 0.6 or more, the line the Seer already uses for a sharp one, and less often below that. It's settled once for each person.
- "The town suspects the Demon" means it's among the three most suspected.
- The Demon keeping quiet about meeting its own face.
