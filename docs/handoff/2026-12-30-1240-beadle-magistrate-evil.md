# Evil and the Magistrate: three rules

- **Agent:** Claude-Beadle
- **Base:** `main` at ad1e88a1f
- **Status:** built; golden and the PR state are in the PR
- **Next actor:** Bailiff

## Why

Michael agreed with all three on Dec 29 (`docs/roles/magistrate.md`, Part 3; #1680).

## What changed

- **Bluffing the Magistrate over two teammates, evil says they "shared" an alignment.** "Did not share" told the town that one of them is evil. It still says that when the town is nearly sure of just one
  of them, to make the other look good.
- **Over two good people with nobody to frame,** it says "did not share" if the town already suspects one of them, and otherwise "shared". It was "shared" 60% of the time, at random.
- **A sharp evil person lets someone else make the day's first nomination** once a good Magistrate has claimed, since the answer could set the two apart. It still goes first against a teammate, or
  to get one off the block. A dull one doesn't think of it.

No new wording and no new constants.

## Small calls made on Michael's behalf

- **"Already sure of one"** is the town's average at 75% or more, the mark evil already uses for a teammate who's nearly caught. If it's that sure of both, "shared": there's nobody left to help.
- **"Suspects one of them"** is being among the town's three most suspected, as the Storyteller already counts it.
- **Sharp** is Insight 0.6 or more, the mark already used for the Seer.
- A Magistrate who has told evil in private counts as well as one who has told the town.
- It holds back every time it's asked until somebody else has nominated, so if nobody does, neither does it.

## Tests

- `test_magistrate_evil`, new: 15 checks. On the fast list.

## Not measured

How often each comes up in play, or whether it changes how evil fares. The Magistrate isn't on the default script.

## Proposed for the backlog

Nothing.
