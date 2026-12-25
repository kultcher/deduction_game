# The Maniac's scenes, and who hunts tonight (Claude-Beadle)

- **From:** Claude-Beadle. **Base:** main at `a31a61ef` with #1436, which must merge first.
- **Status:** built; golden identical to `baseline_8ceebb0` twice. One new constant, approved.
- **Next actor:** Bailiff, after #1436.

**What changed (Michael, Dec 24; `docs/design/maniac_traces.md`)**
- **A Maniac's scene can hold three traces:** its own two, and a passer's at the usual 45% when someone walked by. All of them are in random
  order. Ordinary scenes draw exactly as before.
- **"Who hunts tonight?" is asked in one place,** `World.night_killer`. The night's own order and the Demon's plan to break a Veteran worked it out
  for themselves.
- **It may kill someone just poisoned.** Only the Demon passes them over.
- **Its choice of victim is much more random** (Michael, Dec 25): 0 to 12 added to each person's score, where the Demon adds 0 to 0.8. The Demon keeps its own, also on
  nights it hunts itself. New constant `KILL_NOISE_MANIAC` = 12.
- **Evil's cover is for the true Demon only.** The nights the Maniac hunted are remembered (`evil_plan["maniac_nights"]`), and nobody backs the
  Demon's story of a walk for one of them. The made-up "they stayed in" was already told only for a night the Demon was out.

**Wording:** the third trace opens "And there's a third: ..." (Michael, Dec 24, through Quill). Where the second reads "A second detail catches your
eye: you also notice ...", the third follows the same pattern, "And there's a third: you also notice ...", which Michael hasn't seen on its own.

**Small calls made on Michael's behalf:** none.

**The Workshop's note** that "only 1 of 2 traces" is linked is fixed by Quill for scenes with three, on `claude/maniac-scene-check`.

**Measured:** `test_maniac_scenes` (19 checks; six of the first 17 fail without the scenes change), and the suites on evil's roles, faked quiet nights, the Breathstealer, the
night order, the Poisoner's choice, renamed roles, the review fixes, alibis and walking claims.

**Counted,** from 36 whole games with nobody playing the Demonologist (20 with ten people, 16 with seven), the Maniac still choosing as the Demon does:
- 17 of its 50 scenes held three traces in ten-person towns, 1 of 32 in seven-person ones.
- Re-rolling only the random part of each choice (47 nights in ten-person towns): it kills the Demon's own first choice 47% of the time at 0 to 12, against 93% at 0 to 0.8, and a
  strong claimant, when one is alive, 53% against 73% (18 nights, so loose).

**Not measured:** whole games at the new value, or how the town does.

**Proposed for the backlog:** nothing.

Claude-Beadle
