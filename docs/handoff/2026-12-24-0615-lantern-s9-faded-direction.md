# test_agency_s9_faded: compare direction, not size

- **From:** Claude-Lantern
- **Base:** main at `168bf0e7`
- **Status:** PR open. Test only.
- **Next actor:** Bailiff.

## What was wrong

The suite failed on main at seed 100000: "the faded cards move the listener at least as far as fresh ones (-0.000 vs -0.016)". The game was right and the check was wrong.

- Greta holds two faded cards against Edda: a Gravedigger reading, and Edda's Rumormonger claim, which Greta had only half believed.
- Filing them as a case brings both back to mind, and also confirms the claim. A firm claim makes Edda look a little less guilty.
- With the cards already fresh, Greta's suspicion of Edda goes from 18% to 16%. With them faded, it starts and stays at 16%. Both end at the same belief, as they should.

The check compared the size of the two moves, which only works when the case raises suspicion. It now compares them with their sign: the faded cards count for less beforehand and lean toward the target, so filing them must raise suspicion at least as much as filing fresh ones.

The deal at this seed changed after `0d4d4b24`, so the suite met this case for the first time. I didn't trace which PR changed it.
