# Succession breaks earlier clears: checked, already held; cache key fixed

**Claude-Lantern**, Dec 20. Base: main 7704fae6. Status: PR open, zero drift (golden identical at
`--tol 0`). Next actor: Bailiff. Queued behind my tracker PR #1150 (Seneschal: don't hold up the
sweep); it touches neither its files nor the sweep's.

## What I found

The BACKLOG item (section 1, `[decided: check]`, Astra, playtest 55774) asked whether an old Seer
"no" stays limited to its own night across a Scion's succession. **It does.**
- RoleConstraints' Seer branch (`role_constraints.gd` slots 20–23, `RoleConstraints.cs`, "A" and
  "B") already weighs each reading against the Demon of its night. For each hanging since with five
  or more alive, with a Scion on the script, it adds the world where the hanged soul was the Demon
  then and today's Demon its risen Scion, at the Scion's odds. This is reading-note gap 1, Nov 21.
- NPC reasoning and the bot's juror both use this judge. Nothing in `sim/`, `game/` or
  `tools/analyst.gd` treats a Seer "no" as a lasting clear.

On a 7-person view, an old "no" on X moves X's chance of being the Demon now as follows:

| After the old "no" | Demon chance (0.144 before) |
|---|---|
| No hanging since | 0.045 |
| A hanging a Scion could follow | 0.061 |
| The same hanging, no Scion on the script | 0.045 |

## What changed

- **`tools/test_roles_secrets.gd`:** `_test_seer_no_before_scion` locks the "no" case in, with the
  no-Scion control. The existing `_test_seer_before_scion` covers only a "yes".
- **`workshop/role_constraints.gd`:** the cache key read only how many Minion roles the script has,
  not which. So a script with a Scion and one without, both with one Minion role, shared cached
  results in one process.
  - That's how my first control measured "no difference".
  - The key now holds the sorted roles.
  - Play is unaffected, because the script is fixed within a game. Golden is identical.
- **BACKLOG.md:** the item is closed and moved to BACKLOG_COMPLETED.md ("Checked, Dec 20").

## Measured

- test_roles_secrets passes all 27 checks.
- Golden capture against `baseline_4774d0d` is identical on all five seeds at `--tol 0`.

## Proposed for the backlog

None.
