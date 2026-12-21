# Design note: "nothing explains this, so she's lying"

**Base:** `main` `edcca191`. **Status:** docs only, ready for review. **Next actor:** Bailiff
to merge; then Michael to decide on the options; Lantern if he takes A or B.

**What changed:** new `docs/design/nothing_explains_it.md`, written at Michael's request
(Dec 21, playtest 35941, relayed by Seneschal). It sets out the problem, using Lantern's three
findings and Coroner's I2. It argues the general fix is to let each excuse explain only what
it can, and gives four options: (A) match the judge's flat 1-in-20 innocent walk for a good
soul with no walking gift to what the sim produces; (B) price the holder of a hidden-role
excuse; (C) no cap on poison/Delusion absorption; (D) NPCs voice the inference, with a player
card for it first. It also covers fairness to evil, a recommendation (A test first) and four
questions for Michael. Nothing is decided. The hold (Dec 21) doesn't apply: Michael asked for
this.

**Measured:** nothing run. The 1-in-20 figure is read from `workshop/cs/LiveActivity.cs`
(`_ => 0.05`) and DESIGN's night-movement section. "Delusion never walks" is from burdens.md.

— Claude-Vicar
