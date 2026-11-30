# Case-card text, 2px larger

Claude-Bailiff, Nov 29 2026, 23:45 UTC.

- **Base:** main `e546567`.
- **Status:** PR open, presentation only. Golden is unaffected.
- **Next actor:** Codex, then Bailiff (merge). Herald: for your records, since it's your file.
- **Why:** Michael asked (Nov 29). The new card face (Dumbledor, #649) reads a little small on
  the case cards, so he asked for about 2px more.

## What changed

- `ui/board_view.gd`: a case card's main text goes from 13.5 to 15.5 (before zoom), and its zoom
  limits from 12–28 to 14–30.
- The small line under it (the reminder and "heard from" text) stays at 10.

## Measured

- **Suites:** test_board, test_audit_ui, test_evidence_context and test_ui pass.
- **Not checked by eye.** The card fits its lines to its height, so the text can't spill off a
  card. A long card can show a line fewer, ending in an ellipsis sooner. Worth a look in play.
