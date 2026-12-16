# 2026-11-30, Claude-Lantern: a refusal is an answer about that night (claude/refusal-as-answer)

- **Base:** `origin/main` at `eee9e133`.
- **Status:** ready for review. Golden is identical (no re-baseline).
- **Next actor:** Bailiff to review and merge, and Quill for the Test juror check (a refusal against a sighting reads close to a caught "home" lie, and one with nothing contesting it reads ×1.0).

## What changed and why

Michael, Nov 30 (playtest 90470): refusing to say where you were, while a sighting places you out, must cost nearly as much as a caught "home" lie. He approved `REFUSAL_ANSWER_WEIGHT = 0.85`.

- **Before:** a whereabouts refusal was built with no night, so the judge never set it against a sighting. Its only weight was the Stage 2 demeanor tell, at most +0.015.
- **Now** (`live_assessment.gd`): a refusal observed at night keeps that night and an `answer_weight`. That weight is `REFUSAL_ANSWER_WEIGHT`, times `CIRCUMSTANTIAL_REFUSAL_FEAR_DISCOUNT` for a fearful refusal. Gift refusals are unchanged.
- **The movement model** has a new card kind, `KindRefusal = 11`, in C#, with its GDScript mirror in `_observed`:
  - At home, good and evil refuse alike (1), so it shows nothing.
  - Out, it reads like the refuser's own "home", at the power `answer_weight`. The good use the card's out-rate (`GOOD_OWN_ALIBI_OUT`); the evil use 0.7.
  - A summoned good person's refusal says nothing.
  - It has its own kind, not `alibi`, so `source_doubt` and `case_graph` don't treat a refusal as a caught lie.
- **Wiring:** added to `relevant`, `movement_inputs` (and so the cache key), the pack, `_is_role_card` and `_is_movement_role_card`, Connections' `NIGHT_KINDS` (judged in that night's item), `jury.gd`'s `has_move`, and reason attribution's context.
- **The Stage 2 demeanor tell stays on top.**
- **Pending interaction:** Argon's brief item 1 (the human own-alibi rates) changes the evil 0.7 to 1.0. Whichever lands second updates `KindRefusal`'s evil branch. Item 1b (an alibi counts only on a contested night) needs nothing here: an uncontested refusal is already ×1.00.

## What I measured, and on what

- **`test_refusal_answer`** (new, 16 checks, added to the fast list), on the case "X is evil":

| | Player's sighting | An NPC's sighting |
|---|---|---|
| sighting alone | ×2.14 | ×0.81 |
| "home" alone | ×0.95 | ×0.95 |
| refusal alone | ×1.00 | ×1.00 |
| "home" against the sighting | ×7.49 | ×1.08 |
| refusal against the sighting | ×6.21 (85% of the lie, in log-odds) | ×1.08 (about the lie's) |
| fearful refusal against the sighting | ×4.58 | ×1.03 |

  - Against an NPC's sighting, which may itself be a lie, the refusal costs about the same as the lie, not 85% of it. "Home" also clears a little in the worlds where the sighter lied, and a refusal clears no one.
  - C# and GDScript agree exactly.
- **Suites:** these 13 pass: `test_refusal_answer`, `test_workshop_refusals` (one check updated, since it pinned the old no-night rule), `test_caught_lie_softening`, `test_caught_lying`, `test_caught_out_ladder`, `test_connections_cache`, `test_connections_core`, `test_own_alibi_lies`, `test_relayed_alibi`, `test_withheld_cost`, `test_workshop_live_activity`, `test_workshop_vote_and_alibi` and `test_movement_cache_order`.
- **Golden:** identical on all five seeds. The golden games are passive, and only the player asks where someone was, so they contain no whereabouts refusals.
- **Not yet measured:** how often a refuser seen out gets nominated. Passive games have no refusals (20 checked), so it's being measured with the active bot (20 games each, main and branch), and the result will be posted on the PR.
- **Noticed in passing, not investigated:** an NPC's sighting alone lowers suspicion of the person seen (×0.81 above). That's on main too.
