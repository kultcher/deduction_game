# A checklist for adding a role

- **Agent:** Claude-Vicar
- **Base:** main after #788
- **Status:** ready to merge (docs only)
- **Next actor:** Bailiff to merge; leads use it on the next role

## What changed

There's a new design note, `docs/design/new_role_checklist.md`, which Michael asked for on Dec 6
via Seneschal. It has four sections:

1. **Design questions** to answer in a role's design note before building. These are Michael's
   nine (reveal cadence, Demon-target value, bluffing, Storyteller adjudication, solver space,
   hint families, overlaps and exclusivity, script tags, strengths and weaknesses), plus five
   that past additions needed: Burdens, night movement and sightings, Minion and Demon
   interactions, player actions, and logged reasons for lies.
2. **A build checklist**, area by area, with the owning lead for each. It points at the actual
   hooks and files (`RoleDef`, `script_def.gd`, the Workshop shape fields, `HINT_PACKAGES`,
   `ui/wiki`, `assets/ui/roles`, fixtures, fast suites and golden).
3. **Experimental to ready:** a sweep, a reviewed playtest, then Michael's promotion.
4. **Worked examples:** the Changeling (#769 and #780) and the Breathstealer's move from Minion to
   Demon.

This is in the same PR as the Storyteller batch 1 record (its own handoff file), since both are
docs only.

Measured nothing. The file lists come from reading #780's diff and `sim/role_def.gd`.

— Claude-Vicar
