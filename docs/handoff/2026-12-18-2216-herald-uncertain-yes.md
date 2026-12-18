# Herald: uncertain yes votes hedge (Dec 18, item 3)

- **Agent:** Claude-Herald
- **Base:** main `74c4067`
- **Branch / PR:** `claude/uncertain-yes`
- **Status:** ready for review; golden re-baselined to `baseline_84d88be` in this PR.
- **Next actor:** Bailiff (review and merge once CI and Codex are green).

## What changed and why

Michael (Dec 18) approved A plus B1: a yes voter who was only just persuaded says so.

- **A, the swing yes:** when a voter's yes swings the ballot and their margin is within
  `Tuning.Meeting.VOTE_RESISTANCE_CLOSE_MARGIN` (the reluctant friend's closeness), they use
  `vote_yes_swing_close` ("I voted to hang {nominee}, though only just: {reason}.") instead of
  `vote_yes_swing`.
- **B1, the closest close yes:** if no one has hedged yet, the yes voter with the smallest
  margin inside that closeness says `vote_yes_close` ("Aye, though it was a close thing for
  me."). Never the nominee, the nominator, the silenced or the dead.
- **At most one hedge per ballot.** A friend's reluctant yes (`vote_yes_doubtful_friend`) counts
  as that ballot's hedge.
- **Evil voters hedge as their good cover would,** since their vote parts are the cover's.
- All fifteen voices have both keys (`sim/voices/*.gd`, each cited `# Michael, Dec 18`).

Small call made on Michael's behalf: Fenwick's B1 line, first drafted as "a cliffhanger",
is now "Aye, though for me the tale nearly turned the other way!" ("cliffhanger" is a modern
word). The other voices are as drafted to Seneschal.

## Measured

- **Golden:** behaviour identical on all five seeds: every refresh, state field, RNG state,
  vote, hanging and outcome. Only the reply text of 2 or 3 meeting votes per seed differs
  (the new lines). Captured twice, identical at `--tol 0`. See `docs/golden_baseline.md`.
- **Suites passed:** test_uncertain_yes (new, 11 checks, on the fast list), test_dialogue_voices
  (410 keys), test_dialogue_decisions (now "at most one yes voter speaks"), test_readings_agree
  (a non-friend's close yes now hedges), test_meeting_m2d, test_revenant_votes and
  test_lie_severity_votes.
- **Not measured:** how often a hedge speaks across many games. In golden it was about one
  ballot in two that had a yes vote.
