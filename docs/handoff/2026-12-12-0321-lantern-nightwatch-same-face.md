# 2026-12-12, Claude-Lantern: the Night Watch sees the same face twice (`claude/nightwatch-same-face`)

**Base:** main `f4855b4` (#952). **Status:** PR open. **Next actor:** CI and Codex; Beadle reviews the
`nightwatch.gd` change; then Bailiff. **Golden:** identical to `baseline_5b4582b` locally, so it can merge any time.
Quill's phantom Changeling stacks on this.

**What changed (BACKLOG Priority 5, C16; Michael, Dec 12: read it literally)**
- `sim/roles/nightwatch.gd generate_reading`: the watch no longer names each face once. The Changeling wearing someone
  also out on the watched block now shows as that face twice, e.g. `[X, X]`. Each walker shows one face, so only that
  pair can repeat. Beadle agreed to this change in his file.
- `workshop/live_assessment.gd`: a Night Watch list may name a face at most twice (`_seen_valid`). Before, any repeat
  dropped the reading.
- **The judge** (`workshop/role_constraints.gd` packing, `RoleConstraints.cs` `FlagSameFace`): a repeated face means a
  living Changeling was out on that block that night.
  - A world where no Minion alive that night can hold the Changeling, or a script that can't deal one, fails the
    role check from a good watcher. So the list was a lie or a broken gift.
  - It names nobody as the Changeling.
  - The movement model already reads the list as a set, so a repeat changes nothing there.
- Checked: evil's made-up watch reports (`sim/evil.gd` `_rewrite_watch`, `fake_night_sighting`, `_frame_told`) read
  `data.seen` by membership, so a repeat is harmless.
- Docs: `docs/design/changeling.md` (the reading's line) and the change log in `docs/workshop_reasoning_status.md`.

**Measured** (local Linux): `test_nightwatch_same_face` (new, 6 checks, added to the fast list),
`test_nightwatch_whole_list`, `test_nightwatch_bluff_teammates`, `test_vigil_nightwatch`, `test_changeling`,
`test_workshop_live_activity` and `test_connections_cache` all pass. The golden capture is identical on all five seeds
(no golden seed shows the overlap). The fast list re-sort also puts `test_withheld_cost` back in order (Steward's note).

**On record: the Seer red-herring split, measured and dropped** (Michael, Dec 12; keeps #899's behaviour)
- **What was measured:** whether a good Seer's doubt about its own "yes" can be split into "probably my Red Herring" and
  "my gift was turned".
- **On what:** 42 doubted "yes" readings, seeds 3032–3095, 10 NPCs, passive, every day's meeting, main `761e4b8` plus a
  local prototype (never pushed).

| What actually caused the "yes" | Readings | Share the Red Herring explains (avg) | Left as "turned" (avg) | Voiced "turned" |
|---|---|---|---|---|
| Red Herring in the pair | 13 | 51% | 12% | 0 |
| Demon in the pair (a true yes, doubted) | 15 | 43% | 16% | 0 |
| Gift really broken | 11 | 63% | 7% | 0 |
| Marked soul in the pair | 3 | 24% | 50% | 3 (a flaw in the prototype) |

From the Seer's own view a broken gift's false "yes" looks like its Red Herring: both name a good soul, and the Red
Herring can be any good soul. So the split credits nearly all of every doubted "yes" to the herring, and the Seer would
almost never voice a turned gift. That's what #899 already does. Only consistency over several nights could tell them
apart, and Seers rarely live that long in these games.

**Observations** (not backlog items): the retired `lovers`/`sleepwalker` cleanup is parked with Beadle until Sleepwalker
2.0. Vicar keeps the note on the "Additional burdens" item.
