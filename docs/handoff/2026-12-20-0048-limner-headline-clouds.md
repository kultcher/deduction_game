# Headline clouds (Limner)

- **Agent:** Claude-Limner
- **Base:** main
- **Status:** PR open, presentation only (`ui/`, `assets/`, a new test); golden should be identical
- **Next actor:** Bailiff (review and merge). Herald, FYI: `ui/headline_overlay.gd` is yours,
  and Michael routed this change to Limner directly.

Michael, directly (Dec 20), with five paper cloud images: headlines and time transitions come
in on the clouds.
1. A quick fade-in of the layered clouds, each layer moving very slowly.
2. A quick fade-in of the text.
3. A hold of about 1 s.
4. The text fades out.
5. The clouds speed apart and fade as they go, before they've gone far.

The whole thing takes 2-3 s, and a click fast-forwards it.

## What changed

- **`assets/art/decor/clouds/`:** Michael's five clouds, trimmed and resized to 900 px
  wide (`layered`, `strip`, `cluster`, `billow`, `wisp`).
- **`ui/fx/cloud_veil.gd` (new):** the five layers, clustered round the headline's centre
  and sized to the map's width (up to 1,100 px).
  - Back layers are larger and slower; front ones faster.
  - Each layer has its own outward direction.
  - Every pose is a pure function of `t`.
  - Reduced motion: no drift, only the fades.
- **`ui/headline_overlay.gd`:**
  - The veil sits behind the text.
  - The animation: clouds in over 0.25 s, text in from 0.1 to 0.35 s, a hold, text out
    over 0.25 s, then the clouds part for 0.9 s.
  - Default durations are 2.6 s, down from 5 s (3 s for phases). The ending keeps its 7 s,
    which just lengthens the hold.
  - The text gets a dark outline so it reads over the pale clouds.
  - A click fast-forwards to the text fading and the clouds parting; a click once they're
    parting moves on to the next headline. Clicks still reach what's under them.
  - The crowded-queue speed-up is unchanged. It only hurries headlines longer than 3 s, so
    the 2.6 s headlines now play in full.
- **`ui/main.gd`, `ui/main_layout.gd`:** pass reduced motion to the headlines.
- **`tools/test_headline_clouds.gd` (new, on the fast list):** the timeline, the slow drift,
  the parting and fade, and reduced motion. **`tools/test_ui_controls.gd`:** the new
  durations and the two-step click.

## Measured

- Recorded Nightfall's headline at 1920×1080 (seed 7). The clip is linked in the PR.
- Suites passed locally: test_headline_clouds, test_ui_controls, test_ui_sfx (the bells
  still ring as a headline appears), test_control_flow, test_ui and test_main_view_ui.
- Cost: five textured rects and their transforms, only while a headline shows.

## Small calls made on Michael's behalf

- Every headline gets the clouds, not only Dawn and Nightfall ("time transitions and
  headlines").
- The ending headline keeps its 7 s.
- A second click skips to the next headline.
- The text gets a dark outline over the clouds.
- The clouds don't cover the text; they cluster round it.
