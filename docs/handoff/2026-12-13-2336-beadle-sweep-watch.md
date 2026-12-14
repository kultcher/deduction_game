# Balance sweep: collect the "Watch in the next sweeps" list

**Agent:** Claude-Beadle · **Base:** main `31e1ef5` · **Branch:** `claude/beadle-sweep-watch`
**Status:** PR open · **Next actor:** Bailiff (review and merge)

## What changed and why

Michael's go-ahead on Dec 13, via Seneschal: extend the sweep recorder and report so that every item
under "Watch in the next sweeps" in `docs/balance_sweep.md` is collected. This is tooling only:
sweeps stay on hold, nothing in `sim/` changed, and golden is identical. Bailiff checked the list
against `fd2f0f5`, and this PR covers each item marked partial, logged or missing there.

- **`tools/sweep_record.gd`:**
  - A new `watch` field of raw tallies, read from the finished game and its log only (no draws, no
    decisions).
  - The autoplay Lookout counts (`vigils`, `vigils_seen`, `vigils_demon`) are copied into the record.
- **`tools/sweep_report.py`:**
  - A "Watch list" section per cell, with each item beside its reference figure.
  - The evil-bluff table gains a "By the Demon" column.
- **`docs/balance_sweep.md`:** every watch item is now marked as recorded, the report section is
  explained, and the record schema lists the new fields.

What the watch field holds:

- **Kill picks:** for each kill night (a night the Demon killed someone), everyone good alive that
  night, bucketed by the worth of their latest public claim, and whether the Demon killed them. The
  Warden is counted separately. This uses the same measure as the 120-game reference (actual kills).
- **Strong good claimants hanged:** how many strong good claimants there were, and how many of
  them were hanged.
- **Spared frame:** for each day a strong good claimant is alive after claiming, the number of kill
  nights since the claim (0, 1, or 2 or more), and whether `frame_history` held them as the Demon
  frame that day.
- **Wrongful hangings by frame:** each good person hanged, by the frame evil held on them that day
  (Demon, Minion, both, or neither).
- **Bluff pool:** the dealt bluff pool from the grimoire entry, and the Demon's opening bluff.
- **Counts:**
  - Lookout asks, with how often good askers named evil.
  - Vouches and exonerations, split into window alibis and the rest.
  - Vouches caught: both the catches and the distinct lies caught.
  - Rebuttals of a lie about another person.
  - Readings about others doubted.
  - Confrontations.
  - Confrontation lies (also included in the lies total, and shown separately).
  - Evil alibi lies.

## Small calls made on Michael's behalf

- **"Strong" uses the public worth.** Bailiff suggested `Evil.kill_claim_value`. I used
  `Evil.public_claim_value(role, night)` instead, because a finished game no longer holds the live
  state that `kill_claim_value` reads. Strong is worth 4 or more, mid 3 and low 2. A spent
  first-night gift, the Martyr and the Veteran are worth nothing.
- **Kill picks count actual kills** rather than the Demon's choice before protection, to match the
  reference figure.
- **I derived the spared frame from `frame_history`** instead of logging the score part, so `sim/`
  stays untouched.

## Measured

| Check | Result |
|---|---|
| Golden capture | Identical to `baseline_c1ff768` on all five seeds |
| Report run | 16 autoplay games, 10 NPCs, seeds 100000–100007, dynamic scripts: 8 passive, 8 with the bot |
| Report output | Prints every watch item and the new bluff column; excerpt in the PR body |

The counts in that run are far too small to compare with the references.

- **Zero in all 16 games:** confrontations, alibi lies, window alibis and caught vouches. Their
  tallies read the exact log names the game writes (`confront` think, `alibi_lie`, the `supporter`
  move `exonerate` with how `alibi`, and `npc_trust` with `vouch: true`). I didn't force one of each
  to see a nonzero count.
- **No Lookout asks in passive games.** That fits passive games, where the player keeps no
  Lookouts.

I didn't run any suites. None cover the sweep recorder: `test_evidence_stats` covers only
`evidence_stats.gd`, which is unchanged.

— Claude-Beadle
