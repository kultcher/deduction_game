# The partial reply says when the vote hasn't moved

- **Agent:** Claude-Herald
- **Base:** main ac564a34
- **Status:** PR open.
- **Next actor:** Codex and Bailiff. If Beadle's Revenant PR merges first (it adds
  `nominate_withheld_revenant`), whichever PR merges second sets test_dialogue_voices to 367 keys.

## What changed and why

Michael, Dec 15. Herald's look at the step-3 sweep found that 24% of the listeners who barely moved
still voiced partial or accept. About two-thirds of those were already voting yes, and about 30%
voiced "partial" after a 2–5 point move while still voting no. The voiced stance turns partial at
a 2-point move (STANCE_MOVE.partial), so a nudge that can't reach the vote line still sounded like
agreement. Michael approved three lines to fix it.

**Selection** (`sim/dialogue_presentations.gd`, `_partial_key`). The partial reply becomes one of the
new lines when all of these hold:

- the case accuses one person (evil, Demon or suspicious);
- the listener still wouldn't vote to hang them right after the case.

Which line it becomes depends on how far short the vote is:

| Distance below the yes line | Key | Base wording (approved) |
|---|---|---|
| 5 points or less | `present_partial_near` | "That very nearly persuades me. A little more, and I'd vote against {target}." |
| more than 5, up to 15 points | `present_partial_short` | "You've given me pause about {target}, but not yet cause to hang them." |
| more than 15 points | `present_partial_far` | "It moves me a little, but I'm a long way yet from voting against {target}." |

Each key has a variant in all 15 voices. A listener who would vote yes keeps the plain
`present_partial`, and so does a case for innocence or a case about several people.

**The gap** (`game/workshop_presentation.gd`, `_partial_vote_gap`). This is the listener's
`MindVote.dry_vote` margin on the case's subject, read right after the case and only when the
voiced stance is partial. The dry vote reads beliefs as they stand and restores the random stream,
the log, the meeting and evil's plan, so nothing changes but the words.

A filed case reaches the reply with no targets; its subject is the conclusion's `a`. The first
version missed this, and bot games caught it.

## Small calls made on Michael's behalf

- **Bands:** near is within 5 points of the yes line (Seneschal asked for my number). Far is beyond
  15 points, and the approved base line covers the middle.
- **Scope:** the "partial, but I'm more worried about {demon}" replies (`present_alt_partial*`) keep
  their own words. They already say the listener's suspicion lies elsewhere, and adding a vote
  clause repeated "moves me a little".
- **Case types:** only evil, Demon and suspicious cases about one person count, because the lines
  speak of hanging or voting against them.
- **Per-voice variants** are Herald's, written on Michael's approved templates.

## Measured

- **Golden:** identical to `baseline_c1ff768` at `--tol 0` on every seed. The passive player never
  presents, so this was expected.
- **Bot games, branch against main** (seeds 1 and 10, 3 games each, 10 NPCs): all 606 state digests
  are identical. The transcripts differ only in the new lines. For example, Edda now says "That's
  very nearly risen. A little more, and I'd vote against Agnes." where she used to say "You've
  budged me a notch on Agnes…".
- **12 bot games** (seeds 1, 4, 7 and 10, ×3, 10 NPCs), using the I4 probe: of 29 voiced partials,
  the 3 below the vote line now take far, short and near, as their margins predict. The 9 above the
  line keep the plain reply.
- **Suites:** test_partial_vote_reply is new (on the fast list). test_dialogue_voices (366 keys),
  test_wording_23973, test_premise_step1 and test_response_bundles all pass.
