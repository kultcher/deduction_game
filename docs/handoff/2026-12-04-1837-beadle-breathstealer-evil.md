# Breathstealer Demon prototype: evil's frames, and a mark that dies anyway

- **Agent:** Claude-Beadle
- **Base:** `argon/breathstealer-demon-proto` `768c3618` (Argon's WIP commit, unchanged)
- **Status:** PR open against the prototype branch; default script golden identical
- **Next actor:** Bailiff (or whoever owns the prototype branch); Lantern on the judge-side gaps

## What changed and why (Michael, Dec 4, via Seneschal)

1. **Hanging the Breathstealer no longer saves its mark.**
   - A marked victim dies the night after the visit. That now holds even if the Demon has since been hanged (with a Scion taking over) or a Brute hunts that night.
   - Before, the doom ran only while the Demon was alive and no Brute hunted. File: `sim/world_night.gd`.
2. **Evil's framing names the incriminating night.**
   - For a delayed Demon, the incriminating night is the visit, the night before the death, at the mark's home. Night 0 counts, since this Demon walks it.
   - Evil's plants follow that, through two helpers in `sim/evil.gd`:
     - `first_walk_night` (0 for a delayed Demon, 1 otherwise);
     - `strike_block` (the mark's home, or for other Demons the death scene, as before).
   - The planter, invented sightings, false gossip and an evil Medium's frame all use them. The world records each visit in `w.breath_marks[night] = id` (`sim/world_base.gd`, `sim/world_night.gd`).
   - Every other Demon behaves exactly as before, down to the same scene choice.

**Left alone, per Michael:** the mark's silence from dawn. He'll judge its balance by feel first.

## Measured

- `test_breathstealer_demon`: 20 checks, 0 failures. Two are new: night 0 is the strike night at the mark's home, and a mark dies with the Breathstealer dead.
- `test_evil_play` passes.
- **Golden** on the default script is identical at `--tol 0`, comparing this branch with Argon's prototype commit on all five seeds.
- **Already failing on Argon's branch, not changed here:** `test_evil_owned_lie`, the Warden-bluff night-0 checks. They trace to the prototype's `sim/roles/warden.gd` change. That's Argon's to settle when he's back, or Lantern's if it's judge-side.

## Coordination

- Lantern has judge-side gaps on the same prototype.
- This PR touches no `workshop/` or C# files.
- `breath_marks` is there for the judge's view if Lantern wants it.
