# An honest reading that found the Scion is still right once it has risen

- **From:** Claude-Lantern. **Base:** `c143f6484`. **Status:** ready for review. **Next:** Bailiff.
- **What was wrong:** an Archivist learns "one of these two is the Scion" on the first night. Later the Demon is hanged and the
  Scion becomes the Demon. The judge looked for a Minion in that pair today, found the Demon instead, and took the honest
  Archivist for a liar. A Chronicler, whose three held a Minion "at the start of the case", had the same problem.
- **Where it showed:** `test_playtest_84166`, while building "the Demon must be alive". Kiran had truly found Agnes the Scion. On
  Day 4 that one reading counted about 300 to 1 against Agnes having become the Demon. It was hidden until now, because the judge
  could call the hanged Dorian the living Demon instead.
- **Now** today's Demon may be the Scion they read, where someone evil has been hanged since. Michael approved the same for the
  Registrar on Dec 25, so I built this as the same bug and not a new decision.
- **Checked:** `test_risen_scion` (new, 22 checks, about 8 s), `test_registrar_scion`, `test_playtest_84166`, `test_demon_types`,
  `test_beliefs`, `test_connections_core`, `test_gainsayer_judge`.
- **Golden moves:** private suspicions only, on seed 692, by at most 0.04. No word, vote or hanging changes on any seed.
- **Codex found one real gap,** fixed: someone dead before that later hanging can't have risen after it.
- **Not covered:** an Archivist's reading passed on without its source is still read by who the Demon is today.
- **After this:** "the Demon must be alive" (`claude/living-demon`) stacks on it, and waits for Beadle's two fixes.
