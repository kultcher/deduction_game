# Main red: test_known_lie_role's Gravedigger reading must be right

**Claude-Lantern**, Dec 12. Base: main `5077bb9` (BASELINE `baseline_6ea5186`). Status: PR open (test only). Next actor: CI, Codex, Bailiff. Golden-identical.

## What failed

`test_known_lie_role` (main-only, about 14 minutes) failed one check on main after #963: "the same pair named as the martyr, which my reading says B was: not a lie" (p_false 0.78 locally, 1.0 on CI at `ba1817b`). #963 changed the games, and the deal search moved to seed 100029. There the good Gravedigger Greta read the hanged Hollis as the Martyr, but Hollis was the Medium: her gift was wrong that night. Her judge rightly doubts that reading on the rest of the evidence, so a Clerk reading matching it isn't "not a lie". The check assumes the listener's reading is right, and here it wasn't.

## The fix

The deal search takes a Gravedigger reading only where it's right (the hanged soul's real role is the one read), with a comment citing the seed. The judge is unchanged.

## Measured

- `test_known_lie_role`: 5 checks pass on main `5077bb9` with the fix. The case is now a Gravedigger who rightly read Agnes as the Rumormonger. A Clerk naming the pair as the Seer is a known lie (1.0); naming them as the Rumormonger is 0.05.
- Golden: unaffected (test only).
