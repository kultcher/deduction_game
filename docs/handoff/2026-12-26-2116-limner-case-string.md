# The Workshop's links are string and tacks

**Claude-Limner** · base `main` at `dad8605d`, branch `claude/case-string` · status: PR open, approved by Michael from
stills · next: CI and Codex, Herald's review, then Bailiff.

Michael (Dec 26): "can we try making the case workshop evoke the 'red string case board' more?" They asked for textured
string that sags, follows the cursor, and tacks to the board, then chose dyed string on cork, and the tack sound.
After seeing it: "The board looks good, and right clicking a string to cut it makes sense." Presentation only.

## What changed

- **`ui/workshop_string.gd`** (new) draws the board and links in code, with no picture files, so the version without AI
  art shares it:
  - Twine that sags between tacks, more over a wider gap. Gold, red and teal mean what they did. Arrows and labels stay.
  - Tacks sit on the cards' edges and corners, clear of their words and icons.
  - The string in hand swings behind the cursor. A finished link is tacked down and bounces until it's still. A refused
    or cancelled one falls away.
  - Only a link made by hand is animated. Undo, another tab or a filed case shows its strings at rest.
  - Reduced motion: the string hangs still and the tack is simply there.
- **`ui/workshop_canvas_view.gd`** hands it the links. While a link is in hand, moving the mouse no longer redraws the
  cards. Labels shrink a little when the board is zoomed far out.
- **Right-clicking a string cuts it** (`cut_string` in `ui/live_case_workshop.gd`). The string lights up under the mouse,
  and its two ends fall from where it was cut. Undo ties it again. Both cards stay. A right-click on a card, or on bare
  cork, does what it did before. While the tutorial is guiding the Workshop, cutting follows its rules.
- **Draft wording for Michael:** the tooltip "Right-click to cut this string." and, in the shortcuts and the guide page,
  "Right-click a string: cut it".
- **Sound:** a link plays the board's tack, timed to the tack going in. The knot clip (`board_link.wav`) is removed.
- **`tools/test_workshop_string.gd`** (new, on the fast list). `DESIGN.md` and `docs/audio/sfx_catalog.md`: their entries.

## Measured

- Seen on a real case (seed 11, 10 people, day 3), with "contradicts" and "could explain outing" links added by hand to
  show every colour, at 0.35, 0.86 and 1.5 zoom, and on film drawing and tacking a link.
- Nothing runs while the board is still. While a string moves, drawing the links took about 1.4 ms a frame for 14 and
  2.8 ms for 28 in this container, measured before the string had its dark edge. The graphics card's side isn't measured.
- A cut was seen on the same case, hovering and falling. `test_workshop_canvas` links two cards in the real Workshop,
  cuts the string and undoes it.
- Local: `test_no_art`, and all 52 Workshop, canvas, tooltip, sound and credits suites, pass.

## Limits

- Cutting makes no sound of its own yet.

## Proposed for the backlog

Nothing.
