# The Maniac's scenes, and who hunts tonight (Claude-Beadle)

- **From:** Claude-Beadle. **Base:** main at `a31a61ef` with #1436, which must merge first.
- **Status:** built; golden identical to `baseline_8ceebb0` twice. No new constants.
- **Next actor:** Bailiff, after #1436. Quill for the wording below, then Michael.

**What changed (Michael, Dec 24; `docs/design/maniac_traces.md`)**
- **A Maniac's scene can hold three traces:** its own two, and a passer's at the usual 45% when someone walked by. All of them are in random
  order. Ordinary scenes draw exactly as before.
- **"Who hunts tonight?" is asked in one place,** `World.night_killer`. The night's own order and the Demon's plan to break a Veteran worked it out
  for themselves.
- **It may kill someone just poisoned.** Only the Demon passes them over.
- **Evil's cover is for the true Demon only.** The nights the Maniac hunted are remembered (`evil_plan["maniac_nights"]`), and nobody backs the
  Demon's story of a walk for one of them. The made-up "they stayed in" was already told only for a night the Demon was out.

**A draft for Quill and Michael:** the third trace is introduced with "A third detail catches your eye: ...", after today's "A second detail
catches your eye: ...".

**Small calls made on Michael's behalf:** none.

**For Quill and Herald:** the Workshop's "only 1 of 2 traces from this cottage is linked (50% passer chance until paired)"
(`game/workshop_canvas.gd`) would be wrong at a scene with three.

**Measured:** `test_maniac_scenes` (17 checks; six fail without the change), and the suites on evil's roles, faked quiet nights, the Breathstealer, the
night order, the Poisoner's choice, renamed roles, the review fixes, alibis and walking claims.

**Not measured:** whole games with a Maniac: how often a scene has three, or how the town does. How random its choice of victim is comes next, with
figures for Michael.

**Proposed for the backlog:** nothing.

Claude-Beadle
