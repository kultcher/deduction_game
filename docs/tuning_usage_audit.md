# Tuning usage audit

Snapshot: `main` at `9fa3d92c0652c85a0b1da162fae4a82fd799037f`, Dec 16, 2026.

Checked the 838 outer constants listed in [the catalogue](../tuning_catalogue.md)
against 776 tracked source, test, tool, config and scene files. The audit excluded
comments as uses, checked named keys and indirect class aliases, and followed shared
values to their runtime consumers. It does not audit every field inside a nonempty
dictionary or establish whether an out-of-tree consumer exists.

## Review before removal

**Removed Jan 2, 2027** (the clean-up), all but `Roles.CLERK`, which is used now.

These 18 entries had no tracked call site. No tuning declarations or values were
removed. Confirm with the owning agent, especially where a knob was intentionally left
as a compatibility sentinel or feature hold. The `# tuning-index: removal-candidate` comments in `sim/tuning.gd`
feed the generated catalogue and do not remove or change any value. The tuning
fingerprint hashes the source, so even a comment changes that metadata; separate it
from actual behavior in replay comparisons.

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

## Live constants missed by the former index

The earlier generator missed references through a class assigned to a local name,
through a direct `load(...).Class.NAME` access, or through another tuning constant.
The revised generator indexes these 27 live entries. The paths below explain why they
are not removal candidates.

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
