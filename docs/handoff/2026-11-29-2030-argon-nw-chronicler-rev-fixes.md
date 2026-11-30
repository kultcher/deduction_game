# Revenant+Night Watch fix, Night Watch kill priority, and Chronicler Night-2 + hiding

- **From:** Argon
- **Branch:** `argon/nw-chronicler-rev-fixes`
- **Base:** `origin/main` (`fb9458ce`)
- **Status:** Review follow-ups applied (Michael approved tuning values; Lantern approved `WorldDomain.cs`; Beadle/Seneschal + Michael follow-ups addressed).

## Changes

1. **Revenant + Night Watch unprepared-refresh bug (fixed all 8/8 sweep occurrences):**
   - Root cause (reproduced on sweep seed `100893`): when a good Night Watch was evil's `scapegoat` and turned evil via the Revenant curse, `evil_plan["scapegoat"]` still pointed at them, so `nightwatch.generate_bluff_reading()` fabricated `"I watched <block>: I saw <self> out"`, which `LiveAssessment` rejected as an invalid reading payload (`source in seen`).
   - `sim/world_meeting.gd` (`turn_evil`): immediately re-picks a living good scapegoat via `Evil._pick_scapegoat(self, "%s turned evil" % v.id)` (dropping old frames and logging the reason, with `""` fallback only if no living good remains).
   - `sim/roles/nightwatch.gd` (`generate_bluff_reading`): never inserts `n.id` into `seen` (neither from `n.intel` nor from `s`), and falls back to `n.home_block` if `s` is invalid or `self`.

2. **Night Watch Demon kill priority (`sim/tuning.gd`, approved by Michael):**
   - Added `"nightwatch": 3.5` to `KILL_CLAIM_BY_ROLE` and `"nightwatch"` to `KILL_IDENTIFIER_ROLES` → total public-claim threat **4.5** (just above Seer/Dowser/Augur/Confessor at 4.0, up from 3.0).

3. **Chronicler moved to Night 2 + hides before firing + late-bluff backfill (`sim/roles/chronicler.gd`, `sim/content.gd`, `sim/evil.gd`, `workshop/cs/WorldDomain.cs`, `sim/tuning.gd`, `DESIGN.md`):**
   - Moved Chronicler's single trio reading from Night 3 to **Night 2** (`min_gift_day = 2`, `is_valid_gift_time`, `gift_live_tonight`, `kill_claim_spent` after Night 2, `generate_reading`, `generate_bluff_reading`, `fake_medium_reading`, and `WorldDomain.cs` `obsDay == minGiftDay`).
   - Updated role descriptions in `sim/roles/chronicler.gd`, `sim/content.gd`, and `DESIGN.md:279` (`"On night 2, ..."`).
   - Added `Tuning.Roles.CHRONICLER_PRE_FIRE_HIDE = -1.2` (approved by Michael) in `score_public_claim` and `score_reveal_cost` when `w.day <= 2` and no Chronicler reading is in `info_log` yet, so Chronicler stops claiming empty-handed in public meetings on Days 1–2.
   - Overrode `score_disclosure_tier` in `sim/roles/chronicler.gd`: on Days 1–2 before firing, keeps ongoing-info guardedness (like Seer, without `-1.2`) so a Chronicler still confides in a trusted friend while staying guarded with strangers (NPC-to-NPC gossip already excludes `role_claim`, and player gossip hides its source via `hides_source`); on Day 3+ switches to `one_shot_gift` (`+0.3`).
   - Extended `Evil.backfill_start_reading` (`sim/evil.gd`) so an evil NPC switching to bluff Chronicler on Day 3+ backfills a Night-2 fake reading (`day = 2`).
   - Regenerated `tuning_catalogue.md`.

4. **`count_mix` optimization:**
   - Inspected `LiveActivity.cs` (`ListMixNext`/`ListMixAlt` recursive factor tree). Already cached behind `LiveActivity.cache`; deeper memoization is a heavier C# refactor, deferred to a separate perf PR.

## Verification

- `dotnet build Demonologist.csproj -c Debug --nologo -v q`: 0 errors.
- `python tools/run_gd_tests.py`: **6/6 suites passed** (`test_kill_score_roles`, `test_roles_official` with new Revenant+Night Watch & Chronicler pre-fire hide assertions, `test_roles_registry`, `test_workshop_regressions`, `test_nightwatch_bluff_teammates`, `test_cs_tuning_parity`).
