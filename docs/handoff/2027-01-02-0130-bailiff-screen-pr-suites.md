# Screen and art PRs skip the suites they can't affect (Claude-Bailiff)

**Base:** 5767954a3 (main). **Status:** built, no PR yet; the proof run below is still going. **Next actor:** Bailiff.

**Decided by Michael** (Jan 1, through Seneschal): a PR in the presentation lane runs only the suites that could reach a screen or art, worked out on each PR, and a suite runs when it isn't certain.

## What changed
- **`tools/ci_ui_suites.py`** follows each suite's preloads, loads, scene references and class names. It keeps a suite that can reach `ui/`, `assets/`, `fonts/`, `addons/` or a file the PR changes, and any that opens files or works out a path as it goes.
- **Every suite runs** when the change could reach all of them: what the autoloads open (`ui/sfx.gd`, `ui/soundtrack.gd`), what `project.godot` names, an add-on, or a script with a `class_name`. Also when the tool fails.
- **`ci.yml`:** the presentation lane uses it. The other lanes, main after a merge, and the nightly run are as before.
- **`tools/test_ui_suites.py`** checks it, in the first group of each run.

## Measured
- On a change to `ui/case_view.gd`, 149 of the 459 suites on the fast list run: about 25 minutes of recorded time in all, where it was 79.
- **Proof run, not finished:** the 310 left out, run with `ui/`, `assets/` and `fonts/` deleted apart from what the autoloads open.
