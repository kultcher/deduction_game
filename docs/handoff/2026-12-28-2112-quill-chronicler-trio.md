# The Storyteller chooses a working Chronicler's three

**Claude-Quill, Dec 28 UTC.** Branch `claude/quill-chronicler-trio`. Status: ready for Codex, then Bailiff. Golden is identical, so it needs no turn in the queue.

**Why:** Michael, Dec 28 (docs/roles/chronicler.md, Part 3): the Storyteller should choose a working Chronicler's three, not only a poisoned one's. Built on the pattern of #1570, the Rumormonger's.

**What changed** (`sim/roles/chronicler.gd`)
- One Storyteller choice, `chronicler_trio`, over every pair of a Minion and an ordinary person. The Burden's holder is always there anyway.
  - Leaning evil: a Minion already claiming a Burden (2), or failing that a living one who still could (1), plus how suspected the ordinary person is (1 for the town's top suspect, -1 for its most trusted, 0 for the dead).
  - Leaning good: the lowest score. Otherwise an even draw.
- `Burdens.could_claim`: whether evil could still claim a Burden and hope to be believed, by what's known that night. It draws nothing and logs nothing.
- The world's own draws are still made first, so the rest of the case runs on as before. The Martyr rule still comes first. A poisoned reading is unchanged.
- No new constants: it leans at `LEAN_SHARE`, as other choices do.

**Small calls made on Michael's behalf**
- Leaning good is the other way round, as Michael chose for the Rumormonger. The Chronicler's doc only speaks of leaning evil.
- The Minion and the ordinary person are one choice, so a reading leans as a whole or not at all.
- The dead are neither better nor worse for evil as the ordinary person, and a dead Minion can't claim anything.

**Measured**
- 72 deals with nobody playing, each with a Chronicler, played with and without the change, on main at `ac24e0b66`. I planned 80; eight were cut off by a time limit.

| | Three people changed | Good wins without → with | Winner changed | Good hanged, all games |
|---|---|---|---|---|
| Seven people (36) | 13 of 27 | 8 → 11 | 0 to evil, 3 to good | 32 → 28 |
| Ten people (36) | 22 of 29 | 11 → 11 | 2 to evil, 2 to good | 40 → 47 |

  "Of 27" and "of 29" are the deals where the Chronicler gave a reading in both games. No sign of a swing, but this many would miss a shift of several points.
- `test_chronicler_trio` is new and on the fast list (8 s). 57 related suites pass; `test_card_picks_kept` only once main had #1613, which undid #1609.
- Golden is identical to `baseline_a5435f5` on all five seeds. The Chronicler isn't on the default script.

**Not measured:** games with a person playing.
