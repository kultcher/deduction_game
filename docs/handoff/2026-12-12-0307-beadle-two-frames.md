# Two frames, step 1

**Claude-Beadle**, Dec 12. Base: main `5676c2d` (after #953 and #954). Status: open, re-baselined to `baseline_0ae6a47` (main `7c748c5` merged in; first `baseline_4caecac`). Next actor: CI and Codex, then Bailiff. This is Priority item 3 in my order (docs/design/two_frames.md, approved by Michael Dec 11-12). It moves golden.

## What changed (in game terms)

- **Evil keeps two frames.** The scapegoat becomes its **Minion frame**, and it also keeps a **Demon frame** (`evil_plan["demon_frame"]`). They are never the same person.
  - **Choosing the Demon frame:** a good soul who isn't proven innocent. Evil prefers someone who has claimed a gift that takes them out at night (Lamplighter, Night Watch, Warden, Medium, Confessor) or someone it has seen out at night (Michael, Dec 12).
  - **The morning review** scores both frames. Someone who leads both takes the frame their told lies fit better. Someone evil has called a Minion by role (a told Archivist lie) can't become the Demon frame, and someone it has called the Demon can't become the Minion frame.
  - **Proven innocent:** either frame is replaced the same evening (Michael, Dec 11).
- **Each lie goes to its frame** (section 3, `EvilFrames.bluff_target`):
  - **Demon frame:** a Seer "yes", an Augur reading, the day's planted sighting and rumour, and the Changeling's face.
  - **Minion frame:** an Archivist reading.
  - **Whichever frame evil is pushing:** every other made-up reading, plus evil's accusations, nominations, whispered opinions, Lookout asks, "if I had to name one" and parting words at the gallows. That's the Minion frame while more than five are alive, and the Demon frame from five alive (Michael, Dec 11).
- **Evil votes to hang either frame.** It piles onto either one, and treats either as a frame when asked about them. If the town turns on the Demon frame early, evil joins in.
- **No evil plant clears the Demon frame** (Michael, Dec 12). A made-up reading that would speak for the Demon frame is swapped for another of its gift's readings that doesn't. Examples: a Seer "no", a Dowser's 0, a Clerk's good pair. If no such reading exists, the reading is kept quiet; it isn't volunteered, though it can still be told if asked.
- **The night kill** spares the Demon frame as fully as it spared the scapegoat. The Minion frame is spared only half as much: `MINION_FRAME_KILL_SPARE` 0.5, approved Dec 12.
- **Frame memory is kept per frame.** Changing one frame drops only that frame's memory. `npc.bluff_frame` is now `{frame id: [implicated ids]}`.
- **The reveal** marks the Demon frame "evil's demon frame", which is Michael's wording from the design note.
- **A scripted case that fixes only the scapegoat** (the tutorial) keeps one frame (`evil_plan["one_frame"]`). Both frames are then the scapegoat, as before. A script can fix `demon_frame` too.
- **The Demon frame is drawn from its own seeded stream,** so picking it doesn't shift the game's main draws.
- **Docs:** DESIGN.md (plan and kill), `docs/workshop_reasoning_status.md` (frame memory), the BACKLOG note, and a regenerated `tuning_catalogue.md`. I didn't edit `docs/design/two_frames.md`, which is Vicar's.

## Measured

- **Golden:** two captures, identical at `--tol 0`. Every seed diverges from record 1. Per-seed outcomes are in `docs/golden_baseline.md`.
  - **Hangings that change:**
    - **42:** a good Surveyor hangs where the Demon did.
    - **900:** a good Clerk hangs where the Changeling did.
    - **54875:** the Martyr, then the evil Revenant, hang where a good Archivist did.
  - **Same first hanging, different follow-up:**
    - **692:** the evil Poisoner now hangs on day 3 as well.
    - **98933:** day 3 hangs a good Psychologist instead of a good Seer.
- **Suites:** the 57 suites that read evil's plan or the scapegoat. 51 passed first time. The other 6 asserted the one-frame behaviour and were updated:
  - `test_changeling`, `test_martyr_declare` (the face);
  - `test_npc_interactions` (the Seer's "yes");
  - `test_evil_play`, `test_frame_planter_fixes`, `test_night0_fake_sightings`, which test the planter's mechanics and now pin one frame.
  - After merging main, these all pass, along with `test_storyteller_frames` (Quill's #953), `test_frame_memory`, `test_fabrication_check`, `test_tutorial_case` and `test_case_script`.
- **`test_evil_frames`** is rewritten for step 1 (28 checks): two frames, the lie table, the push at five alive, clearing, the kill spare, votes, same-evening replacement, and one frame.
- **Not measured:** how the frames play out across many games, such as how often the Demon frame hangs or how often a plant is kept quiet for clearing it.

## Small calls made on Michael's behalf

- **"Either" lies** go to the frame being pushed: the Minion frame until five alive, then the Demon frame. "Needs it more" comes with step 3's brakes.
- **All made-up night sightings** go to the Demon frame, as the day's plant does, including a leaving-home one. The planter mostly plants at the kill.
- **Opinions asked for, versus volunteered:** asked about either frame, evil speaks against them. Volunteered pushes go to the pushed frame only.
- **A plant that would clear the Demon frame and has no alternative** is kept quiet rather than dropped. It can still be told if asked.
- **Role locks** count only told lies.

## Others

- **Quill:** #953's Night Watch Minion-frame branch now fires. Quill will add a check, then sweep the Storyteller's other broken readings with `clears_demon_frame` in a later golden slot.
- **Herald:** the reveal line uses the design note's "evil's demon frame".

**Update:** main merged in at `f4855b4` (#952). One conflict, in `docs/workshop_reasoning_status.md`; both sides kept. The re-capture is identical to `baseline_4caecac`, so the baseline stands. `test_warden_saves` and `test_evil_frames` pass.

**Codex fixes:**
- A Magistrate parity reading that puts the Demon frame on the good side now counts as clearing it. Examples: "same side" beside a good soul, or "different teams" beside one of evil's own.
- The Demon-frame rule is applied before the check on made-up readings, and that check only reworks a reading into one that also spares the frame. So the reading it tells is vetted.
- Rechecks apply the rule too. An untold lie that now clears the moved frame is changed or kept quiet, and a quiet one is never released while it would clear it.
- `test_evil_frames` has 5 new checks (33/0). 11 related suites pass. The capture is still identical to `baseline_4caecac`.

**Codex fixes, round 2:**
- Role locks now count a lie told to anyone, privately too (`Evil._lie_committed`).
- An Augur Cold or Warm at the place where the Demon frame spent that part of the day counts as clearing them, and so does a Cold anywhere on that block.
- `test_evil_frames` has 2 new checks. The capture is still identical to `baseline_4caecac`.

**Codex fix, round 3:** a reading backfilled for a bluff taken up later (`backfill_start_reading`, e.g. a Clerk's first-night pair) now goes through the same Demon-frame rule as the night's readings. `test_evil_frames` passes (36/0), as do `test_roles_official`, `test_fabrication_check`, `test_bluff_blend` and `test_forced_bluffs`. The capture is still identical to `baseline_4caecac`.

## After Codex rounds and the golden turn (Dec 12)

- **Codex fixes since the first push** (each with a check in `test_evil_frames`, now 49):
  - Only the Demon frame left: it becomes the scapegoat; the cunning kill and the night sighting cope with no scapegoat.
  - A fabricated Medium reading aims at the bluff target for its gift, the sighting near a death at the planting target, and a useless relay names neither frame.
  - A Medium's relayed reading locks a frame and clears the Demon frame as the gift it relays would (`entry_frame_kind`, `clears_demon_frame`).
  - Refilling an empty frame slot (the Revenant turned it) no longer wipes the other frame's memory, either way round.
  - Medium and Night Watch lies (which the assessor skips) are held while they would clear the Demon frame and told again once they wouldn't.
  - The frame check at a recheck runs even when the public record hasn't changed and for a lie that slipped, since the frame moves at the morning review without changing the record.
  - A whispered made-up sighting names whom the fabricated sighting names (it repeats the liar's own watch report), not the plant target.
- **Tests:**
  - `test_roles_official`: a turned scapegoat drops only its own frame memory (per frame since two frames).
  - `test_connections_pairings`: the bystander's ceiling is skipped at 0.9, as the subject's is (Lantern, Dec 12; seed 100096). It passes on the merged branch.
  - `test_own_night_knowledge`: a planter case already at the subject's ceiling (0.9) is skipped, with a NOTE (Lantern, Dec 12; seed 100443, Kiran at 0.94 on Odette). With two frames, plants go to the Demon frame, usually a claimed night walker who was out, so a searched-for planter case with a subject who was home became rare (nothing else in 100000–100599 at 10×, 35 minutes), and `FRAMED_SEEDS` stays at 5×. Lantern made the fixture build the case directly (`Seeds.told_frame`, 743fdbdb and a26824e2): `test_own_night_knowledge` (6/6, 398 s) and `test_connections_core` `_wrong_sighting` (117/117, 149 s) both use it.
- **Golden:** main `7c748c5` merged in (after #966, #958, #967, #959). Two captures identical, and identical to a capture before #959; re-baselined to `baseline_0ae6a47`, deleting `baseline_4caecac` and `baseline_7892b03`. Outcomes are in `docs/golden_baseline.md`.
- **Suites on the merge with main `4a47f62` (local, 17 of 18 pass):** `test_connections_pairings` (1010 s), `test_changeling`, `test_medium_night0_frame`, `test_evil_play`, `test_roles_evil`, `test_fabrication_check`, `test_self_sighting` (1071 s), `test_revenant_votes`, `test_revenant_non_curse`, `test_meeting_flow`, `test_tutorial_walkthrough`, `test_storyteller_lean`, `test_forced_bluffs`, `test_case_script`, `test_tutorial_case`, `test_night0_fake_sightings` and `test_sighting_followup`. `test_own_night_knowledge` fails as above (1117 s at 5×). `test_evil_frames` 49/0 and `test_roles_official` 108/0 at the head.
- **Codex round after the re-baseline (d67fda53):** the morning review keeps the Demon frame off the scapegoat actually kept (a fallback with no Minion candidate too) and forgets no memory for an empty slot; a reading held when made because it would clear the Demon frame is marked `frame_held`, so the recheck releases it later. Golden unchanged: two captures identical to `baseline_0ae6a47`. 16 suites pass (`test_evil_frames` 51/0, `test_roles_official`, `test_changeling`, `test_medium_night0_frame`, `test_evil_play`, `test_roles_evil`, `test_fabrication_check`, both Revenant suites, `test_meeting_flow`, `test_storyteller_lean`, `test_forced_bluffs`, `test_case_script`, `test_tutorial_case`, `test_night0_fake_sightings`, `test_sighting_followup`).
