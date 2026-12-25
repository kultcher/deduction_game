# 2026-12-25, Claude: the Gainsayer, an experimental role (claude/excisor)

Built with Michael in a session outside the standing ones, on a local snapshot of main (no git history; changes go back
as patches). Signed Claude, not a lead name.

- **Base:** a zip of main as of Dec 24 (the latest handoff entry in it is `2026-12-25-0204-vicar-dec24-night.md`). No
  `tools/golden/` or `assets/` in the zip (both `export-ignore`), so no golden capture was run (Michael: not for now),
  and UI suites that load art fail here for that reason alone.
- **Status:** built and tested locally; not reviewed. **Next actor:** Bailiff to review once it's a PR, with the leads
  below checking their parts.

## What it is

A good first-night gift, experimental, not on the Default script: "Starts knowing one Minion and one burden that
aren't in play, and one person who isn't the Demon." The design and Michael's Dec 24 rulings are in
[docs/roles/gainsayer.md](../roles/gainsayer.md), its Storyteller entry in
[storyteller.md](../design/storyteller.md#gainsayer). It started as the brainstorm's Excisor.

## Dec 24, later: the leads' answers (collected by Claude-Seneschal), as Michael ruled and adopted them

- **Michael's rulings:** it sometimes keeps one fact back and tells it later (built; its voiced lines aren't wired,
  Michael: not yet); under the evil lean a broken person fact names a good soul about one time in four, never the
  Demon frame (built).
- **Adopted:** all of Quill's Storyteller suggestions (Friendly's weighted draws and broken-Minion preference; 65% on
  Spiteful too; the Mark's own rate instead of a new Marked weight, which is removed); all of Beadle's bluff and kill-worth
  suggestions; Herald's role text and two warnings. Details in the role doc's Part 1.
- **Lantern's "three facts share one soundness"** needed no new work: the three facts are one reading and one check.

## What changed

- `sim/roles/gainsayer.gd` (new): the reading; broken under a neutral lean (each fact wrong three times in four,
  rolled separately, `Storyteller.SEER_BROKEN_WRONG`); broken under the evil lean (two lies and a truth or the
  reverse; the person is always the Demon or a Minion); evil's bluff and its alternatives.
- `sim/content.gd`: role entry, `GOOD_ROLES`, `INFO_ROLES`, `START_ROLES`, and the "town's affairs" hint family.
- `sim/tuning.gd`: `Roles.GAINSAYER` (`friendly_weight` 2.0, `hold_back_chance` 0.35, bluff person shares 0.2 the Demon
  and 0.1 a teammate: **proposed values awaiting Michael**; `bluff_delusional_share` 0.5 and `broken_person_good_share`
  0.25 are his), and `Evil.KILL_GAINSAYER_HELD_SHARE` 0.5 (Beadle's, adopted).
- `sim/roles/gainsayer.gd`: holding back (`release_reason`, `release_held`, `check_all` from `World._day_gifts`, and
  the meeting hooks); the kill worth while a fact is held (`Evil.kill_parts`); evil judging its reading
  (`FabricationCheck.believed_true`), so a reading that cleared the Demon falsely is taken for a Delusional soul's.
- `sim/script_def.gd`: the editor warns when a script leaves it nothing to name (Michael's wording, "its" for "it's").
- The judge: `SolverKernel.ContentGainsayer` (17) cuts towns where the person is the Demon or the town's burden is the
  one named; `workshop/solver.gd` packs it; reading validity, evidence fields, the case search's not-the-Demon mask,
  and the judge's gift list.
- `game/game_screens.gd`: the reveal's per-person line.
- `tools/test_roles_registry.gd`: `START_ROLES` now has five.
- New suites: `tools/test_gainsayer.gd` (41 checks), `tools/test_gainsayer_judge.gd` (9 checks); a Gainsayer case in
  `tools/test_second_hand_readings.gd`.

## What was measured

- `test_gainsayer`: real 10-person deals (seeds from 100000, the first that fits). Broken under a neutral lean, each fact
  false 0.78 to 0.79 of 400 readings of one deal.
- `test_gainsayer_judge`: a 7-person town's listener at the day-1 meeting. From a good, sound teller, the chance the
  person named is the Demon goes from 0.26 to 0.002, and the chance the named burden is in play from 0.26 to 0.003.
- 12 seven-person games to day 4 after holding back was built (seeds 100000 to 100011, passive play): no errors. Of the
  7 that reached day 4, 3 Gainsayers held the burden back; 2 had told it by then, and the third was killed holding it.
- 12 ten-person games to day 4 (seeds 100000 to 100011, passive play): no errors. In the 8 that reached day 4 the
  Gainsayer was good, had claimed in public and was still alive.
- The fast list, on this snapshot against the unchanged snapshot: see the PR body.

## For the leads

- **Lantern:**
  - Towns don't hold which Minion roles were dealt, so the Minion fact cuts nothing, and an Archivist naming the
    excluded Minion isn't caught as a contradiction (your answer suggested the clash; not built).
  - A kept fact told later is a second reading from the same night, checked on its own.
  - A reading that names a burden the listener knows is in play (their own) is taken as broken as a whole: its person
    fact then says little too. Per fact would be sharper. Michael ruled that a reading thought broken says nothing;
    is whole-reading right here?
  - The person check reads the town's Demon. After a Scion rises, a true "the Scion isn't the Demon" would read as
    false in towns where it rose. The Registrar's `ContentTargetNotDemon` has the same shape.
  - No source-doubt rule of its own, so a broken reading's "wrong three times in four, per fact" isn't modelled.
- **Quill:** the Storyteller entry (drafted, unchecked), and whether the evil lean's draws should log as one choice.
- **Beadle:** telling a kept fact when asked outright, or in last words, isn't built: neither path lets a reading out
  today. The hold-back and bluff values are starting points.
  - A Gainsayer killed at night while holding back takes the fact with it (seed 100010 of the 7-person probe below).
    A Medium relaying what the dead never said could reach it; not built.
- **Herald:** the reading's spoken wording ("I learned that the Poisoner isn't among us, that nobody is Marked, and
  that Agnes isn't the Demon") is a draft for Michael; no Field Manual entry or icon yet.

## Proposed for the backlog

None.
