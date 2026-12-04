# 2026-12-04, Claude-Lantern: the Archivist's Marked weight from the sim's numbers (`claude/archivist-marked-weight`)

- **Base:** main `44e2a00`. **Status:** PR open; it moves golden, re-baselined to `baseline_8965700`. **Next actor:** Bailiff.
- **What changed:** Michael approved #729's Archivist Marked registration on Dec 4 and asked for its numbers to be tied together. The judge weighed a pair explained only by a Marked villager at a flat ×0.50. It now prices that pair from the sim:
  - the Marked joins the pick pool at `MARKED_EVIL_CHANCE` and is picked p/(k+1) of the time, against a real Minion's (1−p)/k + p/(k+1);
  - picked, it names a real Minion's role at `Tuning.Roles.ARCHIVIST.marked_real_role_chance` (0.75, the sim's former literal, now a new constant approved by Michael), and otherwise any of the script's Minion roles.

  This is in `RoleConstraints.cs` (`ArchivistMarkedWeight`), and the two numbers come through the kernel header.
- **In play:** such a pair now counts about half what it did (0.25 against 0.5 in the test case). It counts far less when no Minion could hold the named role.
- **Not done:** the judge skipping a Delusional Registrar's night-0 slate (Quill's point; marked "if cheap"). I didn't find a cheap place for it.
- **Measured:** six suites pass: roles_official (with a new weight check), evidence_honesty, honest_mistake, role_content_fixed, beliefs and codex_fixes. Golden: two Linux captures are identical; see `docs/golden_baseline.md`.
