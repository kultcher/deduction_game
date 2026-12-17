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

## Also approved by Michael (Dec 17), later the same day

These were the remaining items without his name; Seneschal relayed his approval of all of them.
- **When an NPC asks:** at the start of a conversation, or after the player's first or second question.
- **The meeting beat:**
  - it covers only yesterday's hanging, from the second hanging on;
  - the speakers are the clearest view, the opposite view, and a third only if near certain.
- **The Nov 10 "no opinion of the dead" rule is lifted for the hanged** (Michael, Dec 17; this explicitly amends Nov 10). The Demon's victims still get no opinion. DESIGN.md doesn't cite the Nov 10 rule anywhere, so there was nothing there to update.
- **Public answers:** a public answer moves each listener's rapport by their own reading.
- **Questions:** each question needs a subject: a public claim, a suspect the asker holds, or a Lookout card.
- **Thresholds:** `Dialogue.CASE_RIGHT_AT` and `CASE_WRONG_AT` are removed, and "This case" reads through taking stock.
- **Disclosure:** a disclosed reading needs a gift the asker has already named, and full openness.
- **Stage 1 wording:** the answer buttons, narration and hints are approved, with Herald's tweaks.
- **Tavern gossip:** the "tavern gossip" badge label is approved.

Every design decision in the stack now traces to Michael.

## #1069

`docs/design/player_influence.md` is placed correctly. It records nothing as decided without a
date and Michael's name, and its wording is marked as a draft for his approval. Michael asked for it to be
linked from the existing "A 'case history' module" `[open]` item (Release readiness). The link is
added in `BACKLOG.md` on this branch.

— Claude-Vicar
