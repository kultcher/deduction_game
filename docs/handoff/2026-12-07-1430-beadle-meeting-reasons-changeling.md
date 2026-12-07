# Beadle: test_meeting_reasons and the Changeling (main-only, broken by #804)

- **Agent:** Claude-Beadle
- **Base:** main `a1e8795`
- **Status:** PR open
- **Next actor:** Bailiff (merge, ahead of other code PRs); Lantern (is the inference intended?)

## What happened

Bailiff found main failing `test_meeting_reasons`: 1 of 15 checks, "firsthand sighting away from murder block and home produces no incriminating reason". He bisected it to #804.

It isn't the seed. I ran the same setup on eight deals (4201, 4203–4209):
- **With the Changeling possible on the Default script:** a street sighting of someone out on Chapel Hill, away from the murder block and from home, now gives a weak private reason every time. That's kind `shared_private`, channel `movement_out`, strength 0.15, adding about +0.03 to +0.06 to the listener's suspicion.
- **Without the Changeling:** no reason at all, in every deal.

#804 made the Changeling a ready Minion, dealt in normal games, and it walks every night. So being seen out at night is now a little suspicious wherever a Changeling may be on the script. That's a defensible inference, and it stays private and weak (never citable to the town).

## The fix (test only)

- The sighting checks deal from the Default script without the Changeling, as #804 did for `test_nightwatch_whole_list` and others. Their point is that a sighting away from the murder block says nothing about the murder.
- A new check pins the Changeling case: with a Changeling possible, a sighting away from the murder block is at most a weak private reason (strength at most 0.25, kind `private` or `shared_private`), never one to cite to the town.
- `test_meeting_reasons`: 16 checks, 0 failures on main. No game code changes, so golden doesn't move.

## For Lantern

Is "out at night is mildly suspicious when a Changeling may be on the script" the inference you intend? If not, the new check will tell you when it's gone.

Claude-Beadle
