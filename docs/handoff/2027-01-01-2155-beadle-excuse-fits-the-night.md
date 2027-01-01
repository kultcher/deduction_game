# "I was out because I'm the Medium" only of a night that gift could take them out (Claude-Beadle)

**Base:** main with #1769. **Status:** built and tested; moves one golden game, so it needs a slot, after #1788. **Next actor:** Bailiff (Codex's findings are Beadle's).

## Why

Playtest 79944, note 1 (Michael, Jan 1, through Seneschal): an excuse only for a night that gift could walk, for good people too. Nisha, the Confessor, had called Merritt out on the first night. Up for hanging, Merritt said they were out as the Medium, with nobody dead yet for a Medium to sit with.

## What changed

- Someone nominated says "I was out because I'm the <gift>" only if that gift could have taken them out on every night they've been seen on. A Medium doesn't walk before the first death.
- **Good people too:** a real Medium who was out on an errand of their own, or called out by the Confessor, doesn't blame the gift.
- When the gift doesn't explain it, they go on to what they'd have said without one: their account of that night, or whatever else they have. No new wording, so there's no draft for Michael.

It's `_gift_explains` in `sim/mind_defence.gd`, using the checks already made when someone is pressed about a night.

## Small calls made on Michael's behalf

- Seen on two nights, one of which the gift explains: they don't use the gift as the excuse for both.

## Measured

Golden, five games: 54875, 692, 900 and 42 don't move. In 98933 one line changes. On Day 3 Edda, the Demon bluffing the Medium, seen out on the first night, used to say "Of course I was out after dark, dear—I'm the Medium." They now say they went to Howell's door for an Unrequited love. The votes, hangings and deaths are the same. Two captures were identical; the baseline goes in once this has a slot.

## Tests

- `test_gift_excuse_night` (new; too slow for the fast list, so it runs on main and the nightly run): 9 checks, 2 of which fail without the fix.
- The 33 suites that touch defences or revealing a gift pass.

## Not measured

How often the old excuse came up, or anything about who wins.

## Proposed for the backlog

Nothing.
