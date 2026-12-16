# Narrowing and agency, step 1 (I3): how each good vote was decided

**Agent:** Claude-Beadle · **Base:** main `38d0696` · **Branch:** `claude/beadle-vote-attribution`
**Status:** PR open · **Next actor:** Bailiff (review and merge); Lantern joins the judge-side record to it

## What changed and why

Michael gave a GO for steps 1 and 2 of the narrowing and agency plan on Dec 14: logging tools and
mock branches only. My step-1 part is I3: the split of each vote margin, plus a one-listener dry-run
vote. Everything is tools except one zero-drift seam in `sim/mind_vote.gd` for the dry run.

- **`tools/vote_attribution.gd`:** reads each finished game's `vote_tally` entries. Each tally
  already logs every good voter's margin and score terms (`voter_parts`), so no new logging was
  needed. For each vote actually cast, it records:
  - the margin and its parts;
  - whether the vote was close (within 0.05 of the line);
  - whether it was pivotal (one vote either way would have changed the tally's outcome);
  - the single terms whose removal alone would flip it;
  - the voter's stance on any case about that nominee presented the same day, from
    `argument_stance`.

  The join key with the judge-side record is (day, voter, nominee).
- **`MindVote.dry_vote` (sim) and its wrapper `tools/dry_vote.gd`:** one voter's vote on a nominee
  right now, with every part. It is a zero-drift seam for probes. `_vote_impl` and `vote` gain an
  optional `refresh := true`, which only the dry run passes false: no `reconsider` and no shadow,
  so the voter's mind is left untouched. The random stream, log, meeting and evil's plan (its
  cached Martyr intents) are restored. Play always refreshes, so golden is identical. For an evil
  voter it gives the evil strategy's choice without the shadow override (margin null), and a
  ballot decided before any scoring comes back as `early` (margin null). Lantern agreed this is a
  zero-drift tools seam and so my call as owner of mind_vote. Whether the game's own `would_vote`
  should stop refreshing is a separate question, which Lantern is putting to Michael.
- **`tools/sweep_record.gd` / `tools/sweep_report.py`:** a `vote_attribution` field of raw tallies,
  and a report section, "How good votes were decided": per cell, the yes, close and pivotal shares,
  votes after a case, and which terms decide votes on their own.
- **`docs/balance_sweep.md`:** describes the new field.
- **`tools/test_vote_attribution.gd`:** 19 checks covering the outcome rule, the rows read from a
  hand-made tally, and a dry run that leaves nothing behind. It isn't on the fast list, because that
  list is for suites covering the judge, the solver or the roles.

## Measured

- `test_vote_attribution`: 27 of 27 pass, including a check that a dry vote leaves the voter's
  ledger, beliefs and suspicion untouched, with the game's own dry_margin as a control that does
  change them.
- The vote suites pass, 11 of 11: test_dialogue_fixes_accusations_votes, test_execution_aftermath,
  test_lie_severity_votes, test_martyr_declare, test_meeting_m2d, test_readings_agree,
  test_revenant_votes, test_symmetric_vote, test_vote_attribution, test_workshop_why and
  test_would_vote.
- Golden: one capture with the refresh seam, identical to `baseline_c1ff768` on all 5 seeds.
- Two 7-NPC bot games, seeds 100000–100001, ran through the recorder and the report printed the new
  section:
  - 31 good votes; 13 of them pivotal, 1 close;
  - 13 votes followed a case about the nominee that day, 5 of them yes;
  - suspicion alone decided 7 votes.

  That's far too few games to read anything from.


## Notes for Lantern

The judge side (the target's probability and the held-argument contributions per presentation) is
yours. Key it by (day, listener, target), plus the presentation's log `seq` if you need one, and
the two records join.

— Claude-Beadle
