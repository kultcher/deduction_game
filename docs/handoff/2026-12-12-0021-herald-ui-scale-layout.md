# Larger UI scales: the layout gives way, and 110% and 125% are offered

**Claude-Herald** · base `f9c2b8ef` (main) · branch `claude/ui-scale-layout` · status: PR open ·
next actor: Bailiff (review, merge)

BACKLOG "Larger UI scales: a layout that shrinks or scrolls" (Michael, Dec 11) [decided].

## What changed and why

- **The town profile scrolls when the screen is short** (`ui/main_layout.gd`). The profile now
  sits in a `ProfileScroll` container. `_fit_profile` keeps the column at the panel's full height
  (721) whenever the screen has room. Below that it gives way down to 300 px and scrolls, and
  the log keeps at least 40 px above its 160 px floor. The 40 was chosen so the 100% layout at
  1920×1080 stays exactly as before.
- **Settings offers 110% and 125%** (`ui/game_settings.gd`), labelled plainly "110%" and
  "125%". The layout's floor is now about 1446×618, inside the 1536×864 that 125% leaves on a
  16:9 screen.
- **Windows fit the screen** (`popup_fitted` in `main_layout.gd`): the script window
  (1160×960), Notes and Apparatus shrink to the logical screen when it's smaller than their
  designed size, and grow back when it isn't. Before this, the script window ran off a 720p
  screen at 125%.
- **The pinned script panel undocks when it can't fit** (`main_roles.gd` `dock_fits`). Docked,
  the top row wants about 1808 px, more than 110% or 125% leaves. In that case the script
  shows as its window and stays pinned. If the scale goes up while it's docked, it moves to
  the window.

## Measured (xvfb, opengl3, a 7-NPC case)

| Window, scale | Profile column | Log | Notes |
|---|---|---|---|
| 1280×800, 100% | 721 (whole) | 321 | identical to main |
| 1280×720, 100% | 721 (whole) | 201 | identical to main |
| 1280×800, 110% | 721 (whole) | 211 | |
| 1280×720, 110% | 624, scrolls | 199 | |
| 1280×800, 125% | 602, scrolls | 200 | |
| 1280×720, 125% | 506, scrolls | 200 | |

Screens checked by screenshot at 125% on 720p and 1280×800: the town, the script window
(fitted), the pinned panel (falls back to the window), Apparatus, Notes, the case board, and the
Workshop (fits, a little crowded). **Not checked at 125%:** the new-case screen, the reveal and
final screen, the tutorial overlays, the Field Manual.

`tools/test_playtest_release.gd`: every offered scale's layout floor fits 1920×1080; 125% is
offered; the profile is whole at 100% on 1920×1080 and gives way on 1536×864. Presentation only;
golden not run (presentation lane).

## Proposed for the backlog

None.
