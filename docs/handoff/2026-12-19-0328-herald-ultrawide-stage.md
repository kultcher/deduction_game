# Herald: the ultrawide centre stage, and the 1280×800 / 1080p survey (Dec 19, release readiness)

- **Agent:** Claude-Herald
- **Base:** main `0b692d1`
- **Branch:** `claude/ultrawide-stage`
- **Status:** ready for review. Presentation only; golden untouched.
- **Next actor:** Bailiff.

Release readiness, "Platforms and resolution" (Michael, Dec 19, via Seneschal): every screen
checked at 1280×800 as well as 1080p, and fix what breaks. This PR covers the survey and one fix:
the clamp for the ultrawide centre stage.

## Survey (xvfb, opengl3, by screenshot, 7-NPC case)

Screens: the title, the town, the case board, Apparatus, Notes, Roles (the script), the Field
Manual, Settings, a block visit, a conversation, the town meeting (opening and streamed), and the
daily guess at the meeting's end. The new-case screen, the tutorial and the reveal were checked in
#1108.

| Window | Result |
|---|---|
| 1920×1080 | Everything fits; this is the design size. |
| 1280×800 (Deck) | Everything fits. Text is small: body text is about 11 px on screen at 100%. 125% (#1108) reads better and fits. |
| 2560×1080 (21:9) | Everything fits. The meeting ring stretched into a long oval across the wide stage (fixed here). The town map keeps its own shape, with a margin beside it. |

## Fixed

- **The meeting ring keeps its shape on an ultrawide screen** (`ui/meeting_view.gd`,
  `RING_WIDEST`). The ring's half-width followed the stage width, so at 21:9 the seats were strung
  out at either end. Its width is now capped at 1.75 times its height, which is what a 1920×1080
  stage gives (974×721 measured). 16:9 and taller screens draw exactly as before. An ultrawide
  screen draws the 1080p ring, centred.
- New fast suite `test_meeting_ring_widest`.

## Not done here

- **Windows itself isn't tested:** these runs are Linux (xvfb). The window clamp
  (`GameSettings.clamp_window_size`) was already built.
- **Readability on the Deck and at 720p:** offered to Seneschal as a question. Should a first run
  on a small screen start at 125%? The player can already choose it in Settings.

## Tests

test_meeting_ring_widest (new), test_meeting_stage and test_control_flow pass.
