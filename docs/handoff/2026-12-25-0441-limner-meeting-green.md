# The town meets on the hanging green

**Claude-Limner**, with art by **Claude-Artisan** · base `main` at `a31a61ef`, branch `claude/meeting-green-lit` · status: PR open
· next: CI and a review (Codex, or its stand-in while it's over its limit), then Bailiff (merge).

Michael (Dec 25) found the meeting's old backdrop "pretty janky" and asked for a better setting: the gallows in the
middle of the ring, as "a solid visual of what the nomination implies", then smaller and set back from the near path,
with the nominee's standee standing on it in place of their portrait. They saw both versions and picked this one.
Presentation only.

## What changed

- **`assets/art/meeting/`** (Artisan, scripts in `tools/art/papercraft/scenes/`): the green, the gallows and a torch.
- **`ui/meeting_green.gd`** (new): places them around the ring and lights them, with dusk, four flickering torches and a
  glow from the player's candle. The dark closes in as each vote is counted. The torches flare when someone goes on
  the block.
- **`ui/meeting_view.gd`**: the nominee leaves their place in the ring, which stays empty, and stands on the gallows. The
  gold-framed portrait and the red frame round the nominee are gone. "Nominated by" sits under their name. They stay
  in colour if they vote for themselves, where other "no" voters go grey. Clicks, vote hands, tokens and speech bubbles
  follow them.
- Reduced motion holds the flames still and leaves out the flare.
- **`tools/test_meeting_green.gd`** (new, on the fast list). **`DESIGN.md`**: the meeting circle's entry.

## Measured

- Captured on a 1080p stage, an ultrawide one and a narrow one, with 7, 9 and 10 townsfolk, and as a clip of a made-up vote.
- Local: `test_meeting_green` (27 checks), `test_meeting_stage`, `test_meeting_flow`, `test_meeting_stream`,
  `test_meeting_ring_widest` and `test_vote_hands` pass. No golden capture, as no game logic changed. CI runs it,
  because `tools/art/` changed.

## Limits

- Frame time isn't measured on a real graphics card. The backdrop's shader adds up six lights per pixel, each frame.
- On an ultrawide stage the view crops in, and only the foot of the town shows.
- The map's rain (#1451) doesn't fall on the meeting.

## Proposed for the backlog

Nothing.
