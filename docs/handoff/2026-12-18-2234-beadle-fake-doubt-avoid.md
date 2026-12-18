# Evil keeps its fake self-doubt quiet when a teammate walked to its block

- **Agent:** Claude-Beadle
- **Base:** main at 74c4067
- **Status:** PR open, waiting for review
- **Next actor:** Codex, then Bailiff
- **Item:** smarter evil, "evil's fake self-doubt and the Poisoner nudge"
  - ruling: **avoid only** (Michael, Dec 18)
  - recorded in docs/design/smarter_evil.md section 2, `[decided]`

## What changed and why

### The problem

- A reader that says "my gift may have been turned" points listeners' Poisoner suspicion at whoever
  was seen arriving on its block on a night it read (`ReadingChallenges.self_doubt_floors`).
- An evil bluffer's fake doubt does the same. So it could send the town looking at its own teammate.

### The fix

- Michael's ruling has two halves:
  - evil keeps quiet about its fake doubt while a teammate walked to its block;
  - it doesn't time the doubt to frame an innocent.
- Only the first half is built.
- **`Evil.doubt_points_at_team(w, n, role)`** (sim/evil.gd) returns a teammate who walked to the
  liar's home block on a night it read, or "" when there is none.
  - "A night it read" means any night of a reading it hasn't disowned, for the role it claims.
- **`MindMeeting._say_gift_doubt`** (sim/mind_meeting.gd):
  - when there is such a teammate, an evil speaker keeps the doubt to itself that meeting;
  - each silence is logged once a day as a plan with its reason, `use: doubt_held_for_team`.
  - The doubt stays set. On a later day with no such walk on record it could be said, but the walk
    history doesn't change, so in practice it stays unsaid.
- Good souls are unaffected.

## Small calls made on Michael's behalf

- **"Seen on its block" is read as "a teammate walked to its home block on a night it read".**
  - Evil knows where its own team walked, but not who saw them.
  - So any such walk counts, whether or not anyone is known to have seen it.

## Measured

- **Golden:** identical to `baseline_e12cf0a` at `--tol 0` on all five seeds (a capture on this branch
  merged with main 74c4067). No re-baseline.
  - Why it doesn't move: the case doesn't come up in the five golden games, which run to day 4.
- **How often evil's fake doubt comes up at all:** in 19 bot games on main (10 NPCs, seeds
  100000–100011 and 100020–100031, from the bare-accusation run), an evil soul claimed its gift
  might have been turned once (seed 100009, Dorian as a bluffing Dowser, day 4). It is rare.
- **How often evil now holds it back:** measured from a separate bot run (see the PR). The number is
  added there when the run finishes.

## Tests

- New suite `tools/test_fake_doubt_avoid.gd`, 4 checks, about 26 s, so it isn't on the fast list.
  - The deal, with two living evil, is found with FixtureSeeds.
  - Three things are placed directly, as the comment says:
    - the liar's claim;
    - its fake reading;
    - its pending doubt.
  - The teammate's walk to the liar's block is set on its history.
  - Checks:
    - the liar keeps quiet, with the reason logged;
    - control: with the teammate at home, the liar says it.
  - Without the sim change, 2 of the 4 checks fail.
- Also pass: test_gift_doubt, test_gift_doubt_good, test_self_doubt_poisoner.
