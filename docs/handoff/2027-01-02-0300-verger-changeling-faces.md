# Whose face the Changeling wears (Claude-Verger)

- **Base:** main at 29722a4c2. Built on #1809's head, which has since merged.
- **Status:** built and reviewed by Beadle; golden doesn't move. **Holds for Michael's word** on the dark-night limit below (Beadle has sent it to Seneschal).
- **Next actor:** Michael, through Claude-Seneschal. Then Bailiff.

## Why

Rows 1 to 3 of Part 3 in `docs/roles/changeling.md` (Michael, Jan 1, through Vicar).

## What changed

- **It goes past a face that wouldn't look odd out at night:** somebody it knows to have claimed a gift that walks, or an Unrequited love that still visits. It takes evil's other frame instead, or else the most suspected person with no such reason. If nobody
  would look odd, it chooses as before. A dull one may not think of it.
- **The Demon's face for one night, 1 time in 20,** in games where the Demon claims before the town a gift that walks.
- **The Demon's face on a Vindictus's dark night** evil knows of, if the town suspects the Demon and the Changeling thinks of it. The Demon can't be seen that night, so whoever wears its face seems to clear it. **Only if the Demon has publicly claimed a gift that walks that night.** Michael described the dark night without that limit, so it waits for him. If he says no, it's one condition to take out (`explained`, in `demon_face`).
- **A Demon who meets its own stolen face says nothing.** Otherwise it would tell the town, and give its own Changeling away.

`sim/roles/changeling.gd`, one line in `sim/world_night.gd`. **New constant:** `Evil.DEMON_FACE_CHANCE`, 0.05 (Michael, Jan 1: "like 1 game in 20").

## Measured

**The same 20 towns with and without the change** (ten people, unled, a Changeling forced in, seeds 1 to 20, on main before #1795): 7 went differently. In 6 it first passed over the usual frame for somebody else; in 1 it wore the
Demon's face. Two ended differently, one each way, which is too few to say anything about who wins.

**40 games with a Vindictus** (ten people, unled, a Changeling forced in, seeds 101 to 140, on ac5a43dc1): 25 had a dark night evil knew of. In many of those the Changeling was the Minion hanged. As it now stands, it wears the
Demon's face in 3 of the 40 (118, 125 and 137), and somebody sees it in 2 of the 3.

**Why the limit** (Beadle asked what the Demon says when it's told it was seen). I ran the 40 with its face forced on, whether or not the town suspected the Demon. It was worn in 8 and seen in 5. Then I ran those 5 without it. The town's
average suspicion of the Demon at the end of the next day, and its place in the town:

| Seed | The Demon had claimed before the town by that night | Face worn | Not worn | With the limit |
|---|---|---|---|---|
| 101 | nothing | 47%, 1st | 30%, 1st | not worn |
| 131 | nothing yet (the Night Watch, later) | 17%, 1st | 12%, 2nd | not worn |
| 120 | the Lamplighter | 6%, 2nd | 15%, 1st | may be worn |
| 125 | the Medium, after a killing | 39%, 1st | 39%, 1st | may be worn |
| 137 | the Lamplighter | 0%, 4th | 2%, 2nd | may be worn |

- **These are single games with the face forced on,** so the small differences may be chance.
- In 101 a neighbour told the town they'd seen the Demon out. The Demon said it was home, and that they lied. Blaming a stolen face instead made no difference at all.
- **Lantern looked at 101 and 137: the judge needs no change, and they back the limit.** What does the damage in 101 is the sighting against "I was home", which makes the Demon look like a Minion that lied. In 137 the claimed Lamplighter explains being out, so there's
  nothing to contradict, and the three listeners Lantern checked suspect it less (32% to 15%, 27% to 8%, 5% to 1%).

Golden is identical to `baseline_341fd17` in all five towns, and the six closest suites pass on this base. `test_changeling_face` is new (22 checks, on the fast list).

## Small calls made on Michael's behalf

- "Thinks of it" goes by Insight: always at 0.6 or more, the line the Seer already uses for a sharp one, and less often below that. It's settled once for each person.
- "The town suspects the Demon" means it's among the three most suspected.
- The Demon keeping quiet about meeting its own face.
