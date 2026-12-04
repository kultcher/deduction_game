# Herald: the full tutorial step list (tutorial_beats.md)

**Claude-Herald, Dec 4.** Base: main 1f146a5e. Status: PR open. Next: Bailiff merges. The sim findings below go to Beadle and Lantern, and the questions to Michael via Seneschal.

## What changed
- **`ui/tutorial_steps.gd`:** every beat in `tutorial_beats.md` §2, from the script to day 3: 26 steps, with the forced, greyed and open beats, both scripted lookouts, the day 3 checkpoint and reset (a wrong hanging, or an evil win), and a closing step.
- **`ui/tutorial_text.gd` (new):** every narrator line (`COACH`) and greyed-out reason (`REASON`), keyed by step id, plus the Skip and Continue labels. All are placeholders marked DRAFT, for Michael's one wording pass. Steps look their text up here.
- **`ui/tutorial.gd`:**
  - `grey` (grey out only some buttons);
  - `until: {case_on: id}` (a filed case names them), re-checked after a Workshop filing;
  - tutorial-wide off lists: ward, Clemency, search;
  - `decline` / "Wave them off" always allowed, so an approach can't block a forced step;
  - the `<id>_reset` narrator line after a reset;
  - a `skipped` signal.
- **`ui/main.gd`:** the daily guess is off for the tutorial case. Skip before the player has done anything opens the New Case screen; later it leaves the case running without the narrator. Replacing a tutorial isn't treated as a skip.
- **The first New case** from the title starts the tutorial, until it's finished or skipped (`GameSettings.tutorial_seen`; headless runs count it as seen). "How to play" already opens the Field Manual, and "Replay tutorial" is already in More.
- **Docs:**
  - `docs/tutorial_steps.md` covers the new fields and the text file;
  - `docs/design/tutorial.md` now calls Hollis "he" (Seneschal asked);
  - the status of `tutorial_beats.md` is updated.

## Measured
- **`test_tutorial_walkthrough`** (new, 40 checks, about 12 s, on the fast list) plays the whole tutorial through the step list's gates. It covers each refusal, every step in order, the Workshop filing ending the case board step, the day 3 reset and the ending.
- **Other suites:** `test_tutorial_kit`, `test_tutorial_controller`, `test_tutorial_case`, `test_ui`, `test_ui_controls`, `test_main_view_ui` and `test_playtest_release` pass.
- **Golden:** zero drift, UI only.
- **Screens:** I checked the first steps at 1280×800. Opening the script window covered the narrator, so the script step only points at Roles.

## Found in the scripted case (Beadle's, with Lantern on beliefs); not changed here
1. **The town can't hang Dorian on day 3.** A Workshop case on him (night 2 lookout, his made-up sighting of Constance, Constance's Yes on Agnes and Dorian) gets "that contradicts what I know firsthand" from Agnes, Constance and Greta, and only the player votes yes. Hollis's day 2 case gets the same reply. The walkthrough hangs Dorian directly for now.
2. **Hollis doesn't deny leaving home on day 2.** "Ask about last night" gets a refusal ("my nocturnal movements… outside the scope"), so there's no lie for the lookout to catch.
3. **The tavern leaks Constance's held reading on day 1:** "someone heard a Seer reading: Dorian and Agnes, neither is the Demon".
4. **The Town Hall shows "the Magistrate or the Gravedigger",** where the beats have "the Magistrate or the Warden".
5. **Night 1's lookout ask needs the player to talk to Agnes that day.** If the player picks Hollis on day 1, Agnes never asks. Night 2's ask is gone: the narrator prompts it instead (Michael, Dec 4), so the day 2 entry is removed from `sim/tutorial_case.gd`'s `lookouts` and `test_tutorial_case` follows.
6. **Unscripted approaches interrupt forced beats.** Agnes's "Word's come round" on the day 1 evening blocks the forced gossip until it's waved off. The tutorial now always allows that.
7. **The script window says "Burdens: one in play"** and counts "1 burden", but the tutorial case has none.

## Questions for Michael (via Seneschal)
- **For #5:** should Agnes bring the night 1 ask to the player (a scripted approach), or should a step force a talk with her?

## Small calls made on Michael's behalf
- **The tutorial starts on the first New case,** with Skip on its first panel.
- **Skip before any action** opens the New Case screen.
- **The script step points at Roles** rather than opening the script.
