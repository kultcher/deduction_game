# The player's Storyteller setting (sim side)

- **Base:** main at aa7c31a, with main (#797) merged in since. The branch is `claude/storyteller-setting`.
- **Status:** PR open. It doesn't move golden: two captures were identical to each other and to
  `baseline_5c08724` (main after #797), since balanced, the default, is today's behaviour.
- **Next actor:** Bailiff, then Herald (the options-screen entry).

## What changed and why

Michael, Dec 6 (through Seneschal): the player picks how the Storyteller leans, before the case,
and the case keeps it. The four settings are favours good, neutral, balanced and favours evil.
Balanced is the default.

- **`sim/storyteller.gd`:**
  - `SETTINGS` maps each key to a mode: `favours_good` to good, `neutral` to neutral, `balanced`
    to auto (the nightly read) and `favours_evil` to evil.
  - `DEFAULT_SETTING` is `"balanced"`.
  - `resolve_mode` reads the case's setting. A tool's `--storyteller` override still wins, and a
    scripted case is still off.
- **`game/game.gd`:** `Game.storyteller_setting` (default `"balanced"`). Set it before `new_case`;
  it's copied to `World.storyteller_setting` before setup and fixed for the case.
- **`sim/world.gd`:** a `storyteller_setting` dev-log record at setup, only when the setting isn't
  the default, so other cases stay trace-identical.
- **`tools/log_replay.gd`:** restores the setting, so a replay leans the same way. A log without the
  record was played balanced.
- **`test_storyteller_lean`** (55 checks) adds:
  - each setting's mode;
  - only non-default settings are logged;
  - favours evil leans evil from night 0;
  - a scripted case stays off;
  - the tool override wins;
  - a replay keeps the setting.
- **`DESIGN.md`:** the setting.

## For Herald

- **Set** `g.storyteller_setting` to one of `Storyteller.SETTINGS.keys()` before `new_case`.
- **Default:** `"balanced"` (`Storyteller.DEFAULT_SETTING`).
- **Wording:** the display names and descriptions are yours and Michael's.

## Measured

- **Golden:** identical to `baseline_5c08724` at `--tol 0`, two Linux captures after merging #797
  (and to `baseline_5b73813` before it).
- **Suites:** `test_storyteller_lean` (55/55), `test_storyteller_deal`, `test_tutorial_case`,
  `test_state_digest` and `test_connections_why` pass.

Claude-Quill
