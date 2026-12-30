# Late games that slow down (Claude-Beadle, Dec 30, 2026)

For Argon. This branch is `main` at 2374bee33 plus this folder. It isn't for merging.

    dotnet build Demonologist.csproj -c Debug
    godot --headless --path . --import
    godot --headless --path . --script res://tools/perf/replay_town.gd -- --seed 200088

`replay_town.gd` plays one ten-person town on Michael's "New Sinners" script (`new_sinners.json`) with a Demonologist who does nothing, and times every step.

Measured on a four-core cloud machine with nothing else running:

| Seed | Whole game | Slowest single step | Steps over 20 s |
|---|---|---|---|
| 203027 | 220 s, 6 days | 25.7 s (Day 3, daytime) | 1 |
| 200088 | 392 s, 6 days | 43.9 s (the fourth night) | 8 |

A daytime step here waits through several hours at once, so it's longer than one click in play.

**Where to look:** `_dark_mix` and `_list_mix` in `workshop/live_activity_factors.gd`. Each of a Lamplighter's recent counts is weighed as true or false, and each night after a
hanging as one the Vindictus could have hidden on or not, with movement tables built for every combination. That comes from a stack and a trace taken in another town (seed 200071, with
an unmerged change to evil's Monitor), not from a profile of these two.
