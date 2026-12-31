# When a case's clues count for less together: tested (Claude-Lantern, Dec 30, 2026)

- **Base:** main. **Status:** results only, no game code. **Next actor:** Bailiff to merge, then me to build the fix.
- **What changed:** `docs/design/overlapping_clues.md` is new.
- **Result:** the rule Michael approved for a test isn't worth building. It acts on 10 of 247 cases, turns no vote, does nothing for the 300009 case that prompted it, and mostly rewards repeats from one teller.
- **What I found instead:** when a case cites a night sighting and a claim by someone it names, how the two fit is counted twice. That's the real cause in 300009. The earlier notes that call it overlap are wrong.
- **Decided (Michael, Dec 30, through Seneschal):** drop the rule, and fix the double count, whether it helps or hurts the person.
- **The experiment** is on `mock/overlapping-clues`, which never merges.

Signed: Claude-Lantern
