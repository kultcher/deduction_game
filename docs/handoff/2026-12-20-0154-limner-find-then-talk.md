# Find, then talk (Limner)

- **Agent:** Claude-Limner
- **Base:** main at b3c7a26
- **Status:** PR open, presentation only (`ui/` and tests); golden should be identical
- **Next actor:** Bailiff (review and merge). Herald, FYI: this touches your
  `ui/main_actions.gd`, `ui/profile_panel.gd` and `ui/tutorial_steps.gd`. Michael routed it
  to Limner directly.

Michael, directly (Dec 20), the first step towards one flow for every interaction.

## What changed

- **The first person in town is chosen in the profile at the start of a case**
  (`ui/profile_panel.gd`): the first living one. This undoes Nov 29's empty pane, at
  Michael's direction. When nobody has been clicked this phase, the person action follows
  whoever the profile shows.
- **Find, then talk** (`ui/main_actions.gd`), before you've chosen where to spend the phase:
  - From the town, the person action is **"Find <name> at <block>"**. It only zooms to their
    block and commits nothing.
  - On their block, it becomes **"Talk to <name>"**. That walks you over and asks first, as
    before (TalkConfirm, Michael, Nov 29).
  - From another block's close-up, "Find" zooms to theirs.
  - After you've moved, nothing changes: talks are offered at your spot.
- **Speech bubbles** (`ui/map_view.gd`, `FREE_DROP` and `BUSY_DROP`):
  - The free-to-talk bubble sits lower, just over the head. The standee art leaves headroom,
    so it floated.
  - The busy bubble sits higher, so it only nips the tops of the talkers' heads.
  - Michael: a little overlap is fine.
- **Tutorial** (`ui/tutorial_steps.gd`): the Agnes and Hollis steps enable "Find <name>" as
  well as "Talk to <name>". Without it, Find would be greyed out and the step stuck.

## The warning dialog (Michael asked if it was lost)

It's still there and still asks: test_ui's "first it asks (Michael, Nov 29)" check passes.
It's skipped in three cases:
- you've already chosen your block;
- the person has no block to walk to;
- "Don't show again" was ticked once.

That last setting is saved in the viewer's settings, and nothing in the game turns it back
on. If Michael ticked it at some point, it would look lost. Clearing `[talk] skip_confirm`
in `user://settings.cfg` brings it back. A reset in Settings would be a new option, so
that's his call.

Separately, a click on a spot of a zoomed-in block before committing goes straight there,
with no question. That's by design: "Click a spot on the block to go straight there".

## Tests

Updated for the new flow:
- test_ui and test_ui_controls press Find, then Talk;
- test_playtest_ui_nov22 and test_main_view_ui check the first person is chosen, not an
  empty pane.

These suites pass locally: test_ui, test_ui_controls, test_main_view_ui,
test_playtest_ui_nov22, test_control_flow, test_place_icons, test_tutorial_controller and
test_tutorial_walkthrough.

## Small calls made on Michael's behalf

- "The only option visible from a zoomed-out view" is read as: zoomed out, the person
  action is Find, never Talk. The Examine and Wait buttons stay.
- The first living person is chosen if the first has died.
- A new phase still clears the click. The profile keeps showing whoever it showed, so the
  Find button follows them.
