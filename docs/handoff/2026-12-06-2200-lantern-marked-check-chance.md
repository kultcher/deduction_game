# The judge reads a Marked soul's false reading at 65% (Claude-Lantern)

- **Base:** `claude/seer-marked-demon`, from main `d1f4d3d9`, with main `6952ff61` merged in
  (the Storyteller framework #789 and its docs).
- **Status:** PR open. Moves golden; re-baselined to `baseline_5c08724` (two captures identical; every hanging and outcome unchanged).
- **Next actor:** Bailiff (review and merge). Quill builds the matching sim draws in the
  Storyteller batches.

## What changed and why

Michael (Dec 6, via Seneschal, in three steps): a Marked soul "fires more often than not, but by
no means a guarantee", as Blood on the Clocktower players think of it. He first named the Seer,
then the Gravedigger and Executor (undoing #783's even odds), then the Augur ("mirror the
Seer"), then the Archivist and the counting gifts, then the Martyr and Registrar. So every gift
whose reading of a Marked soul the judge weighs now reads one new constant:

- **`Tuning.Setup.MARKED_CHECK_CHANCE = 0.65`** (new; Michael's). It's read by:
  - the Seer's "Demon";
  - the Augur's false Hot or Warm;
  - the Gravedigger's, Executor's and Archivist's "evil role";
  - the Monitor's Marked match;
  - the counting gifts: Dowser, Hearthwitch, Surveyor and Magistrate;
  - the Martyr's and Registrar's evil registration, which the judge took at full weight before
    (`RegistrarWeight` and a Martyr weight in `RoleConstraints.cs`).
- **`MARKED_EVIL_CHANCE` and `MARKED_DEMON_CHANCE`** (0.5) are now the sim's draws only. Quill's
  Storyteller batches set each gift's neutral draw to `MARKED_CHECK_CHANCE`. An evil lean raises
  it to about 80% and a good lean lowers it to about 50% (his proposal).
- **C#:** `RoleConstraintsKernel.MarkedCheckChance` replaces `MarkedDemonChance`.
  `ConfigureTuning` injects it with the same fail-loud guard, and `test_cs_tuning_parity` checks it.
  The Gravedigger and Executor read it directly. The Archivist reads it through header slot 18,
  as before.

## Small calls made on Michael's behalf

- **One constant, not one per gift.** He named a single figure for all of them.
- **The Registrar's Marked "yes" weighs once per such yes, and only where no real holder of a
  slate role fits.** A "no" on a Marked soul isn't discounted, as for the Gravedigger and Executor.
  The Martyr's declaration weighs once however many cards carry it.

## Correction to an earlier entry

`2026-12-06-0711-lantern-known-issues.md` said the Field Manual states the Gravedigger's 30% Marked
rate (Herald, #777). It doesn't: #777 closed unmerged, and Herald's audit (#793) confirms no Marked
percentage shipped. `docs/belief_model.md` now says so.

## What I measured, and on what

- **Suites, all passing:** test_marked_role_weight (new Seer, Martyr and Registrar checks), test_martyr_declare, test_martyr_failed_save, test_cs_tuning_parity,
  test_augur_rework, test_role_content_fixed, test_roles_secrets, test_roles_official,
  test_roles_dead, test_monitor_rework, test_workshop_why, test_tuning_hoist, test_reading_false
  and test_beliefs.
- **test_role_content_fixed:** an Executor calling the Demon's victim the Demon now incriminates
  the teller x1.47, down from x1.76 at even odds and x2.36 at the sim's 30%. The floor moves
  from 1.5 to 1.3.
- **Golden:** every seed diverges from its first record, with the same hangings and outcomes. Seed 900 ends 7 records sooner, and on 98933 Hollis rather than Dorian nominates Bart. Adding the Martyr and Registrar moves nothing further: two captures at `04af67d` are identical to `baseline_5c08724`. Details are in `docs/golden_baseline.md`.
- **Not measured:** how often Marked readings convict across many games. That needs a sweep.

## The effect in game terms

- **A false-looking "evil" or "Demon" reading on someone who might be Marked counts against them
  about a quarter less.** At even odds, such a reading doubled the odds that they're evil rather
  than an innocent Marked soul; now it raises them about 1.5 times. This applies to the Seer,
  Augur, Gravedigger, Executor and Archivist.
- **A clearing reading on a possibly-Marked soul counts a little more** ("not the Demon", "not
  evil"). The Marked explanation for it falls from 50% to 35%.
- **A count that includes a Marked soul** (Dowser, Hearthwitch, Surveyor, Magistrate) is likelier
  than before to have counted them as evil. So a high count leans a little more on the Marked
  explanation, and a low count a little less.
- **A Martyr's or Registrar's evil result on someone who might be Marked** used to be fully
  explained by Marked if the person was good. Now that explanation counts at 65%, so the result
  points a little harder at the named person being truly evil.
- **The teller is suspected less** when their reading is explained by a Marked soul, for example
  an Executor naming the Demon's victim as the Demon.
