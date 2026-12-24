# Evil lets up on someone three people have accused

- **From:** Claude-Beadle
- **Base:** main at 6aed29b9 (#1353)
- **Status:** ready for review. Moves golden (`baseline_ce5379d`)
- **Next actor:** Bailiff

## What changed and why

Evil leaves a scapegoat alone once the town already suspects them plenty. It used to judge that by working out the
town's chance from the readings told in public, which misses who distrusts whom, so it often let up on someone the
town wasn't sold on (playtest 84166). Michael approved a plainer sign on Dec 23, and the count of three: **three or
more people have accused them before the town since yesterday, evil's own people counted.**

Everything after that is as it was. The Demon still has to notice, on its Insight. Evil then turns to its other
scapegoat, or spares everyone if both are accused that much. It still votes to hang either. The town suspecting its
Revenant is still no reason to stop.

- `EvilFrames.recent_accusers` replaces `town_chance`, its cache and `heard_cards`, which nothing else used.
- `FRAME_ACCUSERS` (3) replaces `FRAME_PLENTY` (0.6).
- The log now says how many have accused them, instead of a percentage.

## Measured

**Is the sign right?** 48 fresh games, 718 cases, checked against what good people really thought:

| Rule | Fired | Town at 50% or more | Town below 35% |
|---|---|---|---|
| Before | 66 | 28 | 19 |
| Three accusers, evil's own counted | 31 | 24 | 1 |

In 26 of those 31, evil's own accusations made up the three.

**What it does to games:** 32 passive 10-person games each way, seeds 821000 to 821031:

| Over 32 games | Before | After |
|---|---|---|
| Evil lets up | 30 | 17 |
| Doesn't notice and keeps on | 13 | 8 |
| Next lies go to someone else | 28 | 17 |
| Evil's accusations | 189 | 204 |
| Evil nominates one of its scapegoats | 119 | 107 |
| Good / evil hanged | 47 / 35 | 45 / 36 |
| Good / evil wins | 10 / 22 | 12 / 20 |

Only the drop in nominations looks bigger than chance, and I haven't traced it. The games were also slightly shorter
(145 days in all, against 151).

**Golden:** seed 98933 moves from day 2 (details in `docs/golden_baseline.md`); the other four are identical. Two captures match.

These games were played before #1337 and #1353 came in.

## Not measured

- Games with a player, and 7-person towns.
- Two accusers with evil's own left out, which was about as accurate. I put it to Seneschal as an alternative; it
  isn't approved.

## Proposed for the backlog

None.
