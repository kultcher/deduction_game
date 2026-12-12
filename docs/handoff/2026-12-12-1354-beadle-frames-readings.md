# Two frames, step 2: choosing from readings

**Claude-Beadle**, Dec 12. Base: main `f2d81ba`. Status: open, re-baselined to `baseline_ff89437`. Next actor: CI and Codex, then Bailiff. Priority item: two frames, step 2 (docs/design/two_frames.md, section 4; Michael approved `FRAME_READING_LEAN` 0.3 on Dec 12).

## What changed (in game terms)

- **Evil picks its frames partly from what the town has heard.** Each morning, a true reading a good soul has told the town that could mean a good person leans them toward the frame the reading's gift speaks to: a Seer's "yes" toward the Demon frame, an Archivist's pair toward the Minion frame, a Dowser's crowd toward either. Evil knows its own team, so a reading that holds one of them still points at the innocent beside them.
- **A lean, not a rule.** It adds `FRAME_READING_LEAN` (0.3, new) to the person's morning score for that frame, fading by the days since as public clears do, beside the existing momentum, fit, walker and dead-end parts. Each reading is noticed on the Demon's Insight roll each morning, from its own seeded stream (no other draw moves), so sharper evil follows them more often.
- Code: `Evil._reading_lean`, a "readings" part in `_frame_scores`. The gift's frame comes from `EvilFrames.entry_frame_kind`, so any gift is covered by its lie kind, with no per-role code.

## Small calls made on Michael's behalf

- The lean fades with `HEAT_FADE` per day, as public clears do (the design note didn't say).
- The Insight roll uses the Demon's Insight (the morning review is the Demon's decision).
- Only readings told to the town count for now; readings passed privately to an evil member aren't read yet.

## Measured (main `f2d81ba`)

- `test_evil_frames` 54/0: a Seer "yes" leans its innocent toward the Demon frame by 0.3 and not the Minion frame; an Archivist pair the reverse; with no Insight, nothing.
- Golden: two captures identical, and **identical to `baseline_e61290b`** on all five seeds: the lean moves scores but flips no frame choice there. Zero drift on golden, though behaviour changes in other games.
- These 13 suites pass: `test_evil_frames`, `test_evil_play`, `test_roles_evil`, `test_fabrication_check`, both Revenant suites, `test_roles_official`, `test_changeling`, `test_medium_night0_frame`, `test_case_script`, `test_tutorial_case`, `test_reading_false`, `test_meeting_flow`.
- Not measured: how often it changes a frame choice over many games. A paired look comes with step 3.

## After Codex and #971

- **Codex on #972:** a reading counts only once the town has heard it: a public "reading" event naming the same people since it was made (`_heard_publicly`). A Medium's private retrieval marks a dead soul's reading shared before it's told. `test_evil_frames` 55/0.
- **Golden:** on main before #971 the lean moved no seed. With #971 merged in it moves one: 42, from day 3, where the two names in Nisha's Dowser group are listed the other way round; the outcome is the same. Two captures identical; re-baselined to `baseline_e3a2712`, deleting `baseline_4bd56d3`.
- **Codex, second round:** a reading counts once the town has heard it, whoever told it (a friend's relay after a death leaves the teller's entry unshared), and a Medium's copy isn't counted again. `test_evil_frames` 56/0. Golden now moves four seeds against `baseline_4bd56d3` (42, 54875 and 900 from day 2, 98933 from day 4), each with the same outcome; re-baselined to `baseline_e3a2712`, replacing `baseline_80ecad2`.
- **Codex, third round:** a reading is matched by its identity (gift, teller, night made) rather than by the pair it names, so another telling about the same two people doesn't count, and the check no longer sorts the reading's subjects in place. A public reading event carries that identity; a Medium's relay carries the relayed reading's. `test_evil_frames` 58/0; also run: test_evil_play, test_meeting_flow, test_reading_false, test_medium_night0_frame, test_presentation_contracts, test_public_view_hangings, test_workshop_reasoning, test_town_ui, all passing. Golden moves on all five seeds (the new event data, from day 1's meeting); every seed keeps its winner, hangings and votes. Two captures identical; re-baselined to `baseline_dc3dba3`, replacing `baseline_e3a2712`.
- **Codex, fourth round:** a Medium's made-up relay credited to a dead teller carries the teller's gift and night, so it matched the real private reading. The identity now also holds whom the reading points toward evil and speaks for. `test_evil_frames` adds the case; the same nine suites pass. Golden moves only in that identity data (identical to `baseline_dc3dba3` with it ignored); two captures identical; re-baselined to `baseline_ff89437`.
