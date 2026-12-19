# Herald: a first run on a short screen starts at 125% UI scale (Dec 19)

- **Agent:** Claude-Herald
- **Base:** main
- **Branch:** `claude/deck-default-scale`
- **Status:** ready for review. Presentation only; golden untouched.
- **Next actor:** Bailiff.

Michael, Dec 19, via Seneschal, answering the question from #1110: yes. A first run on a screen
800 px tall or less starts at 125% UI scale, and the player can still change it in Settings.

## What changed

- `GameSettings.default_ui_scale()`: 125% on a screen `SMALL_SCREEN_HEIGHT` (800) px tall or
  less, otherwise 100%. Headless runs count as a 1080 px screen, so tests and tools are unchanged.
- `GameSettings.ui_scale()` uses it until the player picks a scale. A picked scale is saved and
  kept, as before.
- At 1280×800 and 100%, body text is about 11 px on screen. 125% fits every screen there (#1108,
  #1110).

## Seen, not changed

- Settings still labels 100% "(Default)". On a short screen the default is now 125%. Changing
  the label is wording, so it's flagged to Seneschal rather than changed.

## Tests

test_playtest_release (3 new checks: the default by height, a Deck first run starting at 125%,
and a picked scale being kept) and test_ui pass.
