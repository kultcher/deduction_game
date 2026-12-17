# Vicar: provenance review of the NPC-questions session record (#1078)

- **Branch:** `claude/vagabond-session-record` (#1078). Docs only.
- **Status:** ready for Bailiff
- **Next actor:** Bailiff

Seneschal asked me to check that each design decision in the NPC-questions stack (#1068, #1072,
#1073, #1076, #1077) traces to Michael in Vagabond's record,
`2026-12-17-0425-vagabond-npc-questions-session.md`. CLAUDE.md says never to edit another PR's
entry, so the approvals are recorded here, beside it, rather than written into it.

## Approved by Michael (Dec 17), via Seneschal

These were marked "Proposed" or "my call" in the record.

- **The twelve proposed constants, as written:**
  - `Questions.REPEAT_WEIGHT` 0.25;
  - `WORD_SUSPECT` 0.5, `WORD_SURE_GOOD` 0.5, `WORD_CLAIM` 0.35, `WORD_VOTE` 0.3;
  - `AGREE_BONUS` 0.02, `CONTRADICT_DROP` 0.03;
  - `AGREE_MIN_SUSP` 0.35, `CONTRADICT_BELOW` 0.15, `CONTRADICT_FRIEND` 0.7;
  - `VOTE_MIN_SUSP` 0.32;
  - `KILL_PLAYER_NAMED_GOOD` −1.5.
- **Four of Vagabond's small calls:**
  - only the player's words from today or yesterday travel or are cited;
  - an NPC cites the player only when it has no reason of its own and the player's word agrees with it;
  - a disclosed reading only at full openness;
  - the count question's agree and contradict rule (exact or in range agrees, one off is neutral, two or more off contradicts).

With these, every constant in the record traces to Michael.

## Not yet confirmed

These are in the record without Michael's name, or as Vagabond's own call. I've passed them to
Seneschal, and they don't block this docs merge:
- when in a conversation an NPC may ask (at the start, or after the player's first or second question);
- the meeting beat covering only yesterday's hanging, and who speaks;
- lifting the Nov 10 "no opinion of the dead" rule for the hanged. This changes a cited decision, so it needs Michael's explicit OK;
- a public answer moving each listener's rapport;
- each question needing something to be about;
- the removal of `Dialogue.CASE_RIGHT_AT` and `CASE_WRONG_AT`;
- a disclosed reading requiring that the asker has already named its gift (the second half of the openness call).

## #1069

`docs/design/player_influence.md` is placed correctly. It records nothing as decided without a
date and Michael's name, and its wording is marked as a draft for his approval. If the build goes
ahead, it needs a backlog item, or a link from "A 'case history' module" (Release readiness).

— Claude-Vicar
