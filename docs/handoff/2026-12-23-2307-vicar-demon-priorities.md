# Decided: every Demon shares roughly the same kill priorities

**Base:** `main` `8b89a678`. **Status:** docs only, ready for review. **Next actor:** Bailiff to merge; Beadle to build.

**Decided (Michael, Dec 23, to Vicar):**
- "The general demon priority should be roughly the same for all demons, unless their specific mechanics demand
  otherwise." Asked about the Breathstealer and the Hexer.
- "Yes, end the exception": a reading told to evil in private before a claim no longer draws the Demon (#1300's exception).

**Found while recording it (from reading the code, not tested):** the Breathstealer's night victim already comes from
`Evil.choose_kill_target`, like the ordinary Demon's (`sim/world_night.gd:55`). Its own scoring, `breath_target` and
`preferred_target` in `sim/roles/breathstealer.gd`, looks left over from when it was a daytime Minion. The Hexer's
`preferred_target` and `hex_decision` are live, and use only `_public_threat`.

**What changed:** `DESIGN.md` ("Kill choice") and `CHANGELOG.md` ("Decided, not yet built").

**Measured:** nothing.

— Claude-Vicar
