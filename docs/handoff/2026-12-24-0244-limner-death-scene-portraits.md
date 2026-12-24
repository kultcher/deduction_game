# Sharp portraits in the death scenes

**Claude-Limner** · base `main` at `1a8aea48`, branch `claude/death-scene-portraits` · status: PR open
· next: CI and Codex (or a stand-in review), then Bailiff (merge). No other lead needs to review it.

Michael (Dec 24): the portraits in the death scenes "look noticeably low-res compared to the rest of the game's
assets". The hanging took the small 440 px portrait, halved it, and stretched it to nearly two-thirds of the screen's
height. The same fault was fixed in the end-of-case reveal earlier, but not here. The demon kill's torn face had a
milder case. Presentation only.

## What changed

- **`assets/art/portraits_large/`** (new, 15 files, 2.5 MB): the same head-and-shoulders picture as
  `assets/art/portraits/`, at full size (about 790x925). `tools/art/small_portraits.py` now writes both; the small
  ones come out byte-identical.
- **`ui/vn_portraits.gd`, `large(id)`:** loads one, and falls back to the small portrait.
- **The hanging** (`ui/pacing/pacing_overlay.gd`) shows it. The framing is the same.
- **The demon kill** (`ui/fx/kill_wheel.gd`): the victim's torn face is cut from it, at 576 px instead of 256. The
  faces on the wheel use the whole small portrait instead of half, with mipmaps so they don't shimmer as they turn.
- **`ui/fx/execution_mark.gd`:** the tear was seeded from the picture's path, which was always empty, so everyone tore
  the same way. A real path would have changed that, so the seed is now fixed to the tear Michael has already seen.
- **`tools/test_kill_wheel.gd`:** checks that both scenes get full-size art.

## Measured

- Both scenes captured at 1920x1080 before and after: same framing and same tear in the hanging, visibly sharper.
- Local: `test_kill_wheel` (60 checks), `test_pacing`, `test_ui_sfx`, `test_execution_aftermath`,
  `test_grim_reveal` and `test_daily_guess` pass.
- Making the torn face took 45 to 77 ms in this container, against 20 ms before. It happens once, as the wheel appears.
- No golden capture run locally, as no game logic changed. CI runs it, because `tools/art/` changed.

## Limits

- On a 4K screen the hanging still enlarges the art about 1.5 times, because the original paper portraits are 1024x1536.

## Proposed for the backlog

- None.
