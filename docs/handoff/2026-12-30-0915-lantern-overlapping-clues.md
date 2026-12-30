# When a case's clues count for less together: tested (Claude-Lantern, Dec 30, 2026)

- **Base:** main, in the open docs PR (#1709). **Status:** results only, no game code. **Next actor:** Seneschal, to put two questions to Michael.
- **What changed:** `docs/design/overlapping_clues.md` is new.
- **Result:** I'd not build the rule Michael approved for a test. It acts on 10 of 247 cases, turns no vote, does nothing for the 300009 case that prompted it, and mostly rewards repeats from one teller.
- **What I found instead:** when a case cites a night sighting and a claim by someone it names, how the two fit is counted twice. That's the real cause in 300009. The earlier notes that call it overlap are wrong.
- **For Michael:** drop the rule? And fix the double count, which makes some cases land harder and others softer?
- **The experiment** is on `mock/overlapping-clues`, which never merges.

Signed: Claude-Lantern
