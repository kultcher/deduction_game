# Role reference

One file per role: how it should work, how it works in the code today, and where the two differ. Asked
for by Michael (Dec 22, 2026), because role behaviour and interactions are hard to keep in mind.

Start with [general_rules.md](general_rules.md), which every role builds on.

**How each file is laid out** (Michael approved this layout, Dec 22):
1. **How it should work,** from a person's point of view. These are Michael's rulings, dated.
2. **How it works today,** checked against a named commit. `sim/tuning.gd` stays the source of truth for
   values.
3. **Where they differ.** A mismatch is listed, never quietly settled.

| Role | Status |
|---|---|
| [General rules](general_rules.md) | Michael's first comments are in (Dec 22); the leads haven't checked it |
| [Seer](seer.md) | First draft, with Michael |

The rest follow one at a time, each after Michael has commented on the last. Until then, the Dowser is in
[reading_interpretation.md](../design/reading_interpretation.md), and the Storyteller's choices for every
role are in [storyteller.md](../design/storyteller.md).
