# Case board: no tray, and a thin bottom bar

**Agent:** Claude-Herald. **Base:** main with #1699. **Status:** PR open. **Next:** Bailiff. Golden is identical.

**What changed**
- **The tray of filed cases is gone** (Michael, Dec 29, through Seneschal): `ui/deduction_tray.gd` and all its uses.
- **The bottom bar is one row,** as tall as its buttons: Card List, Profile, Notes and Roles, then the filters in force and the card count. The board is
  102 pixels taller at 1920 × 1080. With many filters on, that row still wraps and grows.
- **Trace Solver and Whereabouts have no button there.** They open from the Workshop's Evidence Tools and from their own cards.
- **Filed cases no longer pin to the board** (Seneschal's call, Dec 30: only the tray could start it). This is its own commit, so it can come back alone.
  A case pinned in an older autosave loads as before and is left off the board.
- **"Connections" is removed:** `_show_connections` and `Live.connections` had no caller in the game.

**Where the tray's jobs went:** opening a filed case is the Workshop's Filed cases menu. Hiding, unhiding and deleting one are on its right-click menu in
the Card List, with Show hidden.

**Checked.** `test_ui`, `test_board`, `test_ui_sfx`, `test_ui_controls`, `test_tooltips`, `test_playtest_release`, `test_worker_reads`, `test_audit_ui`,
`test_workshop_regressions`, `test_trace_solver`, `test_location_solver` and `test_tutorial_walkthrough` pass. Looked at in renders at 1920 × 1080, and
at 1280 × 720 with the largest text (125%), where the buttons stay on one row.
