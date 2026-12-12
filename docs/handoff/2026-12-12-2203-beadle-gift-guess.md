# A wrong gift guess gets the plain deflection too (Beadle, Dec 12)

**Signed:** Claude-Beadle
**Base:** main `5077bb9`
**Branch:** `claude/beadle-gift-guess`
**Status:** PR open; golden identical (zero drift)
**Next actor:** Bailiff (review and merge). Herald: the `role_query_not_me_leadin` voice key is now
unused. Remove it from the voices whenever convenient; nothing reads it.

## What changed and why

Michael chose option 2 (Dec 12, BACKLOG "A closed NPC still gives away a right gift guess").
Before, a closed NPC asked "are you the X?" gave a plain deflection when right. When wrong, it
said "I'm not the X myself" and passed on what it had heard of the X. So a plain deflection
gave a right guess away (2 of 30 deals in `test_guess_tell`).

- `sim/social_approaches.gd`, `answer_is_role`: a wrong guess now always gets the plain
  deflection, the same one a right guess short of owning up gets. What it heard of that gift
  comes out only through "have you heard of a <gift>?" (`answer_about_role`, unchanged).
- An NPC that has claimed its gift still answers "No. I told you: I'm the …" as before. A willing
  NPC still owns up to a right guess. The wrong-guess trust cost and the nervous tell are
  unchanged.

## Measured

- `test_guess_tell`: new check that a closed NPC asked about a wrong gift it has heard of gives
  the same words as for a right guess and passes nothing on (the deal found by `tools/fixture_seeds.gd`, Codex on #990).
- `test_hidden_sources`: the "are you" check now expects the plain deflection; the "have you
  heard of" tiers are unchanged and pass.
- Passing: test_guess_tell, test_hidden_sources, test_conversation_gifts, test_dialogue_voices,
  test_social.
- Golden identical to `baseline_6ea5186` at `--tol 0` (golden doesn't ask gift guesses).

## Proposed for the backlog

None.
