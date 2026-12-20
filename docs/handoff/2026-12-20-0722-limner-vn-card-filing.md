# The conversation's card tag: its look, and filing it away

**Claude-Limner** · base: Herald's #1160 (`claude/vn-card-icon`, the static card tag, option A), on `main` at `638c9cde` · status: PR open; timing approved, flight path per Michael's sketch (Dec 20, via Seneschal) · next: Bailiff, merging after #1160

## What changed

Michael (Dec 20): a card icon in the conversation window when a line files a card, then a
"filed away" animation. Herald built the static tag in #1160. The split is as before: layout and
wiring are Herald's, look and motion are Limner's.

- **Look** (`ui/day_conversation_view.gd`, `_build_card_tag`):
  - a soft shadow under the card stack, down and to the right, so it sits on the paper;
  - it's the card's own paper texture, darkened, with no shader.
- **Landing** (`ui/fx/card_filing.gd`, `land`):
  - the card is set down with a quick settle from a touch larger, 0.18 s;
  - with reduced motion it fades in instead.
- **Filing** (`ui/fx/card_filing.gd`, `file`):
  - when the line moves on, a copy of the card lifts, then flies to the top bar's **Case board**
    button, shrinking and squaring up as it goes;
  - the path follows Michael's sketch (Dec 20): it swings out to the right, toward the townsfolk
    column, turns up fairly tightly, then runs long and nearly straight up and to the left. It's a
    cubic curve with its first control point well out to the right of the start, and its second
    near the straight line close to the end, so the bend comes early;
  - each flight varies a little: how far it swings out, where the turn sits, and the angle it
    leaves at. The variation comes from its own random generator, never the game's random stream;
  - a fan of up to three cards files as three copies, a moment apart, each swinging wider than
    the one before, so they don't share a path. The front card rides on top;
  - the button glows warm as it arrives;
  - the flight takes about 0.6 s;
  - the copy flies on its own canvas layer, above the conversation and below the headlines, so it
    finishes even when the conversation closes under it;
  - with reduced motion the copy fades where it is, and the button still glows.
- **When it files** (approved by Michael, Dec 20): when the next line arrives, or when the
  conversation closes.
  - This keeps Herald's tooltip, the card's own line, usable for as long as the line is up.
  - The alternative, filing after a short hold, would take the card away before the player could
    hover it.
- **Wiring** (small, in Herald's files):
  - `main.case_board_button` keeps the top bar's button;
  - `conversation_view.file_target` returns it.

## Cost

- **CPU:** one tween while a card lands or files.
- **Draw:** during a flight, one copy of the tag: four textured rects and two labels.
- **When nothing is happening:** nothing is added.

## Measured

- `test_card_filing` (new, 21 checks, about 12 s, on the fast list). It also checks the path's
  shape (out to the right, the bend early, a nearly straight run in), the variation (no two paths
  the same, none wild), and a fan of three on separate paths with the front card on top. It builds on a real deal's
  board card, filed beside a line as `GameBoard._facts` emits it, and checks:
  - the landing and its shadow;
  - the flight's target and arc, and the copy shrinking on its way and gone on arrival;
  - filing on close;
  - reduced motion.
- Passing locally: test_card_filing, test_day_conversation_view (Herald's checks still hold, since
  the next line files the card), test_ui_controls, test_main_view_ui.
- Mock-up: a 1080p capture at 30 fps (`--fixed-fps 30`), as a GIF.
