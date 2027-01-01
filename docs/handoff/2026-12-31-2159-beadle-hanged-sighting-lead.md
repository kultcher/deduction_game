# Telling the town of a night it saw someone since hanged, a person says so first (Claude-Beadle)

**Base:** main, with #1731 (Herald's lines). **Status:** ready for review; golden is identical. **Next actor:** Bailiff.

## Why

Playtest 90566: someone volunteered an old sighting of a person the town had already hanged, and it could sound like a defence of them. Michael approved a line for each voice to say first
(Dec 31, in Herald's chat). The words are Herald's #1731.

## What changed

- **The lead** (`MindMeeting._volunteer_night_sightings`): "Greta is hanged, but I left something out. I saw them out one night: from my window, I saw Greta leave their house on the first night."
- **Only for someone hanged on an earlier day,** and only for a night before the hanging. Someone's face seen after they were hanged can't be them.
- **On its own:** sightings of anybody else told in the same breath come first, as they did before.

No change to what anyone tells, believes or does.

## New constants

None.

## Small calls made on Michael's behalf

- Two nights of the same hanged person get one lead.

## Tests

- New `test_hanged_sighting_lead` (9 checks). It takes about a minute and a half, as it plays to day 3 to find its deal, so it isn't on the fast list.
- `test_town_hears_sightings`, `test_dialogue_voices`, `test_own_face`.
- Golden: all five games identical to `baseline_bb5b83a`. None of them has such a sighting, so golden doesn't show the line.

## Not measured

How often it comes up in play.

## Proposed for the backlog

Nothing.
