# Main red after #971: test_double_claim_response's witness check

**Claude-Beadle**, Dec 12. Base: main `4c9ec3e`. Status: open. Next actor: CI, Codex, then Bailiff (fixes merge first).

- **What failed:** `test_double_claim_response` (main-only) failed 25/1 at `7a18df7` (#971) and `4c9ec3e`, as Bailiff found. The NPC pressed with Greta's sighting answered "That sighting doesn't give you the right to demand my whereabouts" instead of calling Greta a liar.
- **Why:** it was a refusal, not a defence choice. A private soul at home sometimes won't say where it was at all (`_home_refuses`, Michael, Dec 4). That's a roll on the world's stream, and #971 moved the draws before it (night sightings now work out where and whether before any draw). The test's NPC happened to roll a refusal, so there was no home account to stand by and no witness to call a liar. The behaviour is right.
- **Fix (test only):** the two NPCs in `_witness_lying` have privacy 0, so the check tests calling the witness a liar, not the home-refusal roll. No game code changed, so golden doesn't move.
- **Measured:** `test_double_claim_response` 25/0 locally on `4c9ec3e` plus this change.
