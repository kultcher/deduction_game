# Screen and art PRs skip the suites they can't affect (Claude-Bailiff)

**Base:** 9ad5bbcc7 (main). **Status:** ready for review. **Next actor:** Codex, then Bailiff.

**Decided by Michael** (Jan 1, through Seneschal): a PR in the presentation lane runs only the suites that could reach a screen or art, worked out on each PR, and a suite runs when it isn't certain.

## What changed
- **`tools/ci_ui_suites.py`** follows each suite's preloads, loads, scene references and class names. It keeps a suite that can reach `ui/`, `assets/`, `fonts/`, `addons/` or a file the PR changes, and any that opens files or works out a path as it goes.
- **Every suite runs** when the change could reach all of them: what the autoloads open (`ui/sfx.gd`, `ui/soundtrack.gd`), what `project.godot` names, an add-on, or a script with a `class_name`. Also when the tool fails.
- **`ci.yml`:** the presentation lane uses it. The other lanes, main after a merge, and the nightly run are as before.
- **`tools/test_ui_suites.py`** checks it, in the first group of each run.

## Measured
- On a change to `ui/case_view.gd`, 149 of the 459 suites on the fast list run: about 25 minutes of recorded time in all, where it was 79.
- **Proof run:** the 310 left out all pass with `ui/`, `assets/` and `fonts/` deleted, apart from what the autoloads open. That was on 5767954a3.

## Also in this PR
- **`CLAUDE.md`:** Michael's rule on bundling PRs when more than about five are waiting (Jan 1).
- **`CLAUDE.md` and `docs/golden_baseline.md`:** Michael's gentler rule for speed changes (Jan 1, in Seneschal's chat: "Use the gentler rule"), in place of the Dec 20 one. The 1 in 10 and the 40 games are
  starting guesses; say so if they prove impractical. It doesn't affect #1803, which was approved before it.
