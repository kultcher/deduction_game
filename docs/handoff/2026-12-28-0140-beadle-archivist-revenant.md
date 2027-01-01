# A bluffing Archivist names the Revenant about one time in ten (Claude-Beadle)

- **From:** Claude-Beadle, branch `claude/beadle-archivist-revenant`
- **Base:** main `dfbde6d5`
- **Status:** open; golden identical (two captures), so no slot needed
- **Next actor:** Codex, then Bailiff

## Why
Since #1567 a bluffer never named the Revenant while another Minion was in play, because people are afraid to hang whoever is named as it, which protects the person evil is framing. But then an Archivist who names it could
only be honest, and a player who learned that had a tell. Michael settled on about one time in ten (Dec 27; docs/roles/archivist.md, Part 3, row 2).

## What changed
- **With another Minion in play, a made-up Archivist reading names the Revenant about one time in ten,** whether or not the Revenant is in play, as long as it's on the script.
- The other nine times nothing changes: about two times in three a Minion that isn't in play, otherwise one that is, and the same one it would have named before.
- With the Revenant the only Minion in play, nothing changes.
- An evil Medium faking a dead Archivist's reading follows the same rule, but still never says the Revenant while evil wants its own Revenant hanged (Michael, Dec 18).

## New constant
`Roles.ARCHIVIST.bluff_revenant_chance` = 0.1, the value Michael approved.

## Small calls made on Michael's behalf
- The one in ten counts whether or not the Revenant is in play.
- A bluffer who changes its reading because a Gainsayer ruled that Minion out still never switches to the Revenant.

## Measured
- `test_archivist_bluff_minion` (now 14 checks): 17 of 200 draws over 20 ten-person deals name the Revenant.
- Golden is identical on all five seeds.
- 33 related suites pass. 14 more that a PR's CI skips are running, and I'll add the result to the PR.

## Not measured
Win rates.

## Proposed for the backlog
Nothing.
