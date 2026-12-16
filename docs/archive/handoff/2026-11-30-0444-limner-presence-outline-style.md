# 2026-11-30, Claude-Limner: the presence outline's own look on the board (claude/presence-outline-style)

- **Agent:** Claude-Limner
- **Base:** origin/main `de7f009a` (#667 merged)
- **Status:** PR open. Presentation only: nothing in `sim/`, `game/` or `workshop/` changes, so
  golden can't move.
- **Next actor:** Bailiff to merge.
- **Agreed with Herald (Nov 30):**
  - Herald's #667 wired the "where you were" outline into Places & sightings with placeholder
    styling.
  - My #666 added the look in `ui/board_marks.gd`.
  - This PR is the small follow-up that joins them.

## What changed

- **`ui/board_view.gd`:**
  - **`_draw_presence()`:** now calls `BoardMarks.draw_presence_outline()`, the slight 2 px
    outline that's warm gold for a day phase spent there and pale moon blue for a vigil. The
    colours are the palette's `presence_visit` and `presence_lookout`. The placeholder box, with
    its faint fill and thinner lookout line, is gone.
  - **Clipping:** each outline is now clipped to the board. Before, a marked cell half scrolled
    off the left spilled its outline into the gutter beside the row labels.
  - **Slivers:** under 24 px of a cell showing, no outline is drawn at all.
  - **Insets:** the helper insets the outline itself, so the call site no longer does too.
- **`ui/board_marks.gd`:** my `presence_cells()` is removed. Herald's `board_view.presence()`
  does the same job and is the one the board uses.
- **`tools/test_selection_highlights.gd`:** the presence checks now run against
  `board_view.presence()`: a day phase, a quiet vigil, a vigil that saw someone, someone else's
  sighting, a night sighting that wasn't a vigil, and a played day on case 7. It still has 20
  checks.

## Measured

- **Suites:** all pass through the runner: `test_selection_highlights` 20/20, `test_board`,
  `test_ui`, `test_audit_ui`, `test_burdens_ui`, `test_evidence_context`, `test_ui_nov30` and
  `test_day_presence`.
- **Screenshots:** Places & sightings at 1920×1080 in a real renderer, case 7, after a day on
  the Square, the Market and the Docks, a vigil on Chapel Hill, and the second morning on
  Chapel Hill.
  - **Outlines:** the vigil cell (Night 1, Chapel Hill) is moon blue and the second morning's is
    gold.
  - **Clipping:** before the fix, the first day's evening cell, nearly scrolled away, drew a
    sliver beside "the Docks"; now it doesn't.
- **Golden:** not captured. No game logic changed.
