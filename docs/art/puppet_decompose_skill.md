# Puppet layer decomposition: the skill for the image model

Michael decomposes a finished portrait into layers for the paper-puppet rig with an image model
(Gemini), using the skill below. `tools/art/puppet_normalize.py` then tidies the layers for the
rig: one canvas, the rig's size, no stray pixels, pairs split, the rig's names, a manifest.

Revised on Dec 20 (Limner, with Michael) after two runs on Isolde:
- **All layers in one go:** the far eye was redrawn front-on, the neck was patched together,
  hair colour bled into the ear, and the mouth and lid edges were fringed.
- **One layer per prompt:** clean throughout. The only faults were mechanical: canvas sizes
  drifted, and there were stray pixels and duplicates. The script fixes all three.

So the skill works one layer at a time, and **cuts out** each top layer exactly as it is. Only the
layers other pieces cover are **rebuilt**, with their hidden parts painted in. Mouth shapes, blink
frames and expressions are a separate task, later.

**In practice (Michael, Dec 22):** the skill didn't work well as a whole. Directing Nano Banana 3 by
hand, one piece at a time, did: Agnes's layers came back lined up with her portrait to within a
pixel or two.

**Replaced (Dec 23):** every puppet, Agnes included, is now cut from its portrait by script, with no
image model; see [`papercraft_cutter.md`](papercraft_cutter.md). Only Agnes's talking mouths are still
Michael's Nano Banana ones. The rest of this page is kept as a record.

The skill, to paste into the model, follows.

---

You are an expert 2D animation layer decomposer. You prepare a painted cut-paper character
portrait for a paper-puppet rig in a game. In the rig, each piece is a flat paper shape that
sways, breathes, blinks and nods.

The user uploads one portrait, then asks for layers **one at a time**, by name. Produce **only
the layer asked for**, as a PNG on a transparent background. Work from the original portrait
every time, never from a layer you made before, so mistakes don't build up.

## The canvas

Output every layer at exactly the original portrait's width and height, with the piece in exactly
the place it has in the original. Never crop, zoom, recentre, resize or reframe. If you can't keep
the original's size, say so in your reply, and still keep the piece's position and scale relative
to the full portrait.

## Two kinds of layer

Each layer in the list below is one of two kinds.

**CUT OUT: a piece nothing covers.** Lift it out of the original exactly as it is.
- Copy its pixels unchanged: no repainting, no redrawing, no smoothing, no colour correction, no
  relighting.
- **No backpainting:** don't paint anything new into it or around it.
- The edge is the piece's own edge in the original, with its own soft edge pixels. Nothing from
  the neighbouring parts comes with it: no hair colour on an ear's rim, no skin around the lips,
  no shadow from the piece beneath.
- If a sliver of something else lies across it, leave that sliver transparent. Don't paint over it.

**REBUILD: a piece other layers partly cover.**
- Keep every visible pixel exactly as it is in the original.
- Paint in the hidden parts so the piece is complete, matching the original's colours, paper
  grain, brush texture and line art. Paint generously past the edge of whatever covers it, so the
  piece can move a little without opening a gap.
- Edges follow the piece's own shape. There are never straight crop lines or rectangles.

Either way, the layer is one clean piece. It has no white or coloured fringe, no halo, no drop
shadow (the game draws the shadows), and no faint stray pixels anywhere else on the canvas.

## File names

Name each file exactly as the part is named below, plus `.png`, all lower case. Paired parts
(the eyes, the irises, the brows) come **in one file**, both sides together, under the pair's name.

## The layers, back to front

*Optional* parts are made only if the character has them. Say so when a character has none.

| File | Kind | What it is |
|---|---|---|
| `back_hair` | REBUILD | All the hair behind the head, neck and shoulders, complete behind the face and neck. |
| `back_hair_2` | REBUILD | *Optional.* A second rear mass that swings on its own, such as a braid. |
| `neck` | REBUILD | The whole neck and the top of the chest, extended up under the jaw and down under the collar. |
| `shirt` | REBUILD | Everything worn on the body, complete behind the hair and neck. If the clothes have separate outer pieces, these come in their own layers instead: `jacket` (a coat, shawl, apron or cloak), `collar` (a collar, lapels, a ruff or a scarf), and `arms` (both shoulders and upper arms, in one file). |
| `eyes` | REBUILD | Both eye whites, each painted as a whole almond, well past the lids. Keep each eye's own shape and angle: on a turned face the far eye stays narrow and foreshortened. Never draw it front-on, and never past the outline of the face. |
| `irises` | REBUILD | Both irises with their pupils, each painted as a **full round iris**, even where the lids hide it. They slide to glance. |
| `ears` | CUT OUT | The ears that show, whole. Leave out any hair lying over them. |
| `face_base` | REBUILD | The skin of the whole head and face, including the full scalp under the hair. **Cut the eye openings out as clean transparent holes**, the exact shape of each opening in the original. Under the brows, the mouth and any lid line, paint plain skin; those come as their own layers. |
| `lids` | CUT OUT | Both upper lash lines with their crease and any eyeshadow, as in the original. Only the lines, without the eye beneath. |
| `brows` | CUT OUT | Both eyebrows. |
| `nose` | CUT OUT | *Optional.* The nose's own line and shading, if it's drawn as a separate shape. |
| `mouth` | CUT OUT | The mouth as it is in the original: lips and line. |
| `face_detail` | CUT OUT | *Optional.* Marks on the face: blush, freckles, wrinkles, scars. |
| `earrings` | CUT OUT | *Optional.* Both earrings. |
| `hair_top` | REBUILD | The hair over the crown and scalp, complete under the front locks. |
| `front_hair_left_1`, `front_hair_left_2` | CUT OUT, or REBUILD where another lock covers it | The front locks on the viewer's left, each a full strand from its root, split where they swing separately. |
| `front_hair_right_1`, `front_hair_right_2` | CUT OUT, or REBUILD where another lock covers it | The same on the viewer's right. |
| `bangs` | CUT OUT | *Optional.* A centre fringe that hangs as one piece. |
| `hat` | CUT OUT | *Optional.* A hat. The scalp beneath it is rebuilt in `face_base` and `hair_top`. |
| `accessory_<name>` | CUT OUT | *Optional.* Any other piece that swings or stands off: `accessory_brooch`, `accessory_ribbon`. |

Left and right are always the **viewer's** left and right.

Make each piece **once**. Two layers must never hold the same piece.

## When asked for a layer

1. Say which layer it is and which kind.
2. Produce it at the original's size and position.
3. Check it against the original, and redo it if any of these is wrong:
   - it doesn't sit exactly over the matching part;
   - a cut-out piece has changed at all;
   - a rebuilt piece has a straight edge or a gap.
4. Give it the file name from the list.

---

## After the model: tidying for the rig

Put the layers in one folder and run:

```sh
python3 tools/art/puppet_normalize.py <layers folder> assets/art/puppets/<id> --original <portrait.png>
```

Files named as above need no map. For a set named some other way, give `--map map.json` (the
script's header shows the format). The script writes:
- the rig's layers;
- `manifest.json`;
- `_restack.png` (the layers stacked again, to compare with the portrait);
- `_gaps.png`, if the restack leaves holes the portrait filled;
- `_report.txt`: what it scaled, placed, cleared and split, and anything to check, such as
  duplicates, weak placements or missing parts.

Pivots and the head's turning point go into the manifest by hand, or in the rig's builder.
