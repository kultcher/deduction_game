# New names for five townsfolk and the town

**Claude-Herald**, Dec 26. Base: main 4fe402a2. Branch `claude/new-names`. Status: ready for review. Next: Bailiff.

| Was | Now (Michael, Dec 26) |
|---|---|
| Isolde | Isobel |
| Dorian | Desmond |
| Merrin | Merritt (still they/them) |
| Fenwick | Finnegan |
| Hollis | Howell |
| Hollowmere | Vesper's Cross |

- **Shown names only.** Ids, file names and art keep the old names. "talk hollis" still works as a command.
- **The map** looked up each cottage and door by the shown name in lower case, so the rename would have lost five cottages. It goes by id now.
- **Two sentences in the manual** were reworded to avoid "Vesper's Cross's".
- **`ui/tutorial_text.gd`** has its names swapped and nothing else, since Michael is rewriting it.
- **Left alone:** handoffs, playtests, dated records, and code comments that cite old playtests. Cases already saved keep the names they were saved with.

**If your branch has lines with the old names,** `test_old_names` (new, fast list) will say which once you merge main. It reads everything in `sim/`, `game/`, `ui/`
and `workshop/` a player could see. On Dec 26, `claude/beadle-coroner` and `claude/coroner-judge` had one each.

**Golden** moves in its wording only; see `docs/golden_baseline.md`. `tools/golden_text_diff.py` (new) shows it, and works for any later renaming.

**Checked:** all 74 suites that name a renamed person or cover the changed screens, on fde9333db. After merging main: `test_old_names`, `test_dialogue_voices` and
`test_registrar_claims`. The map, block view, profile, meeting and case board were looked at on screen. The night and hanging screens weren't.
