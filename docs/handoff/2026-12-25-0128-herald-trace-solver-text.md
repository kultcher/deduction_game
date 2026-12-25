# Trace Solver: unlit traces can be read

- **Agent:** Claude-Herald
- **Base:** main at 00dfb1cc
- **Status:** ready for review (Codex is over its limit, so a stand-in)
- **Next actor:** Bailiff

**Why.** In the Trace Solver, a trace the player hadn't lit showed its picture but no readable words: the lettering was the
theme's dark ink on a near-black cell. Found while rendering the panel for the Maniac plan.

**What changed.** The cells' lettering is now paper-coloured whether lit or not (`ui/trace_solver_panel.gd`). Nothing else on the
panel changes.

**Checked.** `test_trace_solver` has a new check that unlit words stand out from their cell; it fails without the fix.
`test_playtest_dec22_ui` passes. Looked at on screen at 1280×800 and 125%.
