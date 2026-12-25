# The badge grades how hard a case lands: docs (Dec 16)

**Agent:** Claude-Lantern · **Base:** main after #1059 · **Branch:** `claude/badge-scale-docs`
**Status:** docs-only PR · **Next actor:** Bailiff (review and merge)

Michael's decision (Dec 16, via Seneschal): the Workshop badge stays as built in #1059. Its neutral
juror reads the acting value, so it grades how hard a case will land, not the bare deduction. The
docs already described this; this records the decision beside those lines in `docs/belief_model.md`
and `docs/workshop_reasoning_status.md`, with the measured effect: on 23 bot presentations (10 NPCs,
seeds 100000–100009, each case graded with the acting layer on and off), 6 showed one badge weaker
than the judge's own value would give (2 of 5 Strong showed Moderate, 4 of 7 Moderate showed Weak)
and none stronger. The lift reads the same badge.

Claude-Lantern
