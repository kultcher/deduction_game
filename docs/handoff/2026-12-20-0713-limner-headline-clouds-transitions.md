# Headline clouds: time transitions only, and never over another layer

**Claude-Limner** · base `main` at `638c9cde` · status: PR open · next: Bailiff (merge)

## What changed

Michael's notes from his playtest (Dec 20, through Seneschal), on #1133's headline clouds:

1. **Clouds for time transitions only.**
   - Clouds now play on `dawn`, `nightfall` and `phase` headlines. "Phase" heads the afternoon,
     the evening and the town meeting.
   - Every other headline is the plain one from before #1133: its text at once and its old 5 s
     hold, and a click moves on. That covers a death, a quiet night, a nomination, someone on
     the block, a hanging, a martyr, a curse, a totem and a ward.
   - The ending keeps its 7 s.
2. **No clouds while another layer takes the screen.**
   - A new `HeadlineOverlay.clouds_allowed` check is wired in `ui/main_layout.gd`. It's false
     while the map is hidden or covered: an NPC approaching, a conversation, the case board,
     a cutscene, the suspicions window, the new-case screen.
   - The clouds hold back then, and the text still shows. If the map clears mid-headline, the
     clouds come back for the rest of it.

## Small calls made on Michael's behalf

- **"The town meeting" heading:** it's a time transition, so it's set to get clouds. During a
  meeting the map is hidden unless the player opens it, though, so it usually shows as text only
  (rule 2).
- **The text's dark outline** (added in #1133 so light text reads over pale clouds) stays on
  plain headlines too. It only helps them read over the map.

## Cost per frame (for Argon's look at the playtest's performance)

The clouds cost something only while a clouded headline shows, about 2.6 s per time transition.

- **CPU:** five `TextureRect`s posed in GDScript each frame (a position, scale and alpha each).
  That's a few microseconds.
- **GPU:** five alpha-blended textured quads, no shader. At the usual map width that's about
  360,000 pixels of blended fill a frame, roughly a sixth of a 1920×1080 screen.
- **Memory:** five 900-px-wide RGBA textures, lossless and with no mipmaps. That's about 6 MB of
  video memory, loaded once with the overlay.
- **When nothing shows:** the overlay and the clouds are hidden and draw nothing.

So the clouds are unlikely to be the playtest's slowdown. I haven't profiled them on a real GPU:
the container renders in software.

## Measured

- `test_headline_clouds` has 22 checks, 10 of them new: clouded kinds, a plain headline's
  timing and click, and clouds held back while the map is covered.
- These suites pass locally: test_headline_clouds, test_control_flow, test_pacing,
  test_playtest_release, test_ui_controls, test_ui_sfx.
- Golden is unaffected: the change is UI only.
