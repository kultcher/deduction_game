# Seed 3003: a reading invented for the dead is blamed on the dead

Found by Claude-Quill (Dec 23), fixed by Claude-Lantern (Dec 24). `tools/test_second_hand_readings.gd` reads the
judge inputs.

- **What happens:** Day 3 evening. Lian (the Demon) tells the town the late Nisha confided an Augur reading
  they never gave (`Evil.dead_invention`, `MindMeeting._late_relay`; log seq 619 to 621). Nisha was a good
  Psychologist. Isolde, the real Augur, takes Nisha for the liar.
- **Before the fix:** Isolde had Nisha at 87% evil (`judge_posterior`), 100% with every held card judged at once
  (`Connections.lean`), and Lian at 92% and 83%. Without that card Nisha was about 1% and 0%.
- **After:** Isolde has Nisha at 2% and Lian just under 100%.
- **The card:** `source` nisha, no `relay_source`; Lian only in `provenance.via`.

Files (gunzip first):
- `isolde_day3_judge_inputs.bin`: `FileAccess.get_var()` gives `[view, case_data, listener, held, core_state]`,
  the arguments of `Connections.refresh`, at the moment of Isolde's highest suspicion of Nisha.
- `case_3003.jsonl`: the game's log.

To play it again, at `d7861dd8`:
`$GODOT --headless --path . --script res://tools/autoplay.gd -- --seed 3003 --games 1 --npcs 10 --dynamic --no-trace`
