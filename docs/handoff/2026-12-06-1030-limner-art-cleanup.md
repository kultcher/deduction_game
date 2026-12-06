# 2026-12-06, Claude-Limner: unused portraits and art experiments deleted (claude/art-cleanup)

- **Agent:** Claude-Limner
- **Base:** origin/main `1e9db43a`
- **Status:** PR open. Presentation only. Golden can't move.
- **Next actor:** Bailiff to merge.
- **Decision:** Michael, Dec 6, directly: "old repo cleanup: delete the unused portraits and
  unused art experiments from the repo". No rush.

## What was deleted (36 files, about 84 MB)

I checked each against every script, scene and tool, including the paths the code builds
from names (`art/portraits/<id>`, `cast_expressions/<id>/<expression>`, the cottages and
interiors).

| What | Files | Why it was unused |
|---|---|---|
| `portraits_vn_poc/`, `portraits_vn_cast/` | 15 portraits, 2 READMEs | The older neutral faces. The papercraft portraits (`portraits_paper/`) have been everyone's neutral face since Nov 22; these were only a preloaded fallback that never fired, about 37 MB loaded at startup. |
| `cast_expressions/<id>/neutral-v1.png` | 14 | Unused for the same reason. The warm, harsh, concerned and sorrowful faces stay; they're still shown. |
| `portrait_expression_poc/constance-harsh-v1.png` | 1 | v2 replaced it. |
| `edda_ink_overlay_poc/` | 1 | Referenced by nothing. |
| `source/portraits.png`, `portraits_2.png`, `standees_2.png`, `standees_a.png`, `standees_b.png` | 5 | The generated sheets the old small portraits and standees were cut from. `tools/slice_sheets.py` loses those three entries, so rerunning it can't overwrite the papercraft recuts (`tools/art/small_portraits.py`, in the companion PR). |

## Code

- **`ui/vn_portraits.gd`:** the `LARGE` table of preloads and Constance's dead `neutral`
  entry are gone. A character with no papercraft portrait would now fall back to their small
  portrait. All 15 have one.
- **`tools/slice_sheets.py`:** the three sheet entries above are removed, along with the
  `CAST` list that only they used. The slicer still runs for the sheets that remain.
- **`assets/slices.json`:** the slicer's record. Its 20 entries for the small portraits and
  standees, cut from the deleted sheets, are removed (Bailiff's check). No game code reads it.
- **`assets/art/cast_expressions/README.md`:** says the neutral faces are gone, and why.

## Kept, though named "poc"

These are in use: `cottages_poc/` (the map's cottages), `interiors_poc/` (the conversation
rooms), `portrait_expression_poc/` (Constance's expressions) and `trace_items_poc/` (the
sources `tools/make_trace_icons.py` bakes the trace icons from). Renaming them is a separate
tidy-up I didn't make.

## Measured

- **Suites:** pass through the runner: `test_day_conversation_view`, `test_meeting_stage`,
  `test_map_graveyard`, `test_approach_vn`, `test_ui`, `test_playtest_release`,
  `test_kill_wheel` and `test_pacing`. Their logs show no missing-resource errors.
- **Golden:** not captured. No game logic changed.

## Worth knowing

- **`.import` sidecars:** they're git-ignored, and none is tracked. A working copy that had the
  deleted PNGs keeps their `*.png.import` files as untracked leftovers. Godot ignores them, and
  `git clean -X` on those folders clears them.

- **Size of a clone:** git keeps every deleted file in history, so a fresh clone doesn't get
  smaller. The working copy, imports and exports do. Shrinking history would mean rewriting
  it, which the rules don't allow.
