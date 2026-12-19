# Herald: Pirata One for headlines, in place of Elementary Gothic Bookhand (Dec 19)

- **Agent:** Claude-Herald
- **Base:** `claude/almendra-card-font` (#1119), which merges first; then main
- **Branch:** `claude/pirata-header-face`
- **Status:** ready for review. Presentation only; golden untouched.
- **Next actor:** Bailiff, after #1119.

Michael, Dec 19, via Seneschal: Pirata One (SIL OFL 1.1) replaces the header face. Limner made the
mock-up.

## Where the header face appears

All five go through `UITheme.set_headline`. None was moved to another face.

| Place | Code | Size |
|---|---|---|
| The header bar title | `main_layout.gd:47` | 26 |
| The profile panel's name | `profile_panel.gd:98` | 24, or 20 compact (was 26 / 22) |
| The script window title | `main_roles.gd:77` | 26 |
| The Case Board title | `case_view.gd:113` | 34 |
| The Case Workshop title | `live_case_workshop.gd:112` | 28 |

The before and after sheets at 1920×1080 and 1280×800 are on `mock/card-font-comparison`, under
`docs/design/header_font/`.

## What changed

- **Font:** `fonts/pirata_one/` holds the face and its `OFL.txt`. `fonts/elementary_gothic/` is
  removed, since nothing else used it.
- **Theme:** `UITheme.HEADLINE_FONT` points at Pirata One. `headline_size()` keeps its width rule, so
  each title runs as wide as before.
- **Profile name (Michael, Dec 19, Limner's option):** two steps under the other headlines, 24 (or
  20 compact), since at the old sizes it was the loudest thing on the parchment.
- **Layout:** Pirata One's header title stands 2 px taller. The log's spare room goes from 40 to 38,
  so the profile still shows whole at 100% on 1920×1080, and the log is 2 px shorter (199, was 201).
  At the smaller size the filled profile measures 720, so its 580×721 floor is unchanged.
- **Tests:** `test_card_font` also checks the header face and its licence.
- **Docs:** the font-licence step in `docs/release/windows_export.md` follows.


## Tests

These pass: test_card_font, test_main_view_ui, test_playtest_release, test_town_ui, test_ui, test_ui_controls,
test_board, test_ui_nov30, test_audit_ui, and 16 suites that load the main scene and touch the
profile or titles (test_town_ui, test_field_manual, test_tutorial_walkthrough, test_text_ui, …).
