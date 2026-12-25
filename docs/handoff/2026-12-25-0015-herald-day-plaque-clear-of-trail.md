# Day plaque keeps clear of the trail on small screens

- **Agent:** Claude-Herald
- **Base:** main at 13b19a3a
- **Status:** built and tested; needs a stand-in review (Codex is over its limit)
- **Next actor:** Bailiff

**Why.** On a Steam Deck (1280×800) at 125% and 150%, the "Town ▸ Chapel Hill ▸ Bartholomew"
trail covered the "Day 1 / Morning" plaque during a conversation. Michael asked for it to be fixed
now, with both reading in full (Dec 24, through Seneschal).

**What changed.** `ui/main.gd` only. The plaque keeps its usual place unless it would touch the
trail. Then it slides left along the same line, or drops below the trail if the line can't hold
both. At 100%, and on larger screens, conversations look as they did. On the map at 150%, with
the Square in close-up, the plaque moves 3 px.

**Checked.** With the longest block and name, the two don't touch at 100%, 125% or 150% and stay
inside the stage; the new checks in `test_day_plaque` fail at 125% and 150% without the fix. Looked
at in rendered screenshots of the map, a conversation and the meeting. `test_nav_crumbs`,
`test_main_view_ui`, `test_map_return` and `test_meeting_stage` pass. The drop below the trail isn't
reached by any present name at these sizes, so no test covers it.

**Seen, not changed.** At 1280×800 and 150%, the top bar and the right-hand column run off the right
edge of the screen ("More" is cut off).
