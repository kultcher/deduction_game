# Tuning usage audit

Snapshot: `main` at `9fa3d92c0652c85a0b1da162fae4a82fd799037f`, Dec 16, 2026.

Checked the 838 outer constants listed in [the catalogue](../tuning_catalogue.md)
against 776 tracked source, test, tool, config and scene files. The audit excluded
comments as uses, checked named keys and indirect class aliases, and followed shared
values to their runtime consumers. It does not audit every field inside a nonempty
dictionary or establish whether an out-of-tree consumer exists.

## Review before removal

These 18 entries had no tracked call site. No tuning declarations or values were
removed. Confirm with the owning agent, especially where a knob was intentionally left
as a compatibility sentinel or feature hold. Even an unused constant changes
`Tuning.fingerprint()` when its declaration is deleted, so separate the expected
fingerprint change from actual behavior in a replay/golden comparison.

- `Setup.MISLEADING_TRACE_CHANCE`
- `Roles.HEARTHWITCH`
- `Roles.CLERK`
- `Roles.RUMORMONGER`
- `Mind.NIGHT_DOUBT_CAP`
- `Social.SHARE_TRUST_BUMP`
- `Social.SHARE_ROLE_HINT_BOND_MIN`
- `Social.SHARE_ROLE_HINT_OPENNESS_SCALE`
- `Social.SHARE_ROLE_HINT_BOND_OFFSET`
- `Social.SHARE_ROLE_HINT_GOSSIP_SCALE`
- `Social.SHARE_ROLE_CLAIM_BOND_MIN`
- `Social.SHARE_ROLE_CLAIM_PRESSURED_BOND_MIN`
- `Social.SHARE_ROLE_CLAIM_PRESSURE_MIN`
- `Social.SHARE_ROLE_CLAIM_SLOPE`
- `Social.SHARE_ROLE_CLAIM_BOND_FLOOR`
- `Social.SHARE_ROLE_CLAIM_MIN_WEIGHT`
- `Meeting.ALLOW_UNANCHORED_PLAYER_NOMINATION`
- `Workshop.CHALLENGE_SOURCE_PENALTY_SCALE`

## Live constants that the generated catalogue can mislabel

The generated index can miss references through a class assigned to a local name, or
through another tuning constant. The 27 affected entries are live; don't remove them
on the strength of the raw generator output. The catalogue is intentionally unchanged;
this audit records the indirect call sites separately so regeneration cannot erase them.

- `Setup.GRAVEDIGGER_MARKED_EVIL_CHANCE`: `sim/roles/gravedigger.gd`, `sim/roles/executor.gd` (via `Roles.GRAVEDIGGER`)
- `Storyteller.ONGOING_INFO_BELOW_FLOOR`: `sim/storyteller_deal.gd` (local Storyteller alias)
- `Storyteller.ONGOING_INFO_CRITICAL`: `sim/storyteller_deal.gd` (local Storyteller alias)
- `Storyteller.EVIL_ID_EXCESS`: `sim/storyteller_deal.gd` (local Storyteller alias)
- `Storyteller.POSTHUMOUS_EVIL_ID_EXCESS`: `sim/storyteller_deal.gd` (local Storyteller alias)
- `Storyteller.PASSIVE_EXCESS`: `sim/storyteller_deal.gd` (local Storyteller alias)
- `Storyteller.SEXTON_NO_TARGET`: `sim/storyteller_deal.gd` (local Storyteller alias)
- `Storyteller.MEDIUM_LOW_INFO`: `sim/storyteller_deal.gd` (local Storyteller alias)
- `Storyteller.DELUSIONAL_THIN_TOWN`: `sim/storyteller_deal.gd` (local Storyteller alias)
- `Storyteller.DELUSIONAL_POISONER_THIN`: `sim/storyteller_deal.gd` (local Storyteller alias)
- `Storyteller.MARKED_ZERO_READERS`: `sim/storyteller_deal.gd` (local Storyteller alias)
- `Storyteller.MARKED_ONE_READER`: `sim/storyteller_deal.gd` (local Storyteller alias)
- `Storyteller.BLUFF_ACTIVE_INFO`: `sim/storyteller_deal.gd` (local Storyteller alias)
- `Storyteller.BLUFF_NO_INFO`: `sim/storyteller_deal.gd` (local Storyteller alias)
- `Storyteller.BLUFF_QUIET_PAIR`: `sim/storyteller_deal.gd` (local Storyteller alias)
- `Storyteller.BLUFF_WALKER_COVER`: `sim/storyteller_deal.gd` (local Storyteller alias)
- `Storyteller.BLUFF_NO_WALKER_COVER`: `sim/storyteller_deal.gd` (local Storyteller alias)
- `Storyteller.BLUFF_BRICKED_EXCESS`: `sim/storyteller_deal.gd` (local Storyteller alias)
- `Storyteller.EVIL_CLUSTER_10`: `sim/storyteller_deal.gd` (local Storyteller alias)
- `Storyteller.EVIL_CLUSTER_7`: `sim/storyteller_deal.gd` (local Storyteller alias)
- `Storyteller.PHANTOM_CHANGELING_SHARE`: `sim/roles/nightwatch.gd` (also covered by a regression test)
- `Storyteller.PHANTOM_CHANGELING_NEUTRAL_SHARE`: `sim/roles/nightwatch.gd` (also covered by a regression test)
- `Meeting.PROTECT_VALUE_ONGOING`: `sim/role_def.gd`
- `Meeting.PROTECT_VALUE_PROTECTION`: `sim/role_def.gd`
- `Meeting.PROTECT_VALUE_SPENT`: `sim/role_def.gd`, `sim/roles/chronicler.gd`
- `Meeting.PROTECT_VALUE_OTHER`: `sim/role_def.gd`
- `Meeting.PROTECT_VALUE_HORIZON_DAYS`: `sim/role_def.gd`
