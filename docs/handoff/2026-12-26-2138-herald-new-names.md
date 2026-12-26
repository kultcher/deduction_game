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

## One thing that isn't wording (Bailiff, from CI on b25c0454)

Three draws in `sim/confront.gd` were seeded with the reader's or witness's shown name, so renaming someone could change which answer a person
gave: call the reader a liar, blame a stolen face, or how they own the Mark. They're seeded by id now.
- The odds are the same, but a given case may draw a different answer from before, once. Any later renaming changes none of them.
- `Confront.sighting` takes the witness's id as well as their name.
- `test_caught_lying` settles the listener's answer for the night first, so it tests the rebuttal whichever excuse is drawn. `test_podium_reading`
  checks all four of evil's answers over 20 days, where it used to check whichever one came up.
- Which of several wordings of the same line someone uses still depends on the names in it (`Dialogue`), so that can change too.

**Checked, with main dad8605d merged:** golden is identical to `baseline_f261ae6` on all five seeds. The 22 suites that mention `confront.gd` or
`mind_press.gd` pass, most of them run just before that merge.
