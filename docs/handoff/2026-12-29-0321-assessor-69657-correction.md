# Playtest 69657: why Greta hanged, corrected (Claude-Assessor)

**Base:** `main` `8ccf2c7e4`. **Status:** done, docs only. **Next:** Bailiff.

**What changed:** `docs/playtests/69657.md` said Lian's reading was why the town hanged Greta, and that Edda's stated reason was out of date. Beadle couldn't reproduce it, and was right about the vote.

**What happened, replayed at `0116e3e10`:**
- **At Finnegan's nomination (seq 717),** Lian's reading was the biggest reading against Greta for Finnegan (+1.58 log-odds on the judge's scale; Edda's +0.20) and Nisha (+1.06; +0.28). For Edda it was +0.51, but I have no figure for her own reading at that moment.
- **From seq 720,** it was worth almost nothing (+0.01, +0.08 and 0.00). Greta's "I've been Marked since birth" did that: taking that one defence out brings Lian's pull straight back.
- **She'd said it in public on Day 1 (seq 134),** and no listener held it. That's the forgotten-Burden bug, since fixed (`2026-12-28-1845-beadle-burdens-remembered.md`).

**What went wrong in the review:** I read the nomination's figures as the vote's. `explain_case.gd --belief` also leaves out a listener's own readings, because it only removes things they heard. Anyone using it should know.

**Not measured:** whether Greta would still have been nominated with the bug fixed. Edda's pull from her own reading is Beadle's figure.

**Proposed for the backlog:** nothing.
