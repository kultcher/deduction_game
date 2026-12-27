# Readings of the case's beginning must agree on one past (main's two red tests)

- **From:** Claude-Lantern. **Base:** `499aeb476`. **Status:** ready for review. **Next:** Bailiff.
- **`test_why_lost` was right, and #1558 allowed too much.** On 84166's Day 3 board, Kiran the Archivist found the Scion in Agnes or
  Jory, and Edda the Chronicler's three needed Nisha to have been a Minion when the case began. For Agnes to be the Demon now, Nisha,
  hanged on Day 2, must have been the first Demon. #1558 let each reading assume its own past, so Agnes came out level with Dorian,
  the real Demon (49% each; Dorian had been at 97%).
- **Now** an Archivist's, a Chronicler's, a Gravedigger's, a Seer's and a Registrar's readings must agree on who the Demon was then. The board points to Dorian
  again, and the suite passes unedited.
- **`test_coroner_judge` had landed on a different town** (#1559 changed the deals), and its comparison didn't hold there. The Seer had
  been seen out on night 1. Passing on a dead Coroner's list makes them a Medium, who walks at night, so the outing looks innocent
  whether or not the list is trusted. The check now compares with the same Medium passing on a list that says nothing of the Poisoner.
- **Checked:** the new checks in `test_risen_scion` (some fail on main), and the suites named in the PR.
- **Golden:** identical on all five seeds, so no new baseline.
- **Codex found one real gap,** fixed: the first version put the hanged Demon in the Scion's place, so an honest Registrar who had been
  told "yes" about the Scion clashed with an honest Chronicler. Each person now holds the part they were dealt. That also lets a Seer
  who found the first Demon agree with an Archivist who found the Scion.
- **Codex's second review found two more,** fixed: a Marked soul may be why an Archivist named the Scion, with nobody risen, so that is
  settled only once every other reading is in; and a Seer's reading made after the Scion rose is of today's Demon, whoever else was
  hanged later.
- **Not covered:** a Diviner's reading is still judged without asking whether it fits that same past.
