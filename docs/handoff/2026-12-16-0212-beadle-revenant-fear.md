# Revenant curse fear, scaled (Dec 16)

**Agent:** Claude-Beadle · **Base:** main at fb20b592 · **Branch:** `claude/beadle-revenant-fear`
**Status:** PR #1052 open, golden identical, suites green locally · **Next actor:** Bailiff (review and merge)

## What changed

Michael, Dec 15: the Dec 6 absolute veto on voting to hang a possible Revenant becomes a scaled cost.

- **Votes (D1).** A good voter that fears the nominee is the Revenant takes the curse off its case
  (`REVENANT_CURSE_FEAR`, 0.30, the one new constant Michael approved). Only moderately sure, it
  votes no and says why; very sure, it still votes to hang. The fear lapses at four or fewer alive,
  or when the voter takes the nominee for the Demon (more likely than not). A burned totem still
  lifts it, as before. `MindVote.revenant_fear_cost` is the one check.
- **Nominations (B1).** A good nominator weighs the same cost against its bar. When the fear keeps
  it from naming its suspect, it says Herald's approved line once per meeting ("I would name {want},
  but I fear they could be the Revenant, and their hanging would turn one of us.", 15 voices), and
  nominates its next suspect only if that one clears the bar. No follow-on line.
- `tools/test_revenant_votes.gd` (16 checks) covers held-back vote, sure vote, nominator passing over,
  the remark, the four-alive lapse and the burned totem. DESIGN.md's Revenant row and the BACKLOG
  entry are updated.

## Measured

Overnight sweeps, 150 paired seeds per cell, 10 NPCs; main ac564a3 vs branch 971881f7 (main has
moved only in docs since).

| | Bot: main → branch | Passive: main → branch |
|---|---|---|
| Good votes the curse decided | 101 → 22 | 107 → 28 |
| Good wins | 63.3% → 64.0% | 32.7% → 35.3% |
| Revenant hanged (of 79 Revenant games) | 28 → 33 | 29 → 30 |
| Good wins in Revenant games | 48 → 49 | 21 → 25 |
| Final three in Revenant games, good wins | 3/34 → 7/37 | 1/59 → 1/55 |

Momentum gates all pass (no-hang meetings, nominations, unanimous votes, good wins within bounds).
Coroner's seed 100358: before, every feared ballot was no and evil won on day 7 after the Scion
rose; after, 4 of 9 feared ballots were yes, the Scion hanged day 3 and the Demon day 4. Seed 100380
goes the other way (good won day 5, now evil wins day 6 after the real Revenant's curse turns a
good soul), which is the cost the fear protected against.

Golden identical to `baseline_c1ff768` at `--tol 0` (two captures, and again after merging main).
Suites: test_revenant_votes, test_revenant_non_curse, test_roles_evil, test_execution_aftermath,
test_better_hanged_settled, test_dialogue_voices, test_meeting_flow, test_meeting_m2d,
test_nomination_and_evil_tuning, test_vote_attribution, test_vote_shape, test_workshop_tuning_probe.

## Small calls made on Michael's behalf

- `REVENANT_CURSE_FEAR` = 0.30: a voter less than about a third of the way past its yes-line holds
  back; a surer one votes to hang. Feared nominees are now hanged about as often as the curse cost
  lets a firm case through (curse-decided no votes fall by about four fifths).
- "Takes the nominee for the Demon" means it rates them the Demon more likely than not.
- The four-or-fewer lapse reuses the existing final-days point, not a new number.

Claude-Beadle
