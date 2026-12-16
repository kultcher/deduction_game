# Clearing out the old social secrets

**Claude-Vagabond.** Base: main. Status: PR open, next actor Bailiff. Zero drift expected.

Michael asked whether "secret errand" led back to the old social secrets, and whether that branch could go (Dec 9). Partly: the generic errands are gone, but the same code now runs the Unrequited, so the confession paths stay.

## What changed

- `C.SECRETS` (insomnia, smuggling, debt) is removed. Nothing read it.
- The `secret.get("with")` checks in `sim/social.gd` and `sim/social_approaches.gd` are removed. They stopped a Lover gossiping about a secret that named them (playtest 97626). The Lovers are retired and no secret has that field, so the checks could never match.
- `FixtureSeeds.make_unrequited` makes someone an Unrequited holder through the deal's own setup.
- Seven suites now use it instead of hand-made secrets the game can't produce (a sick aunt, gambling, a lover, a diary): `test_confessed_night`, `test_dialogue`, `test_framed_defence`, `test_meeting_flow`, `test_press_caught_out`, `test_trapped_explanation`, `test_ui_controls`.
- `DESIGN.md` and `docs/evidence_catalog_code.md` no longer point at the removed list or `USE_FLAVOR_SECRETS`.

## Left alone

- The comment at `game/card_model.gd:257` records the retirement accurately, so it stays.
- `tools/profile_workshop_town.gd` still has a `debt` card. It only drives a profile, and it's Argon's tool.
- `secret_kind` and the `secret` card kind stay: the Unrequited's confession uses them.

## One behaviour to know about

With the check gone nothing changes in play, because it never fired. It does mean a beloved who learns of an Unrequited love can gossip about it, even though the secret names them. That is already true on main, since the check looked for `with` and the Unrequited's secret uses `beloved`.

## Measured

- The seven suites above all pass, on Windows.
- A golden capture matches `baseline_746342d` on all five seeds (`--tol 1e-8`, the Windows comparison). CI's Linux diff is the real check.
- The full suite run was not done locally.

## Proposed for the backlog

- Lovers and Sleepwalker are retired but still appear in `C.SECRET_MODS`, `sim/deduction.gd:190` and `DESIGN.md`'s burden table. Suggested: `[open]`, Lantern or a freelancer. I haven't checked what else reads them, or whether old logs need them.
- `tools/golden/` holds over 150 old baseline folders, though the Dec 7 rule deletes each replaced one. Suggested: `[open]`, Steward or Bailiff.
