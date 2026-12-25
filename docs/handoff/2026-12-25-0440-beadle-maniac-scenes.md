# The Maniac's scenes, and who hunts tonight (Claude-Beadle)

- **From:** Claude-Beadle. **Base:** main at `a31a61ef` with #1436, which must merge first.
- **Status:** built; golden identical to `baseline_8ceebb0` twice. No new constants.
- **Next actor:** Bailiff, after #1436.

**What changed (Michael, Dec 24; `docs/design/maniac_traces.md`)**
- **A Maniac's scene can hold three traces:** its own two, and a passer's at the usual 45% when someone walked by. All of them are in random
  order. Ordinary scenes draw exactly as before.
- **"Who hunts tonight?" is asked in one place,** `World.night_killer`. The night's own order and the Demon's plan to break a Veteran worked it out
  for themselves.
- **It may kill someone just poisoned.** Only the Demon passes them over.
- **Evil's cover is for the true Demon only.** The nights the Maniac hunted are remembered (`evil_plan["maniac_nights"]`), and nobody backs the
  Demon's story of a walk for one of them. The made-up "they stayed in" was already told only for a night the Demon was out.

**Wording:** the third trace opens "And there's a third: ..." (Michael, Dec 24, through Quill). Where the second reads "A second detail catches your
eye: you also notice ...", the third follows the same pattern, "And there's a third: you also notice ...", which Michael hasn't seen on its own.

**Small calls made on Michael's behalf:** none.

**The Workshop's note** that "only 1 of 2 traces" is linked is fixed by Quill for scenes with three, on `claude/maniac-scene-check`.

**Measured:** `test_maniac_scenes` (17 checks; six fail without the change), and the suites on evil's roles, faked quiet nights, the Breathstealer, the
night order, the Poisoner's choice, renamed roles, the review fixes, alibis and walking claims.

**Not measured:** whole games with a Maniac: how often a scene has three, or how the town does. How random its choice of victim is comes next, with
figures for Michael.

**Proposed for the backlog:** nothing.

Claude-Beadle
