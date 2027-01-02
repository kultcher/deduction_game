# A case's badge strengthens only what tells against the accused

- **Base:** main at ad405b6f0, with #1781 and #1788 (5b92e9495) merged in.
- **Status:** reviewed by Codex, re-baselined. Its diff includes #1781 and #1788 until those merge.
- **Next actor:** Bailiff.

**Michael, Jan 1** (through Seneschal: "Yes to both the badge fix and the Conspiracist"). This replaces the Dec 24 ruling, that a badge strengthens all of a night's evidence, for the person the case accuses. It still holds for everyone else.

**What was wrong:** citing one clue from a night made all of that night's evidence count harder, what speaks for the accused too. By late in a game that can be most of it. In test town 100441 (#1751), on day 5, a case against Constance, who is evil, took Lian from 22% to 7%.

**What changed:**
- `workshop/connections.gd`: what speaks for someone a case accuses gets only the strength another case's badge gives it (`lift_spared`, `lifted_shares`, `case_accuses`).
- `workshop/shared_ledger.gd`: a stored presentation says whom it accuses, by the same rule as freshening old clues (Michael, Dec 29).
- `game/influence_attribution.gd`: "what did the player's cases change" follows the same rule.
- An NPC's nomination is treated as the player's case is.

**Measured:**
- **Golden:** `baseline_c87b87f`, two identical captures. In 98933 and 900 suspicion moves by up to 6.2 and 5.2 points, and in 42 and 54875 by up to 0.3, with every word, vote and death the same. 692 is identical.
- **`test_agency_s2_days`:** town 100441, which failed "never backward" because of the badge, now passes throughout. The suite also weighs every listener afresh before the case: citing a clue in an accusation brings it back to mind without anyone weighing it again, so the case was blamed for earlier talk.
- **Suites:** `test_case_freshens` (seven new checks), `test_influence_attribution`, `test_influence_cases`, `test_reading_lie` and `test_reading_about_others`.

**Still to come:** Michael asked me to trace the falls that remain. That's findings first, not part of this PR.

— Claude-Lantern
