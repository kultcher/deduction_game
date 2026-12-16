# Handoff — Gossip Upgrade Flag Strip & Psychologist Day-Role Summary Label

- **Agent:** Argon
- **Branch:** `argon/fix-gossip-upgrade-and-augur-label`
- **Base:** `origin/main` (`5e037493`)

## Summary
Two targeted bugfixes surfaced from playtest logs (`#67494`, `#94534`, `#14323`):

1. **Gossip-first cards stayed bricked after upgrading to named readings** ([game/game_board.gd](file:///c:/Users/kultc/OneDrive/Desktop/Godot/Demonologist/game/game_board.gd)):
   - When an anonymous tavern-gossip reading was upgraded in place by a direct named reading, the key-copy loop copied `tavern_gossip: true`, `workshop_usable: false`, and `pressable: false` from the old card onto the upgraded card.
   - Added `"tavern_gossip"`, `"workshop_usable"`, and `"pressable"` to the upgrade exclusion list alongside `["anonymous", "via", "source", "text"]`.

2. **Psychologist summary labeled day-timed readings as `(night N)`** ([sim/roles/psychologist.gd](file:///c:/Users/kultc/OneDrive/Desktop/Godot/Demonologist/sim/roles/psychologist.gd)):
   - `_default_summary()` hardcoded `"(night %d)"` for all `kind == "info"` facts, causing day-timed Augur (and Dowser) readings to read as e.g. `"Agnes's Augur reading (night 3)"` — making a day-3 morning reading look like a dead-person leak when Agnes died Night 3.
   - Now checks `C.role_def(role_id).day` and formats `"(day %d)"` for day-timed gifts and `"(night %d)"` for night-timed gifts.

## Verification
- Added `_test_gossip_upgrade_clears_rumour_flags()` and `_test_psychologist_day_role_summary()` to `tools/test_board.gd`.
- `tools/test_board.gd`: **0 failures** (all checks pass).
- `tools/test_gossip_tiers.gd`: **6/6 PASS**.
