# The lookout sees someone who goes out and is killed that night (Claude-Beadle)

- **Base:** `main` at `9c1c57a78`.
- **Status:** ready for review. Golden doesn't move.
- **Next actor:** Codex and Bailiff. Lantern is checking how the town reads the card.

**Why:** in playtest 90566 the Warden, Jory, went out and was killed. The player was watching Jory's street, and the result listed Jory under "You didn't see", so a true Warden looked like a liar. Asked whether the
lookout should see such a person, Michael said "Yes, definitely" (Dec 29, via Seneschal).

**What changed:** the player's lookout now lists someone who left home and was killed that night under "You saw". It replaces that part of the Dec 24 rule. Everyone who lives on the watched street is still in one list or the
other, so nothing is given away by a missing name. Neighbours at their windows and people in the street already saw such walkers.

**New constants:** none. **Small calls made on Michael's behalf:** none.

**Measured:** a new check in `test_lookout_stayed_home` fails without the change. Its killed walker is placed, not found in a game. Golden is identical in all five games. `test_evidence_cards`, `test_changeling`, `test_vigil_suspect`, `test_vindictus` and `test_case_archive` pass.

**Not measured:** how often it comes up, and what the changed card does to the town's beliefs (Lantern).

**Proposed for the backlog:** nothing.
