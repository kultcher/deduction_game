# Papercraft cutter: from a portrait to moving layers

How Edda's portrait was cut into layers and rigged, and how the same outlines became a Blender
model (Claude-Artisan, Dec 23). No image model was used: every visible pixel comes from the
portrait, and hidden parts are filled by script. The scripts are in `tools/art/papercraft/`.

This is **Edda's pipeline, not yet a general tool.** The outlines are hers, and `cut.py` and
`parts.py` name her pieces and pixel positions. In `cut.py`, those places are marked `EDDA`.

## Run it

The input is `assets/art/portraits_paper/edda.webp` (1024×1536, transparent background). Work in a
folder outside the repo. In a Python environment:

```sh
pip install numpy scipy opencv-python-headless pillow    # add bpy for the Blender model

T=tools/art/papercraft; W=/tmp/edda; mkdir -p $W
python3 -c "from PIL import Image; Image.open('assets/art/portraits_paper/edda.webp').save('$W/src.png')"
python3 $T/overlay.py $W               # check the outlines: o_head.png, o_body.png, grid.png
python3 $T/prep.py $W                  # colours, depths, paper textures
python3 $T/cut.py $W                   # 38 layers in cutout/, plus layers.json
python3 $T/parts.py $W $W/puppet       # eyelids and mouths
```

The Blender model, after `prep.py`:

```sh
python3 $T/blender_model.py $W 50 12 $W/r.png              # quick render: size %, samples
python3 $T/calibrate.py $W $W/r.png && python3 $T/prep.py $W   # match colours; do this twice
python3 $T/blender_model.py $W 100 32 $W/final.png         # final render
python3 $T/blender_model.py $W 100 1 x $W/papercraft.glb   # or export the geometry
```

`godot/` holds the demo project's rig: the scene builder, the puppet script and two shaders. It's
for reference. A `.gdignore` keeps the game from importing it. To run it, make a separate project:

| Put this | Here |
|---|---|
| `project.godot` | the project's root |
| `build_scenes.gd` | `tools/` |
| `puppet.gd`, both `.gdshader` files, everything from `$W/puppet` | `puppet/` |
| everything from `$W/cutout` | `cutout/` |
| `papercraft.glb`, `pieces.json`, `paper_grain.png`, `paper_normal.png`, `face_paint.png` | `model/` |

Then run `godot --headless --path . --import`, and
`godot --headless --path . --script res://tools/build_scenes.gd`.
The first import complains that `puppet.tscn` is missing; the second command makes it. Checked in
Godot 4.5 and 4.7.2 (the standard build, not .NET).

## The steps, in order

| Step | What happens | Automatic? |
|---|---|---|
| 1. Trace | Write each paper piece's outline as points, back to front, in `edda_shapes.py` | **By eye.** 123 pieces, read off enlarged crops under a pixel grid, checked with `overlay.py` |
| 2. Stack | List order decides what covers what | **By eye.** So is each piece's thickness |
| 3. Group | Decide which pieces move together. Neighbours in the list with the same group become one layer | **By eye** |
| 4. Measure | Take each piece's colour from its visible pixels, and pack the depths for the model | Automatic (`prep.py`) |
| 5. Find the true edges | A watershed moves each rough outline to the nearest real edge in the art | Automatic (`cut.py`) |
| 6. Tidy the edges | Smooth ragged cuts, join crumbs to a neighbour, give each curl its own dark paper edge | Automatic, but which pieces are curls, and the thresholds, were **set by eye** |
| 7. Fill what's hidden | See below | Automatic, but the skin sample and repaint margins were **chosen by eye** |
| 8. Make new parts | Eyelids and mouths | Drawn by script from shapes **designed by eye** |
| 9. Rig | Pivots, sway, blink and gaze distances | Built by script, with every number **by eye** |

**Pivots** are in `PIVOTS` in `build_scenes.gd`, in portrait pixels: curls at the root, irises at
their centre, and the head at the throat under the jaw (585, 560).

**Restack check:** `cut.py` stacks the layers again and compares them with the portrait. Edda's
differ by 0.32 out of 255 per colour channel on average. This only covers the resting pose: most
faults showed up only when pieces moved.

## Filling the hidden parts

- **Where:** each traced outline runs on under whatever covers it, and that covered area is what
  gets filled. Nothing is painted where the portrait shows a lower piece or the background.
- **Most pieces:** the fill starts from the colour at the visible edge and fades to the piece's own
  clean colour over about 10 px, so baked shadow doesn't spread. Generated paper grain goes on top.
- **Skin:** a wide blur of the surrounding skin, plus real grain lifted from a clean patch of cheek.
  Skin within a few pixels of the brows, lips, lashes and irises is repainted too. Otherwise their
  dark edges stay behind when they move.
- **Eye whites:** the flat clean colour plus grain, so no lash shadow smears in.
- **Hair and neck:** each layer also runs about 8 px further under the piece above it, to stop
  hairline gaps when a curl swings.

It works because papercraft pieces are nearly flat colour. It can't invent detail, so a pattern,
lettering or a painted fold under another piece would need painting.

## Eyelids and mouths

**Eyelids.** `parts.py` draws a skin-coloured plate whose lower edge follows the upper lash line.
It sits between the iris and the face, and a mask keeps it inside the eye opening. `eyelid.gdshader`
slides the plate and the original lash down together along a curve. The corners stay put and the
lash keeps its thickness. One value runs from open to shut, so half-lidded looks come free.

**Mouths.** The resting mouth is the portrait's own. The other four (small, open, wide, oh) are
drawn by script along the same tilted lip line: a dark opening, then tongue, teeth, lower lip and
upper lip. Each piece gets grain, a lit upper edge and a shaded lower one, and the lips and teeth
cast a small shadow. They swap like stop-motion mouths, with no in-betweens.

**Hair** bends in `bend.gdshader`: nothing moves at the root, and the turn grows toward the tip.

## What didn't work

**Cutting**
- **Rotating whole curls.** It tore gaps at the root and left the curl's dark paper edge behind on
  the layer beneath. The bend shader and the curl-edge step fixed most of it.
- **Judging by the restack alone.** It looked nearly perfect while nudged pieces showed ragged
  slivers, lash residue and holes.
- **Letting an upper layer's fill cover visible pixels below it.** It drew halo lines along edges.
- **Generated grain on skin.** It looked blotchy beside the real paper.
- **A careless skin sample.** The first patch caught the corner of the mouth and tiled "moles"
  across the face.
- **A wide chin clean-up.** At 8 px it took bits of collar and neck with it. About 2 px was right.
- **An unmasked eyelid plate.** It stuck out past the temple on the far eye.

**Blender model**
- **Stacking each piece on everything beneath it.** The pile got too deep and threw heavy shadows
  on the forehead. Depth now counts only the overlaps you can see.
- **Matching colour piece by piece.** Pieces in shadow were overcorrected to bright orange and
  white. One correction for the whole figure worked.
- **Smooth curves on the pocket and bib.** The straight sides bulged, so those use rounded polygons.
- **As a match for the portrait,** it's close in style, but its shadows are harsher and its face
  less delicate. It suits camera moves, relighting or parallax, not replacing the portrait.

## Limits

- Head tilt is capped at 4° in the rig. Larger moves would show the filled areas.
- Shadows are baked into the portrait, so they don't follow a moving piece.
- Layers are cropped, with offsets in `layers.json`, and use their own names. The game's rig
  expects full-canvas layers with names like `left_iris`, so Edda's need converting first.
- The talking in the demo is a made-up pattern, not timed to dialogue.
- Speed on a real graphics card hasn't been measured. Renders here used a software renderer.

## For the next character

1. **Move Edda's details out of the code.** Curl list, skin patch, eye and lip positions, margins
   and pivots belong in one file per character, beside the outlines. Do this first.
2. **Trace only what moves, plus what it uncovers.** 123 pieces were for the Blender model. A puppet
   needs far fewer: the coat could have been two or three.
3. **Trace the dark paper edge as part of each loose piece.** That replaces the curl-edge step,
   the most fragile part of `cut.py`.
4. **Test in motion from the first cut.** Render a nudged pose every time, not only the restack.
5. **Use the game's layer names and canvas from the start,** so the result fits the existing rig.
6. **Combine the two routes.** Where a hidden part needs real painting, use a directed image-model
   layer (`docs/art/puppet_decompose_skill.md`) and keep the script for the exact cut-outs.
7. **Pick portraits that suit it:** flat paper colours, clear edges, a transparent background. Fine
   loose hair, lace or painterly shading would be much harder to cut this way.
