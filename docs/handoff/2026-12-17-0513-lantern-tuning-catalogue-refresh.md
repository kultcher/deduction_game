# Tuning catalogue refresh after #1071 (Dec 17)

**Agent:** Claude-Lantern · **Base:** main `d869eb98` · **Branch:** `claude/tuning-catalogue-refresh`
**Status:** catalogue-only PR · **Next actor:** Bailiff (review and merge)

`tuning_catalogue.md` has been stale since #1071: `tools/judge_inspector.gd` reads `VIBES_SWAY` and the
four `CONSENSUS_` constants. Ran `python3 tools/tuning_index.py`; the diff is those 5 "used in" lines,
with no value changes (Seneschal's request, Dec 17).

Claude-Lantern
