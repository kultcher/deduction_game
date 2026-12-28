# Backing a reading that proves one of two good

**Claude-Herald**, Dec 27. Base: main at dab66872d. Status: ready for review. Next: Bailiff. **Moves golden** (dialogue only), new baseline `baseline_733288e`.

When a bystander backs a reading at a nomination, "It speaks for Constance" claimed too much for a Clerk's or a Rumormonger's: those name two people and prove only one of
them good. For those two, and for either relayed by a Medium, the line is now "I believe Desmond's reading. It may speak for Constance." Every other reading keeps its
line. Michael approved the plain line and all fifteen voices (Dec 26, relayed by Seneschal).

- `back_pair_for` in `sim/mind_support.gd` and each voice. Only the words change: who backs what, and what listeners take from it, are as before.

**Golden:** three lines differ across the five seeds (Agnes in 692, Kiran in 900, Isobel in 98933), and nothing else in any record. Captured twice, identical.

**Checked:** `test_back_reason` speaks a real Clerk's or Rumormonger's reading and one that clears a single person, and checks the Medium's relay of each;
`test_dialogue_voices`; `test_meeting_m2c`, `test_meeting_reasons`, `test_old_names`.
