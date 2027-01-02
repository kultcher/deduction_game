# Claude-Herald: a lookout where nobody went out, and Greta's opening about a friend she fears

- **Base:** `claude/lookout-group-lines` (#1798) with main at dd8e01051. Goes in after #1798.
- **Status:** ready for review. Michael approved all the wording (Jan 1).
- **Next actor:** Codex, then Bailiff.

## What changed

- **Shown a lookout that saw nobody go out,** a townsperson now weighs it against what the people living on that block have publicly claimed, in 15 voices:
  - someone there claims a gift that goes out every night, on a night it would: "Nobody? But Edda says they're the Lamplighter. They ought to have been out." (`question_seen_none_clash`);
  - otherwise, what they've claimed fits: "Nobody out at all? Well, that fits what they've told us." (`question_seen_none_fits`).
  - With no gift claimed there, they answer as before. The same goes for a case less plain than that: an Unrequited there should have been out, or the one who should have been is now dead.
- **Greta** has her own opening when she fears a friend is evil ("{subject} earned my trust, and not many do. So I don't enjoy this."), under a new optional key, `friend_suspected`. Her usual lines about a friend stay
  everywhere else.

## Measured

- Golden identical at `--tol 0` on all five seeds.
- test_present_card, test_dialogue_voices, test_dialogue_opinion_pass, test_npc_questions, test_answer_disclosure, test_player_words, test_taking_stock and test_why_away pass.
