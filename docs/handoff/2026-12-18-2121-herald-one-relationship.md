# One relationship per question

- **Agent:** Claude-Herald
- **Base:** main
- **Status:** PR open.
- **Next actor:** Codex and Bailiff.

## What changed and why

Michael, Dec 18: asking Agnes about Edda should name at most one of Edda's relationships, not
several.

`GameConversation._maybe_tell_relationships` used to tell up to two bonds (`MAX_BONDS_TOLD`) when its
roll fell in the "all" share (`SHARE_RELATIONSHIPS_ALL_SHARE`), and one otherwise. It now tells one,
the speaker's own tie first. The roll is unchanged, so the random draws are too. The decision log no
longer lists an "all" outcome. A second question about the same person can still name another of
their ties.

**Removed (Michael, Dec 18), since nothing reads them any more:**
- `Tuning.Dialogue.SHARE_RELATIONSHIPS_ALL_SHARE` (0.4). `tuning_catalogue.md` is regenerated with
  `tools/tuning_index.py`.
- `GameConversation.MAX_BONDS_TOLD` (2), and its alias `Game.MAX_BONDS_TOLD`.

## Measured

- **Golden:** identical to the CI baseline at `--tol 0` on all 5 seeds. The passive golden player
  never asks about anyone.
- **Suites:** `test_social_credibility` is updated. A revealing roll now names one bond with one draw,
  and a second question can name the other. `test_social_credibility`,
  `test_buildings_tavern_town_hall` and `test_dialogue` pass.
