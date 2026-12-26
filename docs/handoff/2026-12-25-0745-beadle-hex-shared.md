# The Hexer tells the Poisoner about its hex, and evil meets in the evening

- **From:** Claude-Beadle
- **Base:** main at `4e0da7b1`
- **Status:** review answered. **Waits for Michael** on when they may meet (below). Agreeing targets is the next PR
- **Next actor:** Michael, through Seneschal; then Bailiff

## What changed and why

- **The Hexer shares its hex (Michael, Dec 24).** When it talks with its own, it says where it hexed today, or is about to in the evening, and where it means to
  hex the next day: "it doesn't 100% have to hold to those plans, but they can give a lean".
- **The Poisoner avoids that place's people.** Whoever it thinks works there or frequents it may die that night, and the poison would be wasted. It goes only by what it knows
  itself, never their true haunts, and a strong target still wins.
- **Evening meetings (Michael, Dec 24; approved Dec 25).** When they have something to plan, they go to the same public place
  about half the time and talk. It's an ordinary conversation, their one of the day, so the player or anyone there can see it.

- **When they may meet: waiting for Michael.** With a Hexer, it's any evening the Poisoner hasn't heard where today's hex was laid. With any other Demon, it's any
  evening someone good claims a gift worth acting on, even if both know of it already. He approved "when they have something to share", which is narrower, so
  Seneschal is asking him. The figures below are for the rule as built.
- **A hanged Hexer's hex and plans count for nothing** (Bailiff's review): if a Scion rises, the Poisoner goes only by what the new Hexer tells it.

- **`test_maniac_scenes` is off the fast list** (Bailiff): it takes about 33 seconds. It still runs on main and nightly.

## New constants (values approved by Michael, Dec 25, through Seneschal)

| Constant | Value | In game terms |
|---|---|---|
| `POISON_HEXED_PLACE` | -4.0 | avoiding the hexed place's people weighs about as much as a strong claimed gift |
| `HEXER.plan_keep_chance` | 0.7 | how often it goes, in each free part of the day, to the place it named |
| `HEXER.plan_lean` | 0.25 | likelier to hex at the place it named, and to wait elsewhere |
| `EVENING_MEETING_CHANCE` | 0.5 | how often they meet when there's a reason to |

## Small calls made on Michael's behalf

- A known Augur still comes before the plan: the Hexer goes for one as often as it did (Michael, Dec 23), and otherwise leans to the place it named.
- The Hexer won't name its own workplace unless there's nowhere else.
- Nobody meets if either is silenced, at work, or has had its talk of the day, or in the tutorial.
- While a Maniac hunts in the Hexer's place, the Poisoner ignores the hex, since it kills nobody then.

## Measured

- **Evening meetings on and off,** in the same games with nobody playing the Demonologist, and the Hexer sharing in both:

| | Games | Days they talked | Evil wins |
|---|---|---|---|
| Ten people | 24 | 20% to 25% | 15 to 15 |
| Ten people, Hexer | 16 | 10% to 13% | 12 to 12 |
| Seven people | 40 | 13% to 31% | 30 to 31 |

- The town's suspicion of evil didn't rise with the meetings.
- `test_hex_shared` (28 checks) and `test_evil_teamwork` (25), both new and on the fast list, and 22 related suites, most of them ones PRs don't run. `test_evidence_cards` failed until #1470's fix was merged in.
- **Golden moves,** so the baseline is now `baseline_5af1ca9`, captured twice and identical. Only seed 42 changes: the Demon and the Poisoner meet on the second evening, and
  then choose different people. None of the five seeds has a Hexer.
- **After the review:** golden is unchanged by its fixes, twice, against `baseline_5af1ca9`. 81 suites that touch Hexers, Scions or evil's notes pass.
- These win counts were taken before main was last merged in, and before the review's fixes for a risen Scion and a known Augur.

## Not measured

- Games with a player, who can walk in on a meeting.
- Win rates with the Hexer's sharing on and off.

## Proposed for the backlog

Nothing.
