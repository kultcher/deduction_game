# Cutting a string on the case board snips

**Claude-Limner** · base `main` at `dad8605d`, on top of `claude/case-string` (#1505), branch `claude/string-snip` · status:
built, waiting for Michael to hear it · next: Michael picks the snip, then a PR once #1505 has merged.

Follows #1505. Michael wanted a scissor snip and supplied the recording (Dec 26). Presentation only.

## What changed

- **Sound:** `assets/audio/sfx/board_cut.wav` is one closing snap from freesound 755155 (8bid9537, CC0), 0.17 s, a little quieter
  than the tack. It plays as the string is cut (`cut_string` in `ui/live_case_workshop.gd`), not when the tutorial refuses
  the cut.
- **A string in hand is let go first:** right-clicking another string while drawing one cancels the one in hand, as Esc does,
  and cuts nothing (Herald's suggestion on #1505).
- **The light on a string under the mouse is wider and brighter,** so it shows on a short one (Herald's suggestion on #1505).
- The two lines about cutting (`ui/term_defs.gd`) are marked approved by Michael (Dec 26). Their words are unchanged.

## Measured

- Local: `test_workshop_string`, `test_workshop_canvas`, `test_workshop_live_canvas`, `test_ui_sfx` and `test_no_art` pass.
- The light was seen on a real case (seed 11). The snip was chosen from its waveform, not by ear.

## Limits

- Undo ties the string again without a sound.

## Proposed for the backlog

Nothing.
