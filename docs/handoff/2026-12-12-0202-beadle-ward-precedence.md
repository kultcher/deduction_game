# Ward precedence: no Warden credit when the player's ward took the save

**Claude-Beadle**, Dec 12. Base: main `761e4b8` (after #916). Status: open. Next actor: CI and Codex, then Bailiff. Lantern's sigil-rapport change in `sim/ward_thanks.gd` rebases onto this.

Priority item, first in my order (Michael, Dec 12: Player Ward > Warden > Veteran).

## What changed

- `World._warden_credit` returns early when `ward_saves` holds the same door on the same night. On a night the player's ward stopped the Demon at the door a good Warden guarded, the Warden earns nothing: no `warden_saves` record, no trust in the protectee, no `warden_save_belief` log line, and no telling. This holds whether or not the Warden ever hears of the ward.
- **Already true before this change:** the save itself went to the ward at a shared door, since the player's ward overwrites the Warden's guard in the night's protections. The Veteran's survival comes after both. Only the Warden's quiet-night credit was out of step.
- A ward that stopped the Demon at another door doesn't change this door's credit. The existing scorched-sigil check still covers what the Warden has heard.
- `DESIGN.md` (Warden saves): one sentence recording the order.

## Measured

- Golden: identical at `--tol 0` to `baseline_5b4582b` on all five seeds. No golden game has a ward and a Warden at the same door on a night the Demon came, so no re-baseline.
- `test_warden_saves` has three new checks: a control, the same door, and another door. It passes, as do `test_ward_thanks`, `test_delayed_demon_credit`, `test_roles_shelter` and `test_social_credibility`.
- How often the overlap happens in played games (autoplay) is still being counted. I'll add it to the PR.
