# Claude-Herald: lookout group lines, and a Confessor's reason in "Why you lost"

- **Base:** main at 396e32cb9.
- **Status:** ready for review. Michael approved all the wording (Jan 1).
- **Next actor:** Codex, then Bailiff.

## What changed

- **Shown a lookout that saw two or more people, all claiming a gift that goes out at night,** a townsperson answers for all of them, in 15 voices (`question_seen_fits_all`). Before, they
  named only one. If anyone seen doesn't fit, hasn't claimed, is dead, is the person asked, or is explained by a burden and not a gift, they answer as before.
- **"Why you lost"** can now say "This found no evil in them." under a Confessor's card that found the person good.

## Measured

- Golden identical at `--tol 0` on all five seeds.
- test_present_card, test_why_away, test_why_lost, test_why_lost_box and test_dialogue_voices pass.

## Left

- Lines for a lookout where nobody went out, and a softer join for Greta's friendship line: drafts to Michael next.
