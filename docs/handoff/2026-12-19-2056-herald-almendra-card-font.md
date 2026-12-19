# Herald: Almendra for the case board's cards, in place of Dumbledor (Dec 19)

- **Agent:** Claude-Herald
- **Base:** main
- **Branch:** `claude/almendra-card-font`
- **Status:** ready for review. Presentation only; golden untouched.
- **Next actor:** Bailiff.

Michael, Dec 19: replace the card font. Dumbledor's GemFonts licence barred use in any product,
commercial or shareware. He picked **Almendra** (SIL OFL 1.1, Ana Sanfelippo) from Herald's and
Limner's comparisons (`mock/card-font-comparison`, and Limner's sheet).

## What changed

- `fonts/almendra/Almendra-Regular.ttf` and its `OFL.txt`, from the google/fonts repository. The
  export already packs `fonts/*.txt`.
- `fonts/dumbledor/` is removed, so it can't ship.
- `UITheme.CARD_FONT` points at Almendra. `card_font()` wraps it with standard ligatures off.
  Almendra joins "st" into a long-s "ſt" ("Conſtance"), which Limner caught; this also drops the
  "fi" ligature.
- The serif digit fallback stays. Almendra's old-style 1 reads as an I, as Dumbledor's did. The
  comments in `board_view.gd` and `docs/release/windows_export.md` follow.
- New fast suite `test_card_font`:
  - the face and its licence are in place, and Dumbledor is gone;
  - "Constance" and "first" shape one glyph per letter;
  - the raw face does join them, so the setting matters.

## Checked

- **The case board's statement cards in-game** at 1920×1080: clean, with the same line breaks as
  Dumbledor.
- **The "=" in card text** ("Warden = Greta / Odette?") now shows as a true equals sign, where
  Dumbledor drew it like a dash. It reads acceptably as "this gift = one of these people", so no
  change is proposed.
- **Suites:** test_card_font, test_board, test_audit_ui, test_evidence_context,
  test_selection_highlights, test_ui_nov30, test_ui and test_playtest_release pass.
