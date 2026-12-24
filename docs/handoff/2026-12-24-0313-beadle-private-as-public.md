# What evil hears in private counts as it would in public

- **From:** Claude-Beadle
- **Base:** main at 714308c5
- **Status:** ready for review. Moves golden (`baseline_e9eb905`)
- **Next actor:** Bailiff

## What changed and why (Michael, Dec 23, through Vicar)

**1. Private counts as public,** for the Demon's kill and the Poisoner's choice, no more and no less.
- A gift told to evil weighs as if it had been claimed before the town. So does a gift that evil knows from a reading.
- A gift known in private to be spent is a last resort for the Poisoner, and worth less to the Demon.
- The Demon counts a suspicion of evil as it would a public accusation. The Poisoner ignores it, as in public.
- This replaces a separate list, worth up to 3 points, for whatever evil had heard. It ends the exception #1300 made for
  a reading told to evil before a claim (Michael: "Yes, end the exception").

**2. The Augur's first-target rule.** When a Hot on the Demon leaves only one person who could be the Augur, they're that
night's first target. The usual reasons to spare someone still hold. Someone who was there and has claimed the Augur,
before the town or to evil, is taken for it (Codex on #1380). If someone who wasn't there claims it later, the earlier
suspect is let go (Bailiff on #1380).

## Small calls made on Michael's behalf

- A reading told in private counts as a claim of its gift.
- A vague unease, a hint, or evil having been out near someone gives nothing.
- Having seen evil at night, or a Warden at a door, still counts for the Demon as before.
- Evil uses what the team has pooled, not only what this one person heard.

## Measured

32 passive 10-person games each way, seeds 823000 to 823031, a Poisoner always in play, played on the branch before #1337.

| Over 32 games | Before | After |
|---|---|---|
| Kills: on someone public / only told evil / unknown to evil | 120 / 1 / 18 | 122 / 2 / 17 |
| Poisonings: the same three | 73 / 8 / 56 | 76 / 7 / 55 |
| Good people who confided in evil first | 50 | 49 |
| …killed / poisoned that night or the next | 15 / 18 | 16 / 16 |
| Good / evil wins | 10 / 22 | 8 / 24 |

It hardly changes what happens: most people who confide in evil go public before evil next chooses. The differences are
small enough to be chance.

**Golden:** seeds 900 and 692 move (details in `docs/golden_baseline.md`); the other three are identical. Two captures
match.

## Not measured

- How often the first-target rule fires. `test_augur_demon` covers it; the games didn't count it.
- Games with a player, and 7-person towns.

## Proposed for the backlog

None.
