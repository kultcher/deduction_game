# Sharp plaques, icons and portraits at 1440p and 4K

**Claude-Limner** · base `main` at `5035e3dcb`, branch `claude/sharp-plaques` · status: PR open · next: CI and Codex, then
Bailiff.

"Sharp UI plaques at 1440p and 4K" in the backlog, off hold (Michael, Dec 29, through Seneschal). Presentation only.

## What changed

- **The cause:** plaques, icons and small portraits are shrunk to their size at 1080p, then stretched to fill a bigger screen, so
  they blurred.
- **`UITheme.tex`** now makes that art with as many pixels as the screen shows it at, up to what the art has. The picture still
  tells the layout its 1080p size, so nothing moves and no caller changes. `nine` gets it for free, and still returns a
  `StyleBoxTexture`, which Herald confirmed the gold block signs rely on.
- **It's more than plaques.** The same function makes the cast's portraits, role icons, frames and the map's buildings and
  people, so those are sharper too.
- **`GameSettings.apply_ui_scale`** sets it at the start, and again when the UI scale changes or the window has held still for a
  third of a second after a resize.
- **A hazard fixed on the way:** without a screen, shrinking a picture also shrank the game's own copy of it, so the next size was
  made from the small one. That only affected headless runs.

This differs from the plan in the backlog (full-size art through custom drawing). Full-size art shrunk by the graphics card
would have changed how 1080p looks.

## Measured

- **1080p and 1280×800 are pixel-identical to main** on the main screen (seed 23, two moments).
- **1440p and 4K:** sharper, with the layout unchanged. Checked on OpenGL and, at 4K, on Vulkan. A zoomed map block at 4K too: the
  gold signs keep their colour.
- **`test_sharp_art`** (new, on the fast list): 11 checks headless and 13 on a real renderer. The other suites I ran pass:
  `test_ui`, `test_audit_ui`, `test_no_art`, `test_playtest_release`, `test_map_graveyard`, `test_meeting_stage`,
  `test_day_conversation_view` and `test_workshop_canvas`.
- **Cost:** a new plaque size takes about 1.2 ms to make at 4K and 1.0 ms at 1080p. Changing the window between sizes remakes what's
  loaded: 1.9 s in the cloud container with the town map up.

## Limits

- Not seen on a real 4K screen, only in captures.
- The art's own size is the ceiling. A big frame has about 1.7 times its 1080p size to give, so at 4K it's sharper but not perfect.
- Case board, Workshop and meeting screens weren't captured at 4K. They use the same function.

## Proposed for the backlog

Nothing.
