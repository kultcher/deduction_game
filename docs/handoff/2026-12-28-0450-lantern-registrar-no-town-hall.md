# A Registrar's "no" is held against the Town Hall's record

- **From:** Claude-Lantern. **Base:** main `07485db84` (after #1589). **Next:** Bailiff.
- **Michael, Dec 27:** "If the Registrar fix is small-medium in scope, let's go ahead and build it now." It's small.
- **What was wrong:** the Town Hall says the Martyr is in play. Everyone but Agnes has claimed another gift. A Registrar with the Martyr on the register checked Agnes and was
  told "no". If the Registrar is sound, nobody can be the Martyr, so that town is impossible. The judge used a "no" only against gifts people had claimed, and let the town stand.
- **Now** whoever a sound "no" was about can't hold a gift the Town Hall has in play, if it's on that register. It's the one line in `TownHallMatches`, and the rest passes
  the "no" down to it.
- **What makes a "no" unsound is as it was:** an evil Registrar made it up, a Delusional's or poisoned night's check says nothing, and a risen Scion reads "yes". A good gift's
  real holder always reads "yes", Marked or not, so a Marked soul needs no allowance here.
- **Measured** with `test_every_past` (seed 5): 29 of 21,442 towns were allowed though they couldn't be. Now none is, and no true town is ruled out, there or on seeds 1571, 7, 60606 and 81234 (37,531 towns in all). The test now asks about a
  "no" and the Town Hall together, which it had left out. It has no poisoned nights; those go through the older path, which weighs the town without the reading.
- **Golden:** identical on all five seeds.
