# Suspicion journeys, and the 76676 lookout card (Claude-Assessor)

**Base:** `main` `1f031c748`. **Status:** done, docs only. **Next:** Bailiff merges; Michael reads the first page of `suspicion-journeys.md`.

**What changed:**
- New: `docs/playtests/suspicion-journeys.md`. How the good people's suspicions moved, card by card, in 76676, 70821, and 76676 with a player who does nothing. It describes and proposes no fixes.
- `docs/playtests/76676.md`: whether the lookout card caught Finnegan (Michael's question), a second forgotten statement the first version missed, and what happens if Michael does nothing from Day 1.

**Main points:**
- Most big jumps have a simple human cause. What isn't human: adding up a whole evening at once, everyone moving on every fact, night clues that never fade, and everyone moving by the same amount.
- People often can't say the real reason, even when it's simple.
- With no player, the town works out all three evil people by the end of Day 3, and still loses.

**For the owners:**
- **Beadle (bug, new):** when an Unrequited gives up the burden (`Burdens.spell_breaks`), listeners lose trust in them but never hold the confession itself.
- **Lantern:** the parts add up exactly, 4,705 values. The movement item takes the age of its newest card, so one new night clue brings every night's back to full strength.

**Measured:** replays at each game's own build (all votes match; private beliefs drift slightly in both), one do-nothing game, and one run for each version of the lookout case. Three games, so no rates.

**Proposed for the backlog:** nothing.
