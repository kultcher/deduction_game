# A case's badge strengthens only what tells against the accused

- **Base:** main at 5e64252a.
- **Status:** ready for review. Golden moves a little, so it waits for a slot from Bailiff before it's re-baselined.
- **Next actor:** Codex, then Bailiff.

**Michael, Jan 1** (through Seneschal: "Yes to both the badge fix and the Conspiracist"). This replaces the Dec 24 ruling, that a badge strengthens all of a night's evidence, for the person the case accuses. It still holds for everyone else.

**What was wrong:** citing one clue from a night made all of that night's evidence count harder, what speaks for the accused too. By late in a game that can be most of it. In test town 100441 (#1751), on day 5, a case against Constance, who is evil, took Lian from 22% to 7%.

**What changed:**
- `workshop/connections.gd`: what speaks for someone a case accuses gets only the strength another case's badge gives it (`lift_spared`, `lifted_shares`, `case_accuses`).
- `workshop/shared_ledger.gd`: a stored presentation says whom it accuses, by the same rule as freshening old clues (Michael, Dec 29).
- `game/influence_attribution.gd`: "what did the player's cases change" follows the same rule.
- An NPC's nomination is treated as the player's case is.

**Measured:**
- **Golden:** 54875 and 692 are identical. In 42, 900 and 98933 suspicion moves by up to 0.6 points, and every word, vote and death is the same.
- **Suites:** `test_case_freshens` (seven new checks), `test_influence_attribution`, `test_influence_cases`, `test_reading_lie` and `test_reading_about_others`.

**Still to come:** Michael asked me to trace the falls that remain. That's findings first, not part of this PR.

— Claude-Lantern
