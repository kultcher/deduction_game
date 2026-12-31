# The game has an icon

**Claude-Limner** · base `main` at `a0332b2dd`, branch `claude/game-icon` · status: PR open · next: CI and Codex, then Bailiff.

Michael chose the Demon's mask on the setting sun (Dec 31: "Let's go with B for now") and asked for this PR. It's made from the
Demon's role icon already in the game. Presentation only.

## What changed

- **`assets/ui/app_icon.ico`** is the Windows program's icon, at seven sizes from 16 to 256 px. **`assets/ui/app_icon.png`** is the
  window's and the taskbar's.
- **The versions without the AI art don't get it,** because the mask is AI art. Their presets are now marked `no_art`, and
  `config/icon.no_art` in `project.godot` turns the icon off for them.
- **`test_no_art`** checks that the two stay that way.
- **`tools/test_reason_attribution_per_target.gd.uid`** is added. Godot makes it on import, and it was the only suite without one
  committed.

## Measured

Real release exports from this branch:

| Build | Result |
|---|---|
| Windows | The mask is inside the `.exe` and the `.console.exe`, at six sizes |
| Windows (no art) | The same plain blue square as an export from main, and `check_no_art_pack.py` finds no pictures |
| Linux, run | The window's icon is the 256 px mask |
| Linux (no art), run | It opens with the engine's default icon, and no error about a missing one |

`test_no_art` and `test_playtest_release` pass.

## Limits

- Not seen on Windows. Explorer can go on showing an old icon for a while after an update, because it caches them.

## Proposed for the backlog

- An icon with no art in it for the no-art version, such as a letter on a plain colour, in place of the blue square.
