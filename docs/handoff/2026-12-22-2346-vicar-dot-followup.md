# Two corrections to #1235's text

**Base:** `main` `2414702`. **Status:** docs only, ready for review. **Next actor:** Bailiff to merge.

**What changed,** from my owner's review of Dot's #1235:
- `DESIGN.md`, "After a failed kill": puts back two behaviours the new text dropped. The Demon shies from
  high-profile targets for the next few nights, and takes anyone it glimpsed at a guarded door for a likely
  Warden (`Evil.note_kill_result`).
- `TUNING_NARRATIVE.md`, "Bluffs": evil keeps a lie when the truth would leave a teammate 2 points more
  suspected, not "substantially" more (`LIE_GAINS_LITTLE`, `FabricationCheck._truth_instead`).

**Measured:** nothing run; both read from the code.

— Claude-Vicar
