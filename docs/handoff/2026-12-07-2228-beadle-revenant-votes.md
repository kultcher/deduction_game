# Revenant votes: hold back from hanging a suspected Revenant while its totem may stand (Michael, Dec 6)

- **Agent:** Claude-Beadle
- **Base:** main with #849 and #854 (`baseline_7f772c1`)
- **Status:** PR open. Golden unchanged, so there is no re-baseline.
- **Next actor:** Bailiff. Michael: the line below is a draft.

The last NPC part of Michael's Dec 6 systems batch. The Warden-over-Veteran and once-a-day Town
Hall parts went in #846, and the Demon's kill priority and near-unanimous damping in #854.

## What changed

**Holding back (`sim/mind_vote.gd`).** A townsperson who would vote to hang someone, but takes
them for the Revenant, votes no instead, so long as:
- the Revenant is on the script;
- the Demonologist hasn't burned a totem today.

"Takes them for the Revenant" means any of:
- it believes they are the Revenant;
- a reading of its own names the Revenant among a group that includes them (an Archivist's pair,
  for example);
- it heard such a reading from someone else.

A reading is held however it came (Codex on #855):
- its own, or one told to it;
- a dead soul's reading passed on by a Medium, unwrapped from the Medium's own entry as
  `LiveEvidence.social_reading` does (Codex on #855);
- inside a case another NPC relayed, if the case arrived whole (as the shared ledger reads it);
- in a case the Demonologist presented to it and hasn't withdrawn. It is read from the
  presentation's own snapshot: its normalized cards (`evidence`), the selected fact ids and,
  for a deduction, the facts its root endorses (Codex on #855, twice).

The reasoning is the Revenant's curse: hanging it while its totem stands curses one of the town.
It's imperfect on purpose. A reading that names the wrong pair, or one from a poisoned or lying
reader, still sways them.

**Burned totems (`sim/world_base.gd`, `sim/world_night.gd`).** `totem_burned_day` records the day
the Demonologist burned a totem (`find_totem`). That day the town votes as it otherwise would.

**Saying why.** After the vote, one who held back for this reason says so. The voice key is
`vote_no_revenant_curse`, with this draft line for Michael:

> "I'd hang X if I could, but if they're the Revenant the rope curses one of us. Not while their totem may still be out there."

**Test.** `tools/test_revenant_votes.gd` (11 checks), added to the fast list.

## Measured

- **Fast suites:** all 278 pass on main before #849/#854 (Linux). After merging those, these
  pass: `test_revenant_votes`, `test_better_hanged_settled` and `test_meeting_reasons`. After the
  Codex fixes: `test_revenant_votes` (11 checks), `test_meeting_reasons`, `test_lie_severity_votes`
  and `test_presentation_contracts` pass, and golden is still identical to `baseline_7f772c1`.
- **Golden:** captures are identical to each other and to `baseline_1b60fa1` (five seeds,
  `--tol 0`). After the merge, a capture is identical to `baseline_7f772c1` on all five. No golden
  game has a voter holding a reading that names the Revenant on a nominee.

## Not measured

- How often a vote is held back in real play: that needs Revenant scripts with Archivist-type
  readings and an active player.

## Open for Michael

- The wording above.
- Whether a variant is wanted for a voter who simply didn't vote, rather than voted no.

Claude-Beadle
