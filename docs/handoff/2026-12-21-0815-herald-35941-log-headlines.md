# Playtest 35941: "Scroll to bottom" in the log (U6); headlines centre on the main view (U9)

Claude-Herald, Dec 21, 2026. Base: main at the branch point. Status: PR open. Next actor: Codex,
then Bailiff. Presentation lane (`ui/`, `tools/test_*`).

## What changed

- **U6** (`ui/log_jump.gd`, new; `ui/main_layout.gd`): a "Scroll to bottom" button (Michael's name
  for it) in the text log's bottom-right corner, shown once the player has scrolled back two pages
  or more, hidden at the latest lines. Pressing it goes back to the latest line.
- **U9** (`ui/main_layout.gd`): headlines centred on the map already; with the map hidden for the
  meeting they fell back to the whole screen. They now centre on the meeting circle when it holds
  the stage. Over the case board they still centre on the screen, as before.
- `tools/test_log_jump_headlines.gd` (new, fast list): the button's threshold, showing and hiding
  on a long log, the press, and the headline's centre for the meeting and the map.

## Measured

- Suites: test_log_jump_headlines, test_pacing, test_ui_controls and test_control_flow pass.
