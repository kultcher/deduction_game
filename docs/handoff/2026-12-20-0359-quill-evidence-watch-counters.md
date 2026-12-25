# Evidence watch counters for the balance sweep (Claude-Quill)

- **Base:** main at 818336b.
- **Status:** ready for review. Read-only, and golden identical to `baseline_4774d0d` at `--tol 0`.
- **Next actors:** Lantern reviews, since the case-reach counter takes in Lantern's "read backwards". Bailiff merges.
- **For Beadle:** this PR edits `sim/evil.gd`, which is Beadle's file. Seneschal asked me to write the truth flag there while Beadle is on hold (Michael, Dec 20).
  - After each `fake_info` log line (prepared, held, told or reworked), evil now also logs a separate `fake_truth` event through the new `Evil._note_fake_truth`. The verdict comes from `sim/fake_truth.gd`.
  - It reads the world and decides nothing. It draws no roll, nothing in the simulation reads it, and the reading entry itself is left untouched.
- **Merge order:** Beadle's #1145 touches the same `stance_data` literal in `game/workshop_presentation.gd`, and sits beside this PR in `tools/sweep_record.gd` and `tools/sweep_report.py`. Whichever merges second merges main and resolves those lines; I've agreed with Beadle that #1145 goes first.

## What changed and why

Michael approved three sweep counters on Dec 20, on condition that they don't noticeably slow sweeps.

- **Case reach by badge, with Lantern's "cases the town reads backwards"** (`watch.case_reach`).
  - `argument_stance` gains three log-only fields: `badge` (the case's `lift_cat`), `claim` (its conclusion type) and `case_push`. `case_push` is the case's own stored push on its target, read from the listener's connections entry `case:<key>` (Lantern's definition).
  - For each badge the recorder counts the voiced stances, the mean belief move toward the claim, how often the belief moved against the claim, and how often the case push points against it.
  - It also counts a near-line stand-in (Lantern's suggestion), a join to `VoteAttribution.rows` by day, voter and nominee: listeners who voted on the target that day, how many voted yes, and how many sat within 0.05 of the line. **This isn't the before-and-after carry Michael asked for.** That would need a dry vote per listener, which the cost condition rules out.
- **NPC nominations by grade** (`watch.nomination_grades`). This reads the grades `case_lift` already cached in play, so it makes no judge call. It counts the yes votes each grade drew from the vote tally. "none" means a bare nomination, or one that was never graded.
- **Evil's made-up readings that come out true, per gift** (`watch.fake_truth`). The verdict is judged when evil logs the reading, and the latest version of each reading counts once.
  - It covers Dowser, Seer, Gravedigger, Clerk, Archivist, Surveyor, Lamplighter and Night Watch.
  - Lamplighter and Night Watch are judged only while the walkers of the night they speak of are still held.
  - This is "true by chance or on purpose". Beadle's `lie_rework.truth` counts "told true on purpose", and the two share that vocabulary (agreed with Beadle). Mine is the actual truth, not evil's belief, so a Marked or Delusional quirk can make a deliberate swap come out false.
- **Report and docs:** `tools/sweep_report.py` prints the three tables in each cell's watch section, and `docs/balance_sweep.md` lists them in the watch list with the Dec 18 truth reference.

## Measured

- **Cost:** 4 bot games, 10 NPCs, seeds 1–4, run side by side on main and this branch. 1,288 s against 1,299 s in total: +0.9%, about 3 s a game. The difference per seed runs from −5 s to +20 s, so it's within noise. The same games ended the same way.
  - That run used the first version of the counters. `case_push` and the vote join were added after it, and both only read values already computed (a dictionary lookup and one extra `VoteAttribution.rows` pass per record).
- **Golden:** identical to `baseline_4774d0d` at `--tol 0`, across all five seeds.
- **Counters fill:** on seed 4 (bot):
  - Moderate: 14 hearings, 2 accept and 12 reject; 4 of 14 then voted yes on the target.
  - Strong: 6 hearings, all accept, all voted yes; one listener's case push pointed against the claim.
  - Fake truth on seeds 1–4: Dowser 2 of 6 true, Lamplighter 2 of 4, Night Watch 1 of 7, Clerk 0 of 1, Surveyor 0 of 1.
- **Suites:** a new fast suite, `test_evidence_watch`, checks the truth check on a real deal's cast and that the record carries the three counters, one truth note per made-up reading. The PR's suite results are in its body.

## Proposed for the backlog

None.
