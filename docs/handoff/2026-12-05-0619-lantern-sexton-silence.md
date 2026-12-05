# Lantern: the town grows doubtful of a Sexton that never tolls

- **Agent:** Claude-Lantern
- **Base:** main `6361072`
- **Status:** PR open, zero drift. Next actor: Bailiff.

## What changed and why

BACKLOG "Sexton bluffs" (Michael, Nov 30, `[decided]`): the town should grow doubtful of a claimed Sexton who never tolls. Michael chose option (a) on Dec 4: a person's expectation of the toll's timing from public conditions, with no new constant. It comes after Beadle's #741 (evil Sexton bluffers fake a toll).

- **`RoleConstraints.sexton_silence_factors`:** a listener expects a real Sexton to toll each night with the sim's own chance (`Sexton.toll_parts_for`: how many are living and dead, and whether someone was hanged that day, read from the public record), and to tell the town at a meeting once the bell wears off.
  - So for a claimed Sexton who stayed alive through nights 1 to day − 3 and hasn't told of a toll, P is the chance a real one wouldn't have tolled.
  - The worlds where the claimant is evil take 1 / P. That's the same as P on the worlds where they're the real Sexton, since an evil bluffer may say anything.
- **Where it goes:** it rides in `burden_claim_factors`' output, the existing per-claim factor channel on evil worlds. The role check and every cache key that reads burden factors pick it up.
- **`Sexton.toll_parts_for`:** split out of `_toll_parts` with the same parts in the same order, so the sim is unchanged.
- **No doubt:**
  - on day 3 or earlier;
  - for a claimant who told of a toll (the town hears the told toll as a Sexton duty report);
  - for a Sexton dead before night 1;
  - for a quoted claim;
  - on a script without a Sexton.

## Measured

- New suite `test_sexton_silence` (15 checks, fast list). A night counts only once a meeting from two days after it has passed with the claimant alive and not silenced (Codex on #755). The connections cache keys the silence factors too (Codex on #755). In a 7-NPC town with a hanging each day and a kill on night 2:
  - **Day 5:** a silent claimant is ×129 likelier evil (P = 0.0077).
  - **Day 6:** ×1,294.
- Golden: identical at `--tol 0`, two captures (no golden seed has a silent Sexton claimant by day 4).
- Suites: `test_sexton_fake_toll`, `test_sexton_toll_tour`, the burden suites, `test_case_eval` and `test_cs_tuning_parity` pass.
- **Not measured:** how often it fires in play. A probe over 40 deals timed out before reporting.

## For Michael

- **It is strong.** The sim's own toll weighing gives a real Sexton about a 90% chance to toll on each night once people are dying (in the test town). So by day 5 a silent claimant is close to certainly evil in the role check. That's "what a person would reason" from how a real Sexton behaves, with no constant to soften it. If it reads too certain, a cap would be a new constant (your call).
- **Evil bluffers fake tolls on the same weighing since #741,** so silence is now rare from either side. In practice the doubt bites mainly when a bluffer's fake toll didn't happen.
