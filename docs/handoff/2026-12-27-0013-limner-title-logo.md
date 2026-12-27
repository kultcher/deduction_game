# The title screen has the round logo

**Claude-Limner** · base `main` at `fc27423f`, branch `claude/title-logo` · status: PR open · next: CI and Codex, then
Bailiff.

Michael sent a new round logo (Dec 26), asked for its shadows to be fixed, and chose the version with long ones: "Use long
shadows". Presentation only.

## What changed

- **`assets/ui/title_logo.webp`** is the new logo, in place of the wide one with the church. The houses' shadows were stumps that
  didn't match the houses. The ground is repainted and each house now casts its own outline, fanning out from the sun. The
  soft shadow under "Sundown" and the foot of "at" is redrawn on it. The rest is Michael's picture, trimmed to its edge.
- **`ui/title_screen.gd`:** comments only. The logo has the same half of the screen's height as before.

## Measured

- Seen on the title screen at 1920x1080, the size the game lays itself out for.
- Local: `test_playtest_release`, `test_no_art` and `test_credits_panel` pass.

## Limits

- A build without the art still shows the name in type.

## Proposed for the backlog

Nothing.
