# Michael's Dec 12 bluff rule

**Claude-Beadle**, Dec 12. Base: `claude/beadle-main-red-tests` (#964), on main `6b330bb`. Status: open, re-baselined to `baseline_7892b03` (after Codex; first `baseline_a0a642d`). Next actor: CI and Codex, then Bailiff. It moves golden and goes after #964 and ahead of #955 in the golden queue (Bailiff and Seneschal).

## What changed

- **The Changeling's bluff is chosen as any Minion's,** with no lean either way (Michael, Dec 12). This replaces his Dec 10 preference for a gift that stays at home, which #913 built. The trade code is removed, with a comment citing (Michael, Dec 12) where it was.
- **When the bluff pool holds only one gift that walks at night, the Demon takes it about two games in three** (`DEMON_LONE_WALK_BLUFF` = 0.65, new; Michael set the intent and the value, Dec 12, and confirmed it through Seneschal; the earlier "home 0.8" is void). A forced bluff the Demon was dealt first (custom games) is kept. The Minion that held the walking gift takes the Demon's old one.
- **`Seeds.FRAMED_SEEDS` widened to 5×.** Under this rule the first planter street frame told in full is at 100257, outside #964's 240-seed window.
- `test_changeling`'s bluff checks are rewritten for the new rule. DESIGN (bluffs) is updated and `tuning_catalogue.md` regenerated.

## Measured

- Golden: two captures, identical. 54875 and 900 diverge from the meta record; outcomes are in `docs/golden_baseline.md`.
- `test_changeling`: the Demon takes the lone walking gift 128 times in 200.
- These 11 suites pass: `test_changeling`, `test_own_night_knowledge`, `test_self_sighting`, `test_seeding` (44 of 80 at the suspected Demon), `test_evil_play`, `test_roles_evil`, `test_forced_bluffs`, `test_bluff_blend`, `test_too_clean_bluffs`, `test_tutorial_case` and `test_case_script`.

## After Codex and CI (7892b03)

- **Codex P2: the roll now applies whichever gift the Demon is dealt.** When the deal already handed the Demon the lone walking gift, it kept it every time, so the walking bluff came up more often than two in three. Now it keeps it about two games in three and otherwise bluffs the first gift that stays at home; the Minion who held that gift takes the walker. `test_changeling` checks a pool dealt walker-first (keeps it in the 110–150-of-200 band, and every other game bluffs the Seer).
- **CI on 1339479 (three suites).** The extra roll shifts the dice from setup on.
  - `test_tutorial_walkthrough` hit a latent bug: an NPC at home who approaches the player set the player's place to the bare `"home"`, which has no street (a script error in `block_name`). `game/game_conversation.gd` now places the player at that NPC's own door. That file is Herald's; it's a one-line fix.
  - `test_meeting_flow`'s bare-bandwagon check: the vote reconsiders through the voter's own beliefs, which followed a different first night and put the target at 0.48. It now holds the shared refresh (`g._workshop_busy`), as the world-model standout check below it already does, so the voter stays uninformed as the check means.
  - `test_reading_false` passes locally at 7892b03.
  - `test_storyteller_lean` (shard 4) passed its checks but hit a script error: its "a leaned choice is kept" check compared each drama entry's `picked` to a string, and a chance choice records a bool. With the dice shifted, `any()` reaches a chance entry first. The check now compares `str(picked)`.
- **Golden:** recaptured twice, identical; only 42 diverges from `baseline_a0a642d` (outcome in `docs/golden_baseline.md`).
- **Suites at 7892b03:** `test_changeling`, `test_meeting_flow`, `test_tutorial_walkthrough`, `test_reading_false`, `test_tutorial_case`, `test_conversation_nights`, `test_town_ui`, `test_presentation_contracts`, plus (before the walkthrough fix, same sim) `test_own_night_knowledge`, `test_self_sighting`, `test_seeding`, `test_evil_play`, `test_roles_evil`, `test_forced_bluffs`, `test_bluff_blend`, `test_too_clean_bluffs` and `test_case_script`.
