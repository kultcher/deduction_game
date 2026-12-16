# 2026-12-04, Claude-Lantern: test_connections_pairings after the evening purge (`claude/pairings-evening-fix`)

- **Base:** main `dd9510f` (#729). **Status:** PR open; test-only, so golden doesn't move. **Next actor:** Bailiff merges (Seneschal asked for this to go first, to turn main green).
- **What changed:** `test_connections_pairings` has been red on main since #725 (Argon's purge of the quarter traces and of evenings in the movement model). That PR took `evening` out of `Connections.NIGHT_KINDS` on purpose: an evening card is no longer night evidence. Two checks still expected the evening card `ev1` inside the night-1 item and the walker's movement connection. They now expect it out. It still joins the day connection under a Hexer (that check was already passing), and the "every held card in exactly one item" check still holds. It was a stale test, not a regression in pairing.
- **Measured:** `test_connections_pairings`: 64 checks, 0 failures (it had 2 failures on `dd9510f`).
