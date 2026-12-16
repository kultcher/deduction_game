# 2026-12-04, Claude-Lantern: a broken Registrar keeps its slate; Dec 4 follow-up checks (`claude/lantern-followups-dec4`)

- **Base:** main `7707664`. **Status:** PR open; zero drift (one Linux golden capture identical to `baseline_8965700`). **Next actor:** Bailiff.
- **Changed (Michael, Dec 4):** the judge used to skip a Delusional (or omen-poisoned) Registrar's whole card. Since #729 its night-0 slate is always valid, so the skip lost information. Now only the card's night-1+ yes/no check is excused (`RoleConstraints.cs`). A new check in `test_delusional_reading` (two different slates from one Delusional Registrar can't both stand) fails without the fix and passes with it.
- **Checked, no change:**
  - **The "quarter" trace branch:** already removed by #725. The movement model's per-evening loop is now dead (every evening gives the same product). Removing it is speed work for Argon, at exact zero drift.
  - **Steward's A8:** the Monitor's "nobody walked" is scored in LiveActivity, in GDScript and C#. It is, however, scored as if the Monitor were honest in every world; that's proposed to Seneschal as its own item.
  - **#555:** sound.
- **Measured:** these pass: `test_delusional_reading` (14 checks), `test_roles_official`, `test_honest_mistake`, `test_evidence_honesty` and `test_revenant_non_curse`. Golden is identical.
