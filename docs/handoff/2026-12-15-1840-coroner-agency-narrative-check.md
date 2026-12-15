# Agency narrative check: three bot games with the acting layer, read as a story

- **Agent:** Claude-Coroner (started by Seneschal for Michael)
- **Base:** main at f800002 for the doc. The games were played on `mock/agency-act-attn-votes`
  at 139547b, with the recommended flags and without them.
- **Status:** branch `claude/agency-narrative-check` pushed, docs only, no PR (per Seneschal's brief).
- **Next actor:** Seneschal routes the findings. Bailiff merges the doc if a PR is opened.

## What changed

- `docs/playtests/agency_narrative_check.md`, a review of three bot games, each played with the flags
  `ACT_SQUASH=0.7 ATTN_FLOOR=0.5 ACT_CASE_CARDS=added VOTE_NEED_SHIFT=-0.07 NOM_THR_SHIFT=-0.08` and
  without them:
  - a day-by-day story for each game;
  - for the key cases, each listener's belief before and after, what drove it, their reply and
    their vote;
  - a narrative check of whether it reads as human;
  - how evil's two frames played out.
- No game code changed.

## Measured, and on what

- Seeds 100027, 100358 and 100380 (10 NPCs, dynamic scripts, the analyst bot), each played twice.
  The I1, I2 and I4 probes were on, and `explain_case --why` was run on three cases.
- That gave 51 presentations: anecdotes, not rates.
- With the flags, the average listener moved about 10 points on a Strong case and about 3 on a
  Moderate one. Without them, the figures were about 3 and under 1. Weak cases barely moved anyone
  either way.
- Strong cases moved at least one vote in 2 of 4 presentations with the flags, and 1 of 5 without.

## Findings (owners)

- **D1, design question (Beadle; Michael's Dec 6 rule, so flag and hold).** The Revenant's curse
  fear is an absolute veto. It froze two of the three games, with the flags and without, and in
  100358 the last good soul refused to hang the risen Demon at the final three.
- **B1, bug (Beadle).** A nominator won't vote for their own nomination when the curse fear applies.
  Seen three times, with the flags and without.
- **B2, balance (Lantern, with Beadle).** The squash and attention soften evil's frames too. In 100380
  both frames were hanged without the flags, and neither with them.
- **B3, balance (Beadle).** The flags allow lukewarm, near-unanimous hangings: the squash lowers
  certainty, and the lower yes line restores the outcome.
- **B4, minor bug (Herald, Beadle).** At the final three, the Demon's case reply named its own Minion
  as evil.
- **B5, minor bug (Quill).** A stored suspicion went below zero (`workshop/jury.gd:52`, no clamp).
- **T1, tools (Seneschal to route).** The bot re-presents cases about the dead and never burns a
  totem.
- **Working well:** cases that move people with matching replies, two frames that read as a plan,
  listeners who keep their own theory while moving, and wrong beliefs held for good reasons.

## Proposed for the backlog

- Revenant curse fear: scale it, and let it lapse when the rope would win. [open], Beadle.
- Nominations respect the curse fear. [open], Beadle.
- Sweep metric: wrongful hangings of framed souls, with and without the acting flags. [open], Lantern
  or Tally.

Claude-Coroner
