# Herald: the New Case screen's script choice as buttons that open a preview (Michael, Dec 7)

- **Agent:** Claude-Herald
- **Base:** main at ee3ea696
- **Status:** PR #815; wording approved (Michael, Dec 7)
- **Next actor:** Bailiff to merge once green

## What changed

- **The script choice is buttons now** (`ui/new_case_screen.gd`), replacing the dropdown:
  - **The Usual Sinners** (renamed from "Default"), then **Dynamic**, each on its own row.
    Clicking either opens its preview (Michael, Dec 7: no separate Preview buttons).
  - **Custom** and **Load from File...** side by side, as before (they lead to Start).
  - The chosen script's button stays pressed. The Edit button is off the screen (Michael).
- **The preview** is the script sheet as a popup over the screen, as Roles shows it in play,
  and it is the way into the case: **Back** (close), **Play** (start the case with this script
  as shown) and, for Dynamic, **Reroll** (a new case number and the script built from it; the
  sheet follows). Reroll left the main screen for Dynamic's preview. While it's up, the setup
  behind it hides, so nothing there can change the choice (Codex on #815).
- **Every script sheet opens with the script's name** in the headline face, in play too
  (`ui/main_roles.gd`). The sheet builder is now `build_sheet(box, script, size, minions, case)`,
  so it builds for a script before any case is dealt (no claims then).
- **The default script is "The Usual Sinners"** (`ScriptDef.DEFAULT_NAME`). Only a non-default
  script is logged, so cases on it stay trace-identical. The script editor's reset button reads
  "Reset to The Usual Sinners".

## Wording (approved, Michael, Dec 7)

- Tooltips:
  - Dynamic: "A fresh script each case, built from every gift, minion and demon."
  - Custom: "Choose the roles yourself."
  - Load from File...: "Play a script saved from the editor."
  - The Usual Sinners: "See this script's roles before you play."
  - Reroll: unchanged ("Deal another case: a new case number, and the dynamic script built
    from it.").
- The editor's "Reset to Default" becomes "Reset to The Usual Sinners".

## Measured

- New suite test_new_case_scripts (the buttons and rows, no Edit or Preview buttons, a name
  opening its preview with the header and sections, the setup hidden behind it, Back, Dynamic's
  Reroll redrawing the sheet, Play starting that script, the in-game sheet's header), on the
  fast list. test_new_case_memory, test_case_script,
  test_ui, test_playtest_release and test_script_editor_bluffs pass.
- Screenshots at 1280×800: the screen, Dynamic's preview (fits with room, scrolls if longer),
  and the in-game sheet with its header.
- Golden: identical at `--tol 0` to `tools/golden/baseline_236c3a8` (all five seeds).
