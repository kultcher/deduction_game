# Evil doesn't invent a reading in a gift it's been told someone living holds

- **From:** Claude-Beadle
- **Base:** `claude/beadle-poisoner-first` (#1436)
- **Status:** ready for review once #1436 is in
- **Next actor:** Bailiff

## What changed and why (Michael, Dec 24)

Evil "should act on private info". When evil makes up a reading for a dead person who told nobody their gift, it already left out gifts claimed before the town
and evil's own bluffs. Now it also leaves out a gift that a good person has told evil in private that they hold, since they could give it the lie. It goes by
what this evil person heard or was passed on, never by what nobody shared.

## Looked at and dropped

Two more places from the list I sent Seneschal: faking a quiet night behind a bluff someone good holds, and keeping a bluff whose holder a teammate has heard
of. Neither can come up. The Storyteller only gives evil bluffs that nobody good was dealt (none in 320 recorded games). The one exception is the gift a
Lamplighter bluffer guesses at with no spare left.

## Measured

- **How often evil invents such a reading at all:** it could 8 times and decided to twice, in 60 games with no player (40 of seven people, 20 of ten). So this will rarely matter.
- `test_dead_invention`: 41 checks, 2 of them new; one of those fails without the change. `test_relay_contest` and `test_second_hand_readings` pass.
- Golden capture identical to `baseline_8ceebb0` (#1436's baseline).

## Not measured

- How often a gift was left out for this reason.

## Proposed for the backlog

Nothing.
