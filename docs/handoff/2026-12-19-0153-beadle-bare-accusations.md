# Evil's bare accusations: borrow the town's reason, otherwise sometimes hold its tongue

- **Agent:** Claude-Beadle
- **Base:** main at 4671ed5 (merged in)
- **Status:** PR open, waiting for review
- **Next actor:** Codex, then Bailiff
- **Golden:** moves. Re-baselined to `baseline_6ebdff3`, replacing `baseline_84d88be`.
- **Item:** smarter evil, "fewer bare accusations".
  - Michael's ruling (Dec 18) replaces the Nov 22 "about 10% fewer": evil first borrows a reason
    from the town's talk about its frame, and otherwise accuses less, aiming at about 1.5 times
    good's rate of bare accusations, not parity.
  - The ruling approves any new constants it needs.

## What changed and why

### The measurement that started it

- On main, 42% of evil's meeting accusations were bare ("something's off about them", with nothing
  behind them), against 28% of good's.
- Per living NPC each day, evil made bare accusations 2.2 times as often as good.
- Source: docs/notes/smarter_evil_surveys.md section 3; 24 bot games.

### Now (sim/mind_meeting.gd)

- **`_evil_reason`:** when evil has no lie of the team's to cite against its frame
  (`Evil.bluff_reason`), it borrows the reason its good self would give that the town already has
  (`citable_reason(..., "town")`, the cover mind's public case).
  - Every borrowing is logged (`use: borrowed_reason`).
  - It applies to the meeting accusation and to joining someone else's (`accuse_named`).
- **Holding its tongue:** with still nothing to say, and the accusation would really be bare
  (`_bare_for_evil`), evil holds its tongue with chance `Tuning.Evil.BARE_ACCUSE_HOLD`.
  - "Really bare" means:
    - nobody else has accused the frame at this meeting, which would make it an agreement;
    - it has no told-later reading on the frame to hint at;
    - the player hasn't told it the same.
  - Each hold is logged with its reason (`use: bare_accuse_held`).
- **New constant `Tuning.Evil.BARE_ACCUSE_HOLD = 0.4`**, approved under the Dec 18 ruling.
  tuning_catalogue.md is regenerated.
- **Also, sim/roles/clerk.gd:** a comment on why the Clerk's blend rolls 0.35 rather than
  `blend_chance` (Michael, Nov 18, on #264; kept Dec 18).

## Measured

- **Games:** bot games, 10 NPCs, seeds 100000–100011 and 100020–100031 (24 games, the same seeds as
  the survey).
- **Before:** main at 7f387cb. **After:** this branch. Both carry logging only, on
  mock/beadle-bare-accusations and mock/beadle-bare-measure, which never merge.

| | Before: evil | Before: good | After: evil | After: good |
|---|---|---|---|---|
| Accusations | 131 | 169 | 141 | 216 |
| Bare share of accusations | 42% | 28% | 36% | 30% |
| Bare per living NPC each day | 0.22 | 0.10 | 0.19 | 0.13 |
| With a reason given | 34% | 36% | 45% | 29% |

- **Ratio, bare per living NPC each day:** evil to good was 2.2 and is now **1.5**.
- **Ratio, bare share of accusations:** 1.5 and now 1.2 (90% bootstrap over games: 0.9 to 1.7).
- **In the 24 games:** evil borrowed the town's reason 29 times and held its tongue 27 times.

**In game terms:**

- Evil now gives a reason for its accusation nearly half the time, where it was a third.
- Its "something's off about them" has dropped from two accusations in five to about one in three.
- A bare accusation is still somewhat more likely to come from evil than from good, but now about
  one and a half times, where it was more than twice.

**Caveat:** part of the drop in the ratio is good accusing more often (0.43 accusations a day,
against 0.35). The game shifts once evil changes how it talks. Evil's own bare rate fell by about
an eighth.

**Golden:** 692 is identical. 42, 54875, 900 and 98933 diverge on day 2. See
docs/golden_baseline.md for each seed's outcome. In short:

- 54875 now hangs the Revenant on day 3, and its curse fires, where the Demon hanged and good won.
- 900 now ends with a good win on day 3.

## Tests

- New `tools/test_evil_bare_accuse.gd`, 6 checks, slow because it searches 10-NPC deals, so it isn't
  on the fast list. Deals are found with FixtureSeeds, and the meeting is rewound to before evil
  spoke (commented).
  - **Bare case:** holding its tongue gives no accusation and logs the reason. Not holding gives the
    bare line as before.
  - **Borrowing case:** it says the town's reason, and never holds its tongue when it has one.
- Passing: test_evil_play, test_social, test_dialogue.

## Small calls made on Michael's behalf

- **A free hint is bare too.** The free hint ("I have a reason, but I'm not ready to share it")
  that evil can give with no reading behind it counts as bare for the hold, since it stands on
  nothing.
- **Agreements aren't held.** An accusation that would agree with someone else's at the meeting is
  never held: that isn't bare.

Signed Claude-Beadle.
