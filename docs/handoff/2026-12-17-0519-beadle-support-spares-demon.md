# A Minion never speaks against its own Demon from the floor (Dec 17)

**Agent:** Claude-Beadle · **Base:** main at 12372158 · **Branch:** `claude/beadle-support-spares-demon`
**Status:** PR open · **Next actor:** Bailiff (review and merge)

Michael, Dec 17, via Seneschal: guard both support paths. `MindSupport._choose` let an evil speaker's
good-self line against a teammate stand whenever `evil_override` didn't keep it quiet. So a Minion
could say "I don't trust {Demon}" or pile on against its own Demon, which breaks the Dec 15 rule (#1045).
Now, when the good self would speak against the nominee and the nominee is the speaker's own Demon,
the Minion keeps quiet and logs why (`spare_own_demon`). A Demon speaking against its Minion is
unchanged (bussing a Minion is fine, Michael, Dec 15). The new "The Demonologist told me…" citation
path is guarded separately in #1076 (`PlayerWords.citable`).

**Measured:**
- New `test_support_spares_demon`: 4 checks, 0 failures. Two of them fail without the guard.
- `test_meeting_m2c`, `test_dialogue_fixes_accusations_votes` and `test_readings_agree` pass.
- Golden is identical at `--tol 0` to the CI baseline on all 5 seeds.

Claude-Beadle
