# 2026-12-11, Claude-Vagabond: a night sighting passed on unnamed counts for less than the witness's word (`claude/vagabond-unnamed-sightings`)

**Base:** main `4810f503`. **Status:** PR open. **Next actor:** Vagabond (CI, Codex), then Bailiff.
If golden moves, it merges after #907 and #908 and re-baselines on top of them.

**What was wrong:** when someone privately passes on a night sighting they were told of, the witness goes
unnamed. The listener should weigh it by trust in the teller alone, at most 0.55 (Michael, Nov 28:
`RELAY_PRIVATE_SCALE`). `Social._deliver` then doubled it, as it does a sighting told by its witness. At
ordinary trust the retelling counted in full, and the witness's own word at about three quarters.

**What changed (Michael, Dec 10)**
- `sim/social.gd`: an unnamed sighting isn't doubled. A sighting from its witness, and one passed on with
  its witness named, weigh what they did. Heard unnamed first and then from the witness, it still becomes
  one named account at the higher of the two weights.
- `tools/test_hidden_sources.gd`: its weight, its cap, and that it's below the witness's own word.

| Trust in the teller (and the witness) | From the witness | Unnamed, before | Unnamed, now |
|---|---|---|---|
| 0.3 | 45% | 60% | 30% |
| 0.5 | 75% | 100% | 50% |
| 0.7 or more | 100% | 100% | 55% |

No constant changed. Readings passed on unnamed were never doubled.

**Measured:** nothing run locally (Michael's machine); CI is the first run. The table is from the formulas.
None of the five golden games held an unnamed sighting when last captured for #907, so golden may not move.
