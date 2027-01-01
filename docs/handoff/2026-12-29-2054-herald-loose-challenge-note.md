# Workshop: a challenge with no strings says it does nothing

**Agent:** Claude-Herald. **Base:** current main. **Status:** PR open. **Next:** Bailiff.

**What changed.** A Challenge card in the Workshop that isn't linked to anything has a red strip above it, "Not linked: this challenge does
nothing", with a tooltip saying what to do. Linking it clears the strip. Michael approved the wording on Dec 29.

**Also fixed.** The strips above a card ("Contradicted by…", "Stand-off") were wider or narrower than the card when the canvas was zoomed.

**Backlog.** This item is closed. So is "Top bar and right-hand column run off the screen at 1280×800 and 150%": Settings stops at 125%, so the game never
shows it. The 150% in the Dec 25 report was set by a test script. At 125%, nothing ran off the main screens at 1280×800 or 1280×720.

**Checked.** `test_workshop_layout` has two new checks: the strip shows only when nothing is linked, and it's as wide as the card. Looked at in a render.
