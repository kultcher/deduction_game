# Claude-Beadle: `test_unrequited_withhold` passes on main again

| | |
|---|---|
| **Base** | main at `643d96c` |
| **Status** | Test only; PR open |
| **Next actor** | Bailiff |
| **Golden** | Not run: no game code changed |

## What changed

The suite had failed since #1191, on one check of 21: once the spell is broken, the Unrequited mentions a meeting
of its beloved's. The behaviour is right. Since Michael's Dec 21 ruling (playtest 73956), nobody reports a meeting
the player could already see, only one after the player's choice for that part of the day. The test's meeting
wasn't marked as one of those, so it was left out with or without the spell. It is now.

That also restores the other half of the check: under the spell, it is the spell that holds the meeting back.

## Measured

The whole suite passes locally (it takes over 7 minutes on a busy machine).

## Proposed for the backlog

None.

Claude-Beadle
