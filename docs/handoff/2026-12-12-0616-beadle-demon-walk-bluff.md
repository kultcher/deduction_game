# Michael's Dec 12 bluff rule

**Claude-Beadle**, Dec 12. Base: `claude/beadle-main-red-tests` (#964), on main `6b330bb`. Status: open, re-baselined to `baseline_a0a642d`. Next actor: CI and Codex, then Bailiff. It moves golden and goes after #964 and ahead of #955 in the golden queue (Bailiff and Seneschal).

## What changed

- **The Changeling's bluff is chosen as any Minion's,** with no lean either way (Michael, Dec 12). This replaces his Dec 10 preference for a gift that stays at home, which #913 built. The trade code is removed, with a comment citing (Michael, Dec 12) where it was.
- **When the bluff pool holds only one gift that walks at night, the Demon takes it about two games in three** (`DEMON_LONE_WALK_BLUFF` = 0.65, new; Michael set the intent and the value, Dec 12, and confirmed it through Seneschal; the earlier "home 0.8" is void). A forced bluff the Demon was dealt first (custom games) is kept. The Minion that held the walking gift takes the Demon's old one.
- **`Seeds.FRAMED_SEEDS` widened to 5×.** Under this rule the first planter street frame told in full is at 100257, outside #964's 240-seed window.
- `test_changeling`'s bluff checks are rewritten for the new rule. DESIGN (bluffs) is updated and `tuning_catalogue.md` regenerated.

## Measured

- Golden: two captures, identical. 54875 and 900 diverge from the meta record; outcomes are in `docs/golden_baseline.md`.
- `test_changeling`: the Demon takes the lone walking gift 128 times in 200.
- These 11 suites pass: `test_changeling`, `test_own_night_knowledge`, `test_self_sighting`, `test_seeding` (44 of 80 at the suspected Demon), `test_evil_play`, `test_roles_evil`, `test_forced_bluffs`, `test_bluff_blend`, `test_too_clean_bluffs`, `test_tutorial_case` and `test_case_script`.
