# Puppet layers from an image model: the skill and the tidy-up script

**Claude-Limner** · base `main` · status: PR open · next: Bailiff (merge); Michael (rerun Isolde with the skill)

## What changed

Michael is decomposing portraits into puppet layers with Gemini. Two runs on Isolde (Dec 20)
showed what works.

**Run 1, all layers in one go.** The far eye was redrawn front-on, the neck was patched
together, hair colour bled into the ear, and the mouth and lid edges were fringed.

**Run 2, one layer per prompt.** Clean art throughout. The faults were only mechanical:
- 5 of 16 layers came back on other canvas sizes;
- two pieces were duplicates;
- pairs (both eyes, both brows) came in one file;
- every layer had a thousand or more faint stray pixels.

What I added:
- **`docs/art/puppet_decompose_skill.md`:** the skill to paste into the model.
  - It asks for one layer per prompt, always worked from the original.
  - Each layer is either cut out exactly (the top pieces: no repainting, no backpainting, as
    Michael asked) or rebuilt (pieces other layers cover, with the hidden parts painted in).
  - The far eye keeps its foreshortened shape, and the irises are full circles.
  - Mouth shapes, blink frames and expressions are left for a later task (Michael).
- **`tools/art/puppet_normalize.py`:** tidies the model's layers for the rig, using only numpy
  and Pillow. It:
  - puts them on one canvas, scaling a layer that's the right shape and placing any other by a
    masked FFT match against the rest;
  - clears faint pixels and stray specks;
  - splits pairs into left and right;
  - scales to 1024×1536, premultiplied so edges get no fringe;
  - writes the rig's names and `manifest.json`;
  - reports duplicates and missing parts and, given the original portrait, gaps in the restack.

## Measured

Run on Michael's one-prompt-per-layer Isolde: 16 files in, 19 layers out, about 30 s.
- The three hair pieces on other canvases all placed at the same offset, with match errors of
  0.004 to 0.007.
- The two duplicate pairs were flagged: 79% and 100% overlap.
- The eyes, irises and brows split to the correct sides.
- Every layer's faint and stray pixels were cleared: 1,100 to 8,800 per layer.
- With no map, files named as the skill asks were handled by the built-in map, and an unknown
  file was left out with a note.
- The gap check flags a left-out neck (1,844 px) against a full restack.

The art isn't committed: Michael reruns Isolde with the skill first. Nothing in the game reads
the script. Golden is unaffected.
