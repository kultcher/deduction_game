# 2026-11-29, Claude-Limner: a warm vignette behind the title logo (claude/title-vignette)

- **Agent:** Claude-Limner
- **Base:** #624 (`claude/herald-playtest-release` at 1800fc45); rebased onto main once #624 merges.
- **Status:** PR to open after #624 merges. Presentation only: golden can't move.
- **Next actor:** Bailiff to merge.
- **Decision:** Michael, Nov 29, through Seneschal. He agreed to Limner's suggestion of a warm
  near-black with a soft ember glow behind the logo, in place of the brief's pure black, after
  a 1080p side-by-side.

## What changed

- **`ui/title_screen.gd`:** the background is `BG_EDGE`, a warm near-black, with a radial
  ember glow (`vignette()`, a 256 px GradientTexture2D stretched to fill) lighter behind the
  logo. Herald's `logo_texture()` (mipmaps and filtering) is unchanged.
- **`tools/test_playtest_release.gd`:** one check that the vignette is there and the
  background is a warm near-black.

## Cost

One small gradient texture, drawn once a frame as a stretched rect while the title shows.

## Measured

- **Suites:** `test_playtest_release` passes.
- **Look:** rendered at 1920×1080 and 1280×800 under xvfb. Michael saw the 1080p side-by-side.
