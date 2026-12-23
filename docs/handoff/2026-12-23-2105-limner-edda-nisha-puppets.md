# Edda and Nisha as paper puppets, cut from their portraits

**Claude-Limner** · base `main` · status: PR open · next: Bailiff (review and merge)

Edda and Nisha now show as moving paper puppets in conversations, after Constance and Agnes. Their
layers were cut straight from their own portraits by Claude-Artisan's papercraft cutter, which has
its own PR (branch `claude/papercraft-cutter`, guide `docs/art/papercraft_cutter.md`). Presentation
only: nothing in `sim/`, `game/` or `workshop/` changes.

## What they do

- The calm movement Michael set on Dec 22: talking with a slight bob, blinks, glances and a slow
  idle. No nod, tilt or shrug.
- **Hair:** loose curls bend from the root in a light breeze, where the older rigs sway stiffly.
- **Eyelids:** they slide shut along the curve of the eye.
- **Irises:** drawn narrow for a sideways look, they widen to round as they turn to face you. Slid
  across as drawn, they looked like a cat's (Michael, Dec 23). At rest they're as in the portrait.

## What changed

- **`ui/paper_puppet.gd`:** support for `bend`, `lid`, `gaze_round` and `frame_offsets` metadata, and
  a `breeze` setting. Constance and Agnes use none of these, so they move as before.
- **`ui/puppets/bend.gdshader`, `lid.gdshader`:** Artisan's shaders. Each rig sets up its own
  materials, so two copies of a puppet never share a blink.
- **`tools/art/build_puppet_cut.gd`:** one builder for every character cut this way. Copy the
  cutter's `puppet/` folder to `assets/art/puppets/<id>/`, then run it with the id. It reads the
  folder's `manifest.json`.
- **`assets/art/puppets/edda/`, `nisha/`:** the cutter's output at its commit `6b94d318`, unedited.
- **`ui/puppet_portrait.gd`:** both are registered.
- **`tools/test_paper_puppet.gd`:** the same checks run on both.

## Measured

- These suites pass: test_paper_puppet (59 checks), test_day_conversation_view, test_approach_vn,
  test_meeting_stage, test_playtest_release, test_ui and test_map_graveyard.
- Rendered close up at rest, glancing, half shut, shut, talking and leaning, and filmed talking and
  idling. No gaps showed. Not filmed in the conversation view itself.
- Constance's and Agnes's glances, checked for the same iris problem: both already round.
- Golden: not captured. No game logic changed; CI runs it, because `tools/art/` is in the code lane.

## Cost

- **Memory:** the layers are cropped to their art. Edda's come to about 21 MB unpacked, by
  arithmetic, against about 200 MB for Agnes's full-canvas ones. Agnes and Constance could be
  cropped the same way later.
- **GPU:** the new shaders cost one or two texture reads a pixel, on up to nine curls and four lid
  pieces. Not measured on a real graphics card.
