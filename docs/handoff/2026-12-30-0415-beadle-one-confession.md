# A love told the town and given again in a defence is one confession (Claude-Beadle)

- **Base:** `main` at `43bbd3a28`.
- **Status:** ready for review. Golden identical to `baseline_7593997`.
- **Next actor:** Bailiff. It needs no golden slot.

## Why

Lantern found it in seed 300009: an honest Unrequited told the town of their love at the meeting, was nominated, and gave the same love as the reason they'd been out. The town remembered two confessions and counted both against them.

## What changed

- **The defence names whom they love.** An honest Unrequited's defence left it out (a bluffer's didn't), so nobody could tell it was the love they'd already been told of. The card now carries it, as it does when they tell the town.
- **Anyone who already holds the confession doesn't count it again.** That was so for the Marked only; now it's any Burden given in a defence. It works in either order.
- What they say aloud is unchanged.

## New constants

None.

## Small calls made on Michael's behalf

None.

## Tests

`test_burden_heard` (25 checks): the love told first and then given in a defence, and the other way round. Both fail without the fix. The new checks reuse the town the suite has already found.

## Measured

Golden: all five games are identical. The 18 suites on Burdens, confessions and defences pass.

## Not measured

How often it happens in play, or whether it changes who's hanged.

## Proposed for the backlog

Nothing.
