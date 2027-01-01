# Papercraft cutter: from a portrait to moving layers

How a portrait is cut into layers and rigged, and how Edda's outlines also became a Blender
model (Claude-Artisan, Dec 23). No image model was used: every visible pixel comes from the
portrait, and hidden parts are filled by script. The scripts are in `tools/art/papercraft/`.

Everything done by eye for one character lives in `characters/<name>.py`: the outlines, and the
numbers the scripts use. The scripts themselves name no character. The ones so far:

| Character | Traced pieces | Layers in the puppet | State |
|---|---|---|---|
| Edda | 123 (traced for the Blender model too) | 45 | Finished first pass |
| Nisha | 29 (only what moves, and what it uncovers) | 26 | First cut, not polished |
| Constance | 19 | 23 | Polished after a look in the rig |
| Jory | 19 | 22 | First cut |
| Merrin | 21 | 24 | First cut |
| Lian | 19 | 22 | Polished after a look in the rig |
| Dorian | 21 | 24 | First cut |
| Isolde | 22 | 24 | First cut |
| Agnes | 19 | 22 | First cut, with supplied mouths |
| Greta | 21 | 23 | First cut |
| Odette | 17 | 20 | First cut |
| Kiran | 24 | 27 | First cut |
| Bart | 19 | 20 | First cut |
| Fenwick | 30 | 30 | First cut |
| Hollis | 26 | 26 | First cut |

## Run it

The input is the character's `assets/art/portraits_paper/<name>.webp` (1024×1536, transparent
background). Work in a folder outside the repo. In a Python environment:

```sh
pip install numpy scipy opencv-python-headless pillow    # add bpy for the Blender model

N=edda; T=tools/art/papercraft; W=/tmp/$N; mkdir -p $W
python3 -c "from PIL import Image; Image.open('assets/art/portraits_paper/$N.webp').save('$W/src.png')"
python3 $T/lids.py $N $W        # suggests the eyelid numbers (LIDS) to paste into the character file
python3 $T/overlay.py $N $W     # check the outlines: o_head.png, o_body.png, grid.png
python3 $T/prep.py $N $W        # colours, depths, paper textures
python3 $T/cut.py $N $W         # the layers, in cutout/
python3 $T/parts.py $N $W       # eyelids and mouths, in parts/
python3 $T/pack.py $N $W        # everything the rig needs, in puppet/, with manifest.json
python3 $T/nudge.py $N $W       # nudge.png: the puppet in six moved poses
```

The top of `pack.py` explains each field in `manifest.json`.

**Into the game:** copy the `puppet/` folder to `assets/art/puppets/<id>/`, then run
`godot --headless --path . --script res://tools/art/build_puppet_cut.gd -- <id>`. That builder is
Limner's, and turns the manifest into the rig, `ui/puppets/<id>.tscn`. **Cut each iris as it's drawn,
with its pivot at its centre:** the rig widens it around that point as the eyes turn to face you.

The Blender model, after `prep.py`:

```sh
python3 $T/blender_model.py $N $W 50 12 $W/r.png              # quick render: size %, samples
python3 $T/calibrate.py $W $W/r.png && python3 $T/prep.py $N $W   # match colours; do this twice
python3 $T/blender_model.py $N $W 100 32 $W/final.png         # final render
python3 $T/blender_model.py $N $W 100 1 x $W/papercraft.glb   # or export the geometry
```

`godot/` holds the first demo's rig (scene builder, puppet script, bend and eyelid shaders), for
reference. It expects the layer names used at commit `305f6d9`, so it won't run on `pack.py`'s
output. To run the demo, check out that commit and follow its copy of this guide. A `.gdignore`
keeps the game from importing any of this folder.

## The steps, in order

| Step | What happens | Automatic? |
|---|---|---|
| 1. Trace | Write each paper piece's outline as points, back to front, in `characters/<name>.py` | **By eye.** 123 pieces, read off enlarged crops under a pixel grid, checked with `overlay.py` |
| 2. Stack | List order decides what covers what | **By eye.** So is each piece's thickness |
| 3. Group | Decide which pieces move together. Neighbours in the list with the same group become one layer | **By eye** |
| 4. Measure | Take each piece's colour from its visible pixels, and pack the depths for the model | Automatic (`prep.py`) |
| 5. Find the true edges | A watershed moves each rough outline to the nearest real edge in the art | Automatic (`cut.py`) |
| 6. Tidy the edges | Smooth ragged cuts, join crumbs to a neighbour, give each curl its own dark paper edge | Automatic, but which pieces are curls, and the thresholds, were **set by eye** |
| 7. Fill what's hidden | See below | Automatic, but the skin sample and repaint margins were **chosen by eye** |
| 8. Make new parts | Eyelids and mouths | Drawn by script from shapes **designed by eye** |
| 9. Pack | Pivots, sway, blink and gaze distances, written to `manifest.json` | Automatic (`pack.py`), with every number **by eye** |
| 10. Nudge | Draw it tilted, shifted, glancing, blinking and talking | Automatic (`nudge.py`), judged **by eye** |

**Pivots** are in `RIG` in the character file, in portrait pixels: curls at the root, irises at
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
- **Hair:** each layer also runs about 8 px further under the piece above it, to stop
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

- **Traced outlines for brows and lashes.** The trace is a pixel or so off in places, which left specks
  of skin along the edge. Blurring the cut edge and sharpening it again (`FINE`, Limner's recipe)
  came out clean. Thin lash tips need the lighter setting.
- **Repainting the neck beside the jaw.** It wiped out the shadow and left a visible step at rest. The
  torn corner under the jaw was the neck running too far under the face, so it no longer does.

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
- Layers are cropped, with offsets in `manifest.json`. The game's rig needs support for that
  (Limner's `build_puppet_cut.gd`).
- The talking in the demo is a made-up pattern, not timed to dialogue.
- Speed on a real graphics card hasn't been measured. Renders here used a software renderer.

## What Nisha showed

She was the test of whether the method carries over to another character.
- **29 outlines were enough.** Her restack differs from the portrait by about 0.2 out of 255, as
  close as Edda's.
- **Tracing each loose lock with its own dark edge** did away with the curl-edge step.
- **Put a seam on a real paper edge.** The braid moves with the body and tucks under the lowest lock
  at her nape. If it moved with the head, a 2° tilt would swing its tip about 27 px.
- **Loose outlines are fine against the empty background, but not under a layer that moves.** The
  shawl's ran under a lock's tip, which left a teal ghost when the lock swung.
- **The far eye sits behind the bridge of the nose,** so its eye, lid, lash and brow go under
  `face_base`, with the far side's skin as its own layer (`face_far`).
- **A face in profile needs its own mouth shapes,** since the lips are part of the outline. The upper
  lip juts forward (`lean`), and lip shadows stop at the edge of the face.

Still to do on her: a faint line under the jaw when it lifts, and the braid's shadow, which stays on
the shawl when the braid swings wide.

**Time:** Claude took about 8 minutes from opening her portrait to a first cut worth showing: about 6
to the first poses, then 2 of fixes. Part of that went on splitting Edda's details out of the
scripts. The pieces weren't timed one by one. The long lock, the braid, the crown's lower edge and
the face took the most points. The mouths, the eyelids and the loose shawl outline were what needed
a second pass. This is one character, so treat it as a rough guide. It leaves out review and polish.

## What Constance added

Her hair is pinned up, so only her head, eyes, mouth and earrings move.
- **Hanging pieces swing as one.** `sway` in `RIG` gives an earring's degrees each way and its period;
  it turns around its pivot, at the lobe.
- **A wavy lip line needs its own lower lip.** Copying the line down made the lip lumpy, so `bottom`
  gives the lower edge directly. `crease` draws the dark line on past both corners, which is what
  keeps her mouth turned down as it opens.
- **Hair behind the neck and earrings is repainted along their edges,** or a bright outline stays
  behind when they part.
- **Lid corners go at the tips of the lash,** not of the eye, or a long lash kinks when she blinks.

## The rest of the cast

- **Only split what moves apart.** Neck and clothes are one layer, and so is hair that just follows the head.
- **`lids.py` works out the eyelids** from the traced lash and eye, so the closed lash lands on the lower rim.
- **Turn `TUCK` off** when loose tips rest on other hair, or they pull scraps out with them. Instead, run
  each outline on under whatever covers it.
- **A lock that loops back behind other hair** needs its hidden end traced too, and a smaller swing.
- **Keep the eye whites inside the face's edge** on the far eye, or a white sliver shows past it.

- **Art that was supplied is used as it is.** List it under `SUPPLIED`, and set `MOUTH = None` if that covers
  the talking mouths. Agnes's mouths each carry a smile crease, so the portrait's own crease is cut into
  `mouth_0` and off the face.
  Michael's originals are kept in `supplied/agnes/`. `MATCH` can shift the colour of a separate shape in them
  to the portrait's. Her crease, redder in the talking mouths, is recoloured this way (Michael, Dec 23).
- **A beard or tuft below the lower lip** is its own layer, with `jaw` in `RIG`: how far it drops, in px, with the
  mouth wide open.
- **If you raise a lid's `drop` by hand,** make its `canvas` taller too, or the closed lash is cut off flat.
- **Don't repaint a wide band of skin** just so a lock can bend over it: it leaves a torn edge. Keep that
  lock still instead.

- **Curls too fine to separate move as one mass.** Odette's puff and the side by her far cheek each bend a
  little, with the seam between them kept short and set in a dark gap.
- **Don't repaint around a curl's root** when it runs on into hair of the same colour: the repaint draws a line
  across it.
- **Facial hair gets its own layer over the mouth.** Kiran's moustache stays still and the mouth opens beneath
  it. The tuft on his chin looks best dropping about 4 px with the open mouths.
- **A full beard is one layer in front of the face,** dropping 5 to 7 px with the open mouths. The moustache is
  another, in front of the mouth, and stays still. Trace the beard a little wide, or its rim is left on the collar.
- **A mouth framed by a beard keeps its corners.** `u0` and `u1` narrow the whole mouth, which suits an "oh" on open
  skin. Inside a beard, use `gap=(from, to)` instead: the lips stay full width and only the opening narrows.
- **A mouth opens widest under the nose.** Flip the `opening` curve for a character who faces left, or they talk
  out of one side of the mouth.
- **Glasses are one still layer** in front of the eyes, lids and lashes.
- **Run the neck well up under the ear and back hair,** or the background shows there when the head tilts.

## Repairing a room picture

The rooms behind a conversation (`assets/art/interiors_poc/`) are single flat pictures. Each repaired one has a script,
`tools/art/papercraft/interiors/<room>.py` (`bakery`, `tavern`, `smithy`, `mill`), that rebuilds the wrong parts from the
picture's own pixels: it samples a clean stretch of the same timber, plaster or roof, then adds the cut edges and soft
shadows. No image model is used, and everything it doesn't name stays as it was. What each one fixes is listed at its top.

**Always run it on the picture as it was before any repair,** or the repair is applied twice. That one is in Git history:

```sh
git show 0d4d4b24:assets/art/interiors_poc/tavern-papercraft-v1.png > /tmp/tavern.png
python3 tools/art/papercraft/interiors/tavern.py /tmp/tavern.png assets/art/interiors_poc/tavern-papercraft-v1.png
```

It needs numpy and opencv, and takes a few seconds. To change a repair, edit the script and run it again. For a new room:

1. **Trace the beams' bright edges** (`Picture.trace` in `paper.py`) before drawing anything. They bow by a few pixels.
2. **Work back to front:** roof, rafters, plaster, wall beam, tie beam, then what hangs in front.
3. **Slide a timber along its own length** to make it longer, with each edge kept on its own line (`along`).
4. **Take grain from well inside a clean patch.** A patch that touches an edge repeats that edge as a pattern.
5. **Prefer the simpler structure.** Taking a muddled timber out looked better than patching it (Michael, Dec 24).
6. **Look at 3x zoom,** then check that nothing outside the repair changed.

## For the next character

1. **Start from `characters/nisha.py`,** not Edda's. Trace only what moves and what it uncovers.
2. **Trace the dark paper edge as part of each loose piece.**
3. **Run `nudge.py` from the first cut,** and look close up at every seam.
4. **Combine the two routes.** Where a hidden part needs real painting, use a directed image-model
   layer (`docs/art/puppet_decompose_skill.md`) and keep the script for the exact cut-outs.
5. **Pick portraits that suit it:** flat paper colours, clear edges, a transparent background. Fine
   loose hair, lace or painterly shading would be much harder to cut this way.

## A moustache that moves (Dec 29)

Moods bend a moustache. If its outline and shadow are still painted on the face, they show when it bends away (Finnegan's sad mouth, playtest
90566). `under_moustache.py <puppet folder>` fills in the skin and puts the shadow on the moustache piece. Run it once after `pack.py`, then
rebuild the scene, or move the moustache node's offset up by the amount it prints. So far only Fenwick (Finnegan) needs it.

## Eyes that glance (Jan 1)

A portrait that looks aside hides the eye's inner corner behind the iris, so an opening traced round the iris ends in a straight wall, and
a glance toward you uncovers a square block of white (Nisha, playtest 79944). `corners.py <puppet folder> <character>` closes the corner to a
point, evens out the white, and puts the glint inside the iris. At rest the iris covers the corner. Run it once after `pack.py`; the scene
doesn't need rebuilding. Nisha, Jory, Agnes, Kiran and Odette have it, with their numbers at the top of the script.
