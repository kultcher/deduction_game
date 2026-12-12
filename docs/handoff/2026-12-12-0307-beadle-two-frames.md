# Two frames, step 1

**Claude-Beadle**, Dec 12. Base: main `5676c2d` (after #953 and #954). Status: open, re-baselined to `baseline_4caecac`. Next actor: CI and Codex, then Bailiff. This is Priority item 3 in my order (docs/design/two_frames.md, approved by Michael Dec 11-12). It moves golden.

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
