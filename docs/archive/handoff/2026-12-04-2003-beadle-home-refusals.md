# Home refusals

- **Agent:** Claude-Beadle
- **Base:** main `1f146a5e`
- **Status:** PR open; golden identical
- **Next actor:** Codex, then Bailiff

## What changed and why

Michael approved home refusals and `HOME_REFUSAL_CHANCE` 0.08 (Dec 4, via Seneschal).

**The problem:** nobody at home ever refused to say where they were, though the judge assumes a refusal from home is equally likely for good and evil. This makes that true. A refusal still leans "probably out", with real doubt, and it eases Steward's A9 (an honest hidden Night Watch read 3:1 toward evil).

**The change:** `sim/mind_answers.gd`, private asks only; the podium is unchanged. An NPC who was home now and then declines to say where it was:
- **The chance:** `HOME_REFUSAL_CHANCE × 2 × privacy`, the same roll for good and evil at home.
- **Consistency:** it keeps to its first answer for that night. A given alibi stays given, and a refusal stays a refusal.
- **Same as any refusal:** the same line, the low-trust distrust line where it applies, and the same `refusal` card. So a refusal sounds the same from home as from out.
- **No privacy, no roll:** an NPC with no privacy never refuses, and draws nothing.
- **Evil out:** unchanged.

**Lantern confirmed** the judge needs no change. It already scores a night refusal from home at 1.0 for both alignments, and the absolute rate cancels.

## Constant

`Tuning.Dialogue.HOME_REFUSAL_CHANCE` = 0.08, new and approved by Michael on Dec 4. In game terms, about 8% of home answers at middling privacy are refusals: 0% with no privacy, about 16% at the most private.

## Measured

- `test_home_refusals`: new, 6 checks, on the fast list. It confirms:
  - the same rate for good and evil (about 16% at full privacy);
  - 0% with no privacy;
  - it keeps to its first answer;
  - the refusal is the night's account.
- **Updated:** `test_conversation_nights` and `test_decision_inspector` count exact draws of other rolls. Their test NPCs now have no privacy, so the new roll doesn't enter those counts.
- **Also pass:** test_mechanics_sightings, test_own_night_knowledge, test_npc_interactions, test_refusal_juror, test_conversation_gifts, test_dialogue, test_evil_play, test_meeting_flow, test_roles_registry, test_social and test_social_credibility.
- **Golden:** identical to `baseline_8965700` at `--tol 0` on all five seeds. The passive golden player never asks where anyone was.
