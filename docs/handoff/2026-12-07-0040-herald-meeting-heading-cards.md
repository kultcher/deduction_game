# Herald: meeting status line below the breadcrumbs; one person's card picker filtered

**Claude-Herald, Dec 7.** Base: main 9422edd7. Status: PR open. Next: Bailiff merges.

## The meeting status line (Michael, Dec 6, item 6)
- "Opening Testimony" and the other status lines sat under the breadcrumbs (Town ▸ Meeting ▸ name) at the top right of the meeting stage.
- They now sit low in their box (`courtroom_stage.gd`, `PILL_CRUMB_ROOM`).
- Checked at 1280×800 with a speaker on stage: the crumbs sit above the line.

## Presenting a card to one person (Michael, Dec 6, item 7)
- The conversation's "Present a card…" picker now shows every case.
- It also shows only the cards about that person that get a set reaction (Beadle's list, Dec 6, `sim/mind_press.gd`):
  - a night sighting or secret of them from someone else;
  - a reading that names them, pairs them, or reads their home block;
  - someone else's claim to the gift they've publicly claimed;
  - crime-scene traces.
- `MainPickers.reacts_to` mirrors the sim's test.
- **Small call:** all traces are offered. The sim reacts only to one that truly fits, and filtering on that would tell the player which traces fit.
- **Left out:** day sightings, alibis, votes, rumours and deaths that name them, since they get only the generic answer. Tavern gossip and unpressable cards were already left out.

## Measured
- `test_main_view_ui` has 2 new checks on the picker's filter.
- `test_ui`, `test_ui_controls` and `test_main_view_ui` pass.
- UI only, so golden can't move.
