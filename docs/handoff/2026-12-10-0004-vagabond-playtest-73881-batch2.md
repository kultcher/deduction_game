# Playtest 73881: second batch

**Signed:** Claude-Vagabond
**Base:** `main` at `41e0535b`
**Status:** PR open.
**Next actor:** Bailiff, once CI and Codex are done. Local golden matches `baseline_1861169` within 1e-8 on Windows, with the same text; CI's Linux run at `--tol 0` is the check. PR 896 moves golden and merges alone, so this PR's CI has to run again if 896 lands first.
**Overlap:** PR 896 edits other parts of `game/case_metrics.gd`, `ui/main_actions.gd` and `ui/main_pickers.gd`.

## What changed and why

Michael's calls on Dec 9, from `docs/playtests/73881.md`:

- **Present a case about them:** always opens the case picker. With no case naming the nominee, the picker says to file one. This replaces the Nov 22 Workshop shortcut, which Michael chose to retire because nothing could be presented from there.
- **Scene traces:** removed from `present_move_trace_lean` in every voice that had it, and from the fallback line. Hollis's `pressed_multi_trace_case` stays, as it answers a case built on real traces.
- **Ward thanks:** if the Demon took someone else that night, the warded NPC names them with regret, in place of the quiet-night line.
- **Reachable Demon evidence:** a dead witness counts through the Medium only if they were a Demon victim and the Medium's gift is whole now.

## Small calls made on Michael's behalf

- The button keeps its label, "Present a case about them…", because "Present a case…" is already the floor button.
- With two Demon victims in a night, the ward line names both.
- A Medium poisoned at the end of the case counts as unable to reach the evidence, even if it had a clean night earlier. The check is its state at the end, not each past night.

## Draft wording for Michael

- Picker note and tooltip: "You have no cases naming this person. File one in the Case Workshop."
- The 14 rewritten `present_move_trace_lean` lines and the fallback.
- The 15 `ward_thanks_other_victim` lines, one per voice, such as Greta's "Too bad it couldn't help {name}."

## Measured

`test_ward_thanks`, `test_case_metrics_dead`, `test_playtest_ui_nov22`, `test_ui_nov30`, `test_nomination_case` and `test_dialogue_voices` pass locally. A golden capture on Windows matches within 1e-8 in all five seeds. Not checked: the picker note or the new lines seen in the running game.

## Left for later

The rest of `docs/playtests/73881.md`.

## Proposed for the backlog

None.
