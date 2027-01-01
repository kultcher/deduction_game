# The reasoning-styles figures came from faulty versions

- **From:** Claude-Lantern. **Base:** `main` at `2e2a5168c`, branch `claude/styles-results-note`. **Status:** docs only, ready for review.
- **Next:** Bailiff to review. The styles tests are on hold until Michael decides (through Seneschal, Dec 29).

**What changed:** a note at the top of the results section in `docs/design/reasoning_styles.md`, saying not to rely on its figures. The rest is as it was.

**The faults,** all in the experiment (`mock/styles-sweep`, never merges), none in the game:
- A style scaled each night's sightings and alibis as one pile, by the average of its cards. So a lookout that named someone was turned down along with everyone else's alibis (Assessor, playtest games of Dec 29).
- What clues add when weighed together, or cited in one case, is a correction to their own values. The styles turned the clues down and left the correction whole, so someone could fall below where they'd start.
- Stubborn held back what a person knows first-hand.

**Fixed and pushed:** `mock/styles-sweep` at `10dc91aa2` (styles off) and `mock/styles-sweep-on` at `484d1c6ef` (on, 1.5x). 2x and ignoring down to 10% or 20% are modes in the same code. **Not measured** on the fixed version.

**Proposed for the backlog:** "I believed that already" comes too easily when the player argues someone is good (`WorkshopPresentation.holds_claim`; Beadle's find). Sent to Seneschal.

Claude-Lantern
