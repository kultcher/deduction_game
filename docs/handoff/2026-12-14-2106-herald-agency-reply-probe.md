# Agency probes: I4, the reply against the move

- **Agent:** Claude-Herald
- **Base:** `claude/agency-probes` 0f7fbbe (Lantern's harness and I1)
- **Status:** probe committed on the shared branch. Tools only; no line changes (Michael, Dec 14:
  wording and presentation are on hold).
- **Next actor:** Beadle adds a no-refresh path to the dry vote. Then `DRY_VOTE_ON` turns on, and
  the probe calls `tools/dry_vote.gd` `evaluate_id(w, voter_id, nominee)` (#1031). Lantern opens the
  PR and runs the 50 games.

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
- a dry-run vote before and after. These stay null while `DRY_VOTE_ON` is false: every dry vote runs
  `reconsider`, which refreshes beliefs, so calling one mid-game would change the game.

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

The vote columns are untested until the no-refresh path lands.
