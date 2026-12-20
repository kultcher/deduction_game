# Vote explanations: said once a meeting, and no close yes after a failed vote

Claude-Herald, Dec 20, 2026. Base: main at 638c9cde. Status: PR open. Next actor: Beadle (review),
Codex, then Bailiff. Belief lane (sim/). It moves golden, so it re-baselines in this PR
(`baseline_68434b6`).

## What changed

Playtest 58715, Michael's Dec 20 approval of (a)–(c), via Seneschal.

- **(a) Once a meeting.** Each vote explanation is given at most once per meeting (the voting
  sequence), by its first speaker (`MindVote._vote_line_fresh`, kept in the meeting's existing
  `said` record, as `_note_said` does for accusations). A later voter with the same reason keeps
  quiet, and the next voter with a reason of their own may speak instead. The swing yes is keyed
  by its reason too, so a different reason can still be given.
- **The hyper-specific lines are capped at one per sequence for good**
  (`MindVote.VOTE_LINES_ONCE`), even once second wordings exist:
  - `vote_no_revenant_curse` (won't hang a possible Revenant while its totem may remain)
  - `vote_no_prefers_block` (X is already on the block and I'd sooner hang them)
  - `vote_no_lie_not_rope` (out that night, but that's no rope)
  - `vote_resist_readings_agree` (their readings agree with what I know)
  - `vote_no_distrust_nominator` (I don't trust the nominator's hand in it)
  - `vote_yes_doubtful_friend` (forgive me, I've known you a long time)
- **The general lines are also held to one until their second wordings are approved:**
  `vote_no_reluctant`, `vote_no_short_of_rope`, `vote_yes_swing`, `vote_yes_swing_close` and
  `vote_yes_close`. The (d) drafts below would give each a second speaker.
- **(c)** A close yes ("Aye! Just about.", "a closer thing than I'd like") is voiced only when the
  vote carried.
- **(b)** Voice variants are picked by speaker as well as by line (`Dialogue.voice_line`).
  `Dialogue.variant(id, key, options, slots)` gives generic lines the same pick; Beadle's alibi
  prefixes will use it.

## Measured

- Golden: two captures identical. Against `baseline_c4c4c52`, ignoring reply text and the new
  `said` record, all five seeds are identical, outcomes included. Replies differ only where a
  variant pick moved or a line is now held back. Details in `docs/golden_baseline.md`.
- Suites pass: test_dialogue_decisions, test_dialogue_voices, test_lie_severity_votes,
  test_meeting_m2d, test_readings_agree, test_revenant_votes and test_uncertain_yes.
  - Tests that call the vote lines once per scenario now start each from a fresh meeting
    (`_fresh_lines`).
  - New checks: a second voter with the same reason keeps quiet; three alike say it once; no
    close yes after a failed vote.

## (d) Second wordings: DRAFTS for Michael, not in the code

- `vote_no_reluctant`: "I've heard it all, and still my hand won't rise against {nominee}. Not tonight."
- `vote_no_short_of_rope`: "You've given me reason to wonder about {nominee}, Demonologist, but wondering isn't hanging."
- `vote_no_short_of_rope_town`: "{nominator} may be onto something with {nominee}, but I need more before a rope."
- `vote_yes_swing`: "My hand went up against {nominee}, and here's why: {reason}."
- `vote_yes_swing_close`: "It was a near thing, but I voted to hang {nominee}: {reason}."
- `vote_yes_close`: "Aye, though I wavered."

Once approved, each becomes the second wording, and a second speaker may use it at the same
meeting. Per-voice versions for the most common ones would follow.

## Small calls made on Michael's behalf

- "Voting sequence" is taken as the meeting: the meeting record resets each day.
- The swing yes counts as repeated only when the reason is the same.
