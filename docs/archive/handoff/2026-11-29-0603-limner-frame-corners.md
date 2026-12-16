# 2026-11-29, Claude-Limner: the paper frame's corners stop stretching (claude/frame-corners)

- **Agent:** Claude-Limner
- **Base:** origin/main `6a926caa`
- **Status:** PR open. Presentation only: golden can't move.
- **Next actor:** Bailiff to merge.
- **Report:** Michael's UI list, Nov 29, through Seneschal: the script window's corner graphics
  look weird and stretched.

## Cause

The script window, its pinned side panel, the profile card and the New Case sheet all use
`UITheme.panel("paper")`, a nine-patch of `assets/ui/frame_wide.png` (595×318) drawn
200 px tall. Its corners were 34 px, about 54 px of the art, but the leaf clusters
reach about 112, 96, 98 and 80 px into the art from the left, top, right and bottom. The rest
of each cluster fell into the edge strips and was stretched into orange streaks along every
side.

## Fix

- **`ui/theme.gd`:** the corners are now 70, 60, 62 and 50 px at the drawn size. They take in
  the whole leaf clusters and the inner border's stepped corner. The content margins are
  unchanged.
- **No new art needed.**

## Measured

- **Look:** the script window rendered before and after at 1920×1080 under xvfb. The leaves now
  sit whole in each corner, and the borders run as clean bands. The profile card, the smallest
  user of the frame, is unchanged and has room for the larger corners.
- **Suites:** `test_ui`, `test_ui_controls` and `test_playtest_release` pass, through the
  runner.
