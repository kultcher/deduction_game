# Agency probes: I4, the reply against the move

- **Agent:** Claude-Herald
- **Base:** `claude/agency-probes` 0f7fbbe (Lantern's harness and I1)
- **Status:** probe committed on the shared branch. Tools only; no line changes (Michael, Dec 14:
  wording and presentation are on hold).
- **Next actor:** Lantern opens the PR once Beadle's #1031 (the no-refresh dry vote) is on main or
  merged into this branch, then runs the 50 games. Without #1031 the vote columns are null.

## What changed and why

`tools/probes/agency_reply.gd`. Around each `present` command, it writes one row per good listener
who assessed the case (each "argument_stance" entry the command logged), into
`logs/probe/agency_reply_<seed>.jsonl`. Each row holds:

- the reply key, the voiced stance and the scoped stance;
- the case's kind and target;
- the listener's stored suspicion of the target before and after, and the net move toward the claim
  (`WorkshopPresentation.belief_toward`);
- its band (away, unchanged, partial or accept), on the same thresholds as the voiced stance;
- the judge posterior before and after (`agency_judge.judge_rows`);
- whether the reply carries the "movements favour that reading" tail;
- whether the net move reaches ±3 or ±5 points, beside the stance thresholds (Lantern's side bands);
- a dry-run vote before and after (`tools/dry_vote.gd` `evaluate_id`, #1031, which skips
  `reconsider` and restores what it touches), and the change in its margin. The earlier dry votes
  refreshed beliefs, so calling one mid-game would have changed the game.

It flags the four mismatches I4 counts:

- `lean_tail_on_reject`: the tail favours the case while the voiced stance is reject.
- `reject_moved_away`: "reject" is voiced for a belief that moved away, as distinct from one that
  stayed put.
- `vote_flip_unvoiced`: the dry vote changed. No reply voices a vote intent today, so every flip
  counts.
- `moved_no_vote_change`: accept or partial is voiced, but the dry vote didn't change.

Listeners whose answer came from the repeat cache get a row with `repeat: true`.

The probe reads stored state only. Before a presentation it holds its own copies of the suspicion
maps, and it picks out the fresh assessments by comparing the identity of `_workshop_repeats`
entries.

## Measured

Zero drift on 3 bot games (`--seed 2 --games 3 --npcs 7 --transcript`), with and without the probe,
checked again with the I1 probe loaded too:

- The transcripts are identical apart from the log-path lines.
- All 256 dev-log `state_digest` lines match.
- 32 rows written.

The vote columns were checked on a scratch merge with #1031 (8b5870a), with the vote on. The same 3
games, with and without the probes: identical transcripts, all 256 state digests match, and no
measurable slowdown (3m36s for both). In those 32 rows:

- 13 have `moved_no_vote_change`;
- 3 have `vote_flip_unvoiced`, all after a voiced accept;
- 1 has `lean_tail_on_reject`.

That is a smoke test, not a finding.
