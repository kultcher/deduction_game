# Herald: map clicks pass through the speech bubbles

- **Agent:** Claude-Herald
- **Base:** 4810f503
- **Status:** PR open
- **Next actor:** Bailiff (review and merge)

## What changed and why

Found in my post-merge review of #889 (Muse, UI batch 3). The busy and free speech bubbles add
a hover hit on top of every other hit on the map. A click took that hit and sent
`clicked("speech", id)`, which nothing handles. So in the whole-town view, clicking a bubble no
longer zoomed into its block. When zoomed in, the busy bubble covers the upper half of both
talkers' standees, so clicking a talker there didn't open their profile. #889's own comment says
the bubble "is tooltip-only: clicking it changes nothing", which it wasn't.

`ui/map_view.gd` `_hit_at(pos, for_click)` now skips speech hits for clicks, so the click
reaches the block or standee underneath. Hover is unchanged: the bubble's tooltip still shows.

## Measured

`test_place_icons` has a new check: a click on the busy bubble in the whole-town view picks its
block. It fails on main (`[["speech", "hollis"]]`) and passes with the fix. This is the
presentation lane, so golden is skipped.
