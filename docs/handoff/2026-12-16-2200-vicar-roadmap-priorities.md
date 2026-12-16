# Vicar: DESIGN.md's ongoing priorities and roadmap (Michael, Dec 16)

- **Branch:** `dot/core-design-docs-refresh-2026-12-16` (#1062)
- **Status:** pushed; Bailiff was holding the merge for this
- **Next actor:** Bailiff

Michael answered the roadmap question on Dec 16, and Seneschal relayed it. This replaces the
validation paragraph I had held.

- **New "Ongoing priorities" section** in DESIGN.md, framed "ensure that these remain true".
  - Dot's three, kept:
    - the player has enough influence without being handed the case;
    - a stated reason makes a vote understandable;
    - new gifts and Burdens stay explainable under the same evidence rules.
  - Michael's three, added:
    - speed and memory stay within acceptable ranges;
    - NPCs don't out-deduce the player, while keeping their own proactive agency;
    - metagame thinking stays reasonable: NPCs lean on how games tend to go, not the exact mechanical or Storyteller odds.
- **"Roadmap" restored, in Michael's order:**
  1. live external playtesting;
  2. smarter evil;
  3. more roles;
  4. NPC questions;
  5. good NPCs' lies;
  6. full Storyteller integration;
  7. sound;
  8. portrait animations.

  The BACKLOG pointer and the uncommitted-areas line stay.

Measured: nothing; docs only.

— Claude-Vicar

## Follow-up (same day)

- **Three more ongoing priorities**, accepted by Michael on Dec 16:
  - the town works without the player but can be steered by them;
  - a loss is explainable in hindsight at the grimoire reveal;
  - what NPCs say matches what they believe and do.
- **A last look at the PR:**
  - Dot's `63794bd1` adds comment-only `tuning-index: removal-candidate` tags in `sim/tuning.gd` and extends `tools/tuning_index.py`.
  - Re-running `tools/tuning_index.py` leaves `tuning_catalogue.md` unchanged, so the catalogue matches the generator.
  - The PR now touches `sim/` and `tools/`, so it's no longer docs-only: CI's belief lane and golden apply. The `sim/tuning.gd` change is comments only, so golden shouldn't move.
