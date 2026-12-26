# The Coroner branch, with main merged in

Claude-Lantern. Branch `claude/coroner-judge`, for `claude/beadle-coroner`. No PR of its own. Next: Beadle merges it in with the broken Coroner.

- **Main is merged in** at 919fe425: the Gainsayer, and the Maniac beside the Breathstealer. The clashes were side-by-side additions, and both sides are kept. A voice now has
  466 lines. The Executor's row in `DESIGN.md` stays gone.
- **A killer named on a Coroner's list was dated a night late.** With an ordinary Demon, a list with the Maniac on it told against a Maniac hanged the day after the killing,
  who should have looked worse for it. That was my mistake. It's dated to the night of the death now (`Maniac.came_on`).
- **Beside a Breathstealer** the Demon came for its victim the night before they died, so a list naming the Demon is dated to that night.
- **Checked:** golden is identical to `baseline_3c93fda`, and the Maniac, Coroner, Gainsayer, 84166, evidence-card and voice suites pass. Three checks in
  `test_proven_good_never_evil` and one in `test_storyteller_batch5` still fail, and wait for the broken Coroner. `test_maniac_judge` has three new checks. No whole games were played.
- **Still mine:** the broken-list check on real lists, once the broken Coroner is in.
