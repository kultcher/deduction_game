# Two frames, step 3: the brakes

**Claude-Beadle**, Dec 12. Base: main `4c9ec3e` (main `bbd80e4` merged in). Status: open, moves golden (re-baselined to `baseline_57817fe`). Next actor: CI and Codex, then Bailiff (golden queue). Priority item: two frames, step 3 (docs/design/two_frames.md, section 6; Michael approved `FRAME_PLENTY` 0.6 as a baseline to tune from).

## What changed

- **Plenty:** `EvilFrames.town_chance` is the town's chance that someone is evil, from the readings told in public (FabricationCheck's neutral listener on the public cards), cached while the public record stands. A frame at `FRAME_PLENTY` (0.6) or more is braked once the Demon notices: an Insight roll (`FABRICATION_NOTICE_BASE` + `_INSIGHT` x Insight, the existing constants), once a day per frame, from its own seeded stream so no other draw moves.
- **One frame braked:** `EvilFrames.brake` sends evil's lies, plants and accusations to the other frame (`frame_for`, `push_target`, `plant_target`, and through them `bluff_target`).
- **Both braked:** no plant, accusation or nomination; a made-up reading that would add to either frame is swapped for another of its gift's readings that adds to neither (`Evil._spare_braked`; with none it's told as it is); an evil Medium frames nobody; the Changeling doesn't wear a braked scapegoat's face; an evil Night Watch's invented sighting has no fallback target. **Votes are unchanged:** evil still votes to hang either frame (`is_frame`).
- **Voices:** a second evil member doesn't publicly accuse a frame a teammate has already accused today; it turns to the other frame if no teammate has accused that one, or holds its tongue (`MindMeeting._mate_accused_today`).
- **Unbraked:** the Storyteller's rules (a broken Night Watch's murder-block sighting calls `frame_for(..., true)`), per Michael's settling question C.
- **Logged:** each brake is a `plan` think from the Demon, once a day per frame and outcome (noticed, missed, redirected, sparing everyone); each swapped reading is a `lie` think from its teller.
- `FRAME_PLENTY` added to `sim/tuning.gd`; the catalogue regenerated; DESIGN and two_frames.md updated.

## Measured

- **Suites:** `test_evil_frames` 72/0 (new brake checks: below plenty, one frame braked each way, both braked, unbraked for the Storyteller, a reading swap, the Insight miss, and a teammate's accusation). Also passing: test_evil_play, test_meeting_flow, test_reading_false, test_medium_night0_frame, test_changeling, test_roles_official, test_presentation_contracts, test_town_ui.
- **Golden:** two captures identical; four seeds move (see docs/golden_baseline.md).
- **Paired look, 30 passive 10-NPC games, seeds 1-30, main `4c9ec3e` against this branch:**

| | main | brakes |
|---|---|---|
| good wins | 16 | 15 |
| wrongful hangings per game | 0.87 | 1.07 |
| Minion frame hanged | 13 | 13 |
| Demon frame hanged | 11 | 17 |
| other good hanged | 2 | 2 |
| games where evil noticed a load | 0 | 9 (20 frame-days) |

  25 of 30 keep their winner. Of the five that flip (1, 21 to good; 7, 12, 29 to evil), three had no brake noticed: the split of accusations between two voices changes play too. The brake itself is rare at 0.6: a frame reaches it in about a third of games, and evil notices about two times in three. 30 games is small: these are directions, not effects.
- **Solver cost:** 4 passive games on seed 1: main 49 s per game-day, this branch 42 s per game-day (different games, so different lengths; nothing measurable).

## After Codex

- **One search for a swapped reading:** the night path searched the alternatives twice, and a second search could draw differently and come back empty. It now keeps the first result, as the backfill path does.
- **The Changeling's fallback:** with both frames braked, the "good soul the town suspects most" fallback could still pick a braked frame. It now leaves out braked frames while there's anyone else. `test_evil_frames` 73/0 (a new Changeling check).
- **Golden:** unchanged, identical to `baseline_57817fe` on all five seeds. Neither case comes up in them. Also passing: test_evil_play, test_changeling, test_meeting_flow, test_medium_night0_frame, test_frame_memory, test_frame_planter_fixes, test_storyteller_demon_frame, test_storyteller_frames.
- **Codex, second round:** the check on made-up readings could rework a brake-swapped reading back into one that adds to a braked frame. Its alternatives now leave those out (`Evil._alts_sparing_braked`), in the night path and the backfill path. `test_evil_frames` 74/0. Golden is unchanged (identical to `baseline_57817fe`), and the same suites pass.
- **Codex, third round:**
  - The Storyteller's broken Medium reuses `Evil._fake_medium_item`. It now passes `raw` and reads the frames unbraked (`frame_for`, `bluff_target` and `plant_target` take `raw`), as Michael's settling question C has it. An evil Medium stays braked.
  - An Augur's Hot or Warm names a place, not a person. For the brakes it now counts as adding to each frame who was at that place (Hot) or on its block (Warm) then (`Evil._brake_named`), and a Medium's relay counts as the reading it relays.
  - `test_evil_frames` 77/0. 27 suites pass, including all the Medium, Augur and Storyteller ones. Golden is unchanged (identical to `baseline_57817fe`).
- **Codex, fourth round:**
  - The recheck before an untold lie is first told now gets the brake-filtered alternatives too, so it can't undo a brake.
  - The town's chance is judged from `EvilFrames.heard_cards`. A dead soul's reading counts only once a public telling of it is logged, because a Medium's private retrieval marks it shared before anyone is told. A living holder's reading counts by its shared flag, as FabricationCheck reads it.
  - `test_evil_frames` 78/0. 10 suites pass, including test_fabrication_check. Golden is unchanged.
- **Codex, fifth round:**
  - The town-chance cache is also keyed on the count of public reading tellings, so a dead soul's reading told later is seen at once.
  - A dead holder's reading counts on a public telling alone, whatever its shared flag. A friend's relay after the death leaves it unshared, and a Medium's retrieval marks it shared untold.
  - `test_evil_frames` 79/0. Golden is unchanged, and the same suites pass.
- **Codex, sixth round:** the brake check now also runs on a reading swapped to spare the Demon frame, unless that reading is held, in the night path and the backfill path. Golden is unchanged, and the same suites pass, plus the Augur ones.
