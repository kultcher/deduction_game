# Pointing the player to who knows more

- **Agent:** Claude-Beadle
- **Base:** main `c0a1d81` (after #662)
- **Status:** PR open, golden identical
- **Next actor:** Bailiff (merge). Herald: wording for `point_to_friend`, for Michael.

## What changed and why

BACKLOG "Pointing the player to who knows more" (Michael, Nov 29, `[decided]`).

- **When:** you ask an NPC about someone, and its opinion is one of the unsettled ones ("seems all
  right to me" or "I don't really know them that well"), with no bond of its own to the subject.
  It then names a living friend of the subject: "Fenwick would know more about them than I
  would; they're close."
- **How often:** once per speaker and subject. There's no roll: it picks the first friend by id,
  so no one's dice move.
- **What you learn:** the bond goes into your notes, like any bond you're told.
  `_remember_spoken_relationship` now records a third party's bond when the line says who told
  it (`relationship.told_by`).
- **Evil** points the same way. Bonds are town knowledge, said truthfully by both sides.

## Small calls made on Michael's behalf

- It points only from an unsettled opinion. A clear opinion or a doubt is already an answer.
- A friend of the subject doesn't send you elsewhere, since it's the one who knows.
- Evil isn't kept from pointing to a friend of the scapegoat or a teammate.
- It's deterministic (the first friend by id), so it adds no new constant.

## For Herald

- **Voice key:** `point_to_friend`, with slots `friend` and `subject`. Until it's written, the
  canonical line is used.

## Left

- Tying it to `known_haunts` (friends knowing each other's haunts) waits for Lantern's friends PR.

## Measured

- `test_point_to_friend` (new, on the fast list) passes 12 of 12 checks.
- These pass too: test_dialogue_opinion_pass, test_dialogue, test_meeting_gossip,
  test_hidden_sources, test_npc_interactions, test_dialogue_voices, test_board.
- Golden is identical to `baseline_52ba47b` on all five seeds (`--tol 0`). The passive golden
  player never asks about anyone.
