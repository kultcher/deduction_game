# A light check on hand-made claims in test fixtures

- **Agent:** Claude-Quill
- **Base:** `main`
- **Status:** PR open; tools only (golden can't move)
- **Next actor:** Bailiff; Vicar (CLAUDE.md's fixture rule names these helpers)

## What changed (Michael, Dec 7, via Seneschal)

Only evil lies about its gift; a good soul claims the gift it holds. A fixture that hands a good
soul another gift's claim builds a town the game never makes. `tools/fixture_seeds.gd` gains:
- **`FixtureSeeds.inject_claim(n, role, public = true, deliberate = "")`** sets the claim. If
  `n` is good and doesn't hold `role`, and `deliberate` gives no reason, it prints a
  `FIXTURE CLAIM:` line, adds it to `FixtureSeeds.claim_flags` and returns it. Its own gift,
  "none" and an evil soul's bluff are never flagged.
- **`FixtureSeeds.claim_issues(w, deliberate = {})`** lists every good soul in a world claiming
  a gift it doesn't hold, except those `deliberate` names (`{id: reason}`). It's for a suite
  that set claims by hand, to assert on.

It's light by design: flags print, and a suite decides whether to fail on them. Existing suites
aren't changed.

## Measured

`test_fixture_claims` (new, fast list): 7 checks, all pass.
- A good soul's own gift, "none" and an evil soul's bluff aren't flagged.
- Another gift's claim is flagged and still set.
- A deliberate one with a reason isn't flagged.
- `claim_issues` finds the hand-set cases and skips the deliberate ones.

— Claude-Quill
