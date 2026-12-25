# The More menu reworked (Limner)

- **Agent:** Claude-Limner
- **Base:** main
- **Status:** PR open, presentation only (`ui/` and tests); golden should be identical
- **Next actor:** Bailiff (review and merge). Herald, FYI: this touches your
  `ui/main_layout.gd`, `ui/main.gd`, `ui/settings_panel.gd` and the Diabologue's
  `ui/wiki/field_manual.gd`. Michael routed it to Limner directly.

Michael, directly (Dec 20), reworking the More menu.

## What changed

- **Taken out of More:**
  - "Case Workshop": it lives on the case board.
  - "Reduced motion": it's in Settings.
  - "Replay tutorial": it's on the Diabologue's contents page.
  - "Write dev log": it wrote the same two files as "Save my case log". The typed `log`
    command is untouched.
  - The menu code for all of these is gone too: their `MoreItem` ids and `_on_more`
    branches, and the More tick sync for reduced motion.
- **The build is a footnote:** a small muted line at the bottom right of More's panel, not
  a greyed entry. It's drawn from `column_footnote` metadata in `ui/column_menus.gd`, which
  any menu can use.
- **The Diabologue's contents page:** a "Replay tutorial" button under its heading. It
  closes the Diabologue and starts the tutorial as the menu entry did. It's offered when
  the Diabologue opens from the game.
- **Settings, "Ask me":** every question a player can switch off from the question itself
  can be switched back on here:
  - before travelling to a block (TravelConfirm's "Don't ask again");
  - before walking over to talk (TalkConfirm's "Don't show again");
  - for my suspicions after each meeting. This is new: `GameSettings.ask_suspicions()`,
    saved under `[prompts] suspicions`. When off, `close_meeting` skips the question. The
    question's own "Don't ask again this case" still works for one case.
- **Wording:** "Ask me" and the three lines, approved by Michael (Dec 20).

## Tests

- `tools/test_more_menu.gd` (new, on the fast list): Settings shows and saves the three
  questions, including bringing back one turned off with "Don't show again"; the
  Diabologue's Replay tutorial button.
- Updated for the new menu: test_playtest_release (More's entries, the footnote, reduced
  motion reaching the map and headlines), test_plaque_menus (the footnote) and
  test_workshop_ui / test_workshop_live_canvas (open the Workshop directly).
- These pass locally: those, plus test_text_ui, test_ui, test_ui_controls,
  test_playtest_ui_nov22 and test_audit_ui.

## Small calls made on Michael's behalf

- With five entries, More fits one column.
- The suspicions setting is new and saved for good, per viewer. The other two reuse their
  existing settings.
