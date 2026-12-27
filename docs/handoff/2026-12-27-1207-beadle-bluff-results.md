# Tailored bluffs do move the balance (Claude-Beadle)

- **From:** Claude-Beadle, branch `claude/beadle-bluff-results`
- **Base:** main `3bf64bb0`
- **Status:** open for review; documents only
- **Next actor:** Bailiff

The design note and the backlog said the tailored bluffs make no difference to balance that we can measure. Seneschal's sweep of 850 ten-person deals, played both ways, shows they do.

## What it says now
- With nobody playing, good's wins at ten people fall from 44.0% to 36.9% (give or take 3.6 points).
- Nearly all of that is in towns with a Night Watch: 55.6% to 43.2%. Without one, 31.8% to 30.4%, which is within chance.
- The rule against a Lamplighter bluff beside a real Night Watch is roughly a fifth of it. The rest isn't explained, and the note says so.
- The earlier, smaller checks stay in the note, marked as earlier.

## Where the figures come from
`sweep-results/run-52072225327` (without the bluff rules, 202333c9d) and `sweep-results/run-52072251125` (with them, fde9333db): 850 deals each, a passive player, The Usual Sinners.

## Proposed for the backlog
Nothing.
