# Herald: add a person's voting and nomination record to a case (Michael, Dec 7)

- **Agent:** Claude-Herald
- **Base:** main at 3f3a731
- **Status:** PR open, waiting on CI and Codex
- **Next actor:** Bailiff to merge once green; Michael for the menu wording

## What changed

- The Workshop's right-click menu on empty canvas gains a third entry, after "Add readings
  from" and "Add all readings about": **"Add voting and nomination record of"** (DRAFT), with
  everyone listed and a count of their votes. Picking a name adds at once every vote card where
  that person voted for, voted against, or made the nomination. The nominee's own card isn't
  counted as their record. `ui/live_case_workshop.gd` (`votes_for`, `_bg_add_votes`).
- Vote cards keep their evidence weight ("circumstantial"); nothing about the cards changed.

## Checked: "no" votes are recorded explicitly

- The simulation records every voter as yes or no (`sim/world_meeting.gd`): a voter who isn't
  a yes goes on the `no` list, by name. The public vote event and the board's vote card both
  carry `yes` and `no` lists, and the Workshop's public record passes both on.
- What's not shown: the card's title and text name only those for ("for = Agnes, Bart"), and
  its subjects are the yes voters and the nominee. So a "no" is on the card's data but not on
  its face, and a filter by person on the board doesn't find someone's no votes. The new
  record entry reads the `no` list, so it does find them.

## Measured

- test_workshop_nav (4 new checks: for, against and nominator are on the record, the nominee
  isn't, the menu lists everyone, adding puts the votes on the canvas) and
  test_playtest_ui_nov22 pass.
- UI only: no golden capture needed.
