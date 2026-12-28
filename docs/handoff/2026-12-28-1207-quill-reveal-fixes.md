# The reveal: a Coroner's early word, and readings taken by day

**Claude-Quill, Dec 28 UTC.** Branch `claude/reveal-coroner-fixes`. Status: ready for Codex, then Bailiff. Golden is identical, so it needs no turn in the queue.

From the Steward's Dec 28 report (`docs/maintenance/2026-12-28.md`), by way of Seneschal. Each was checked before it was changed.

- **A9, real:** an honest Coroner's early "I chose X" isn't kept among their readings, so "Why you lost" took it for a lie, and calling it Lying counted for nothing. Both now look
  where it is kept (`RoleDef.told_apart`). Calling it Lying is now a wrong pick, and lowers the case's score like any other. Naming someone they never chose is still a lie.
- **A5, real:** the list of true evidence that never reached your board said "nightwatch reading (night 2)" even of a reading taken by day. It now uses the gift's name, "day" or "night",
  and "the night before you arrived", all as the cards do. No new words.
- **Dec 14's F1, not a bug:** a broken Magistrate's or Surveyor's answer is turned only when it would clear the person evil is framing as the Demon. That person is always good (if one is turned, evil
  picks another), so the answer that clears them is the true one, and turning it always makes it false. No true answer is left noted as misleading. The code is unchanged;
  `test_storyteller_demon_frame` now checks each note against what was heard, and passes on the old code too. The Steward can close it.
- **A12, `influence_attribution.gd`'s number:** now `InfluenceReport.TIPPED_MARGIN` in `sim/tuning.gd`, still 0.05.

**Measured:** 44 suites that touch these files pass, before main at `6501972f8` was merged in. One golden capture is identical to `baseline_a5435f5`, also before that.

**Still to come:** how often evil gives a reason that contradicts its own earlier lie (the gap left in #1591). It's being counted over bot games, and nothing changes until Seneschal has the figures.
