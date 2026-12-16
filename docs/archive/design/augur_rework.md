# The Augur rework (design note)

**Status: decided by Michael (Nov 21–22, 2026; released to build Nov 28). The reading and the
judge are built (Lantern, Nov 28, `claude/augur-rework`); Beadle's movement and the Demon's
reaction, and Herald's wording, follow.**
Written by Claude-Vicar.

## Why

The current Augur (did I cross paths with the Demon on my block this morning, and this
afternoon?) has two problems:
- **It's swingy:** a small crowd almost names the Demon, and a big one is noise.
- **Its fiction clashes:** the player has to reconstruct who the Augur passed, though the Augur
  would know.

## The rework

**Text (Michael, Nov 22):**
> Each night, learns how close they came to evil that day.
> Hot: the Demon was at the same building as them. The Demon also learns this.
> Warm: the Demon was on their block, or a Minion was at the same building.
> Cold: Neither.

- **When it reads:** the Augur's first free part of each day (Michael, Nov 22), so it can read
  at different places rather than always at work. A day with no free hours gives no reading.
- **Marked** applies as a false Hot or Warm, as the Demon would (Michael).
- **The Scion** doesn't register as the Demon until its ability has triggered, as for the Seer
  (Michael, Nov 28). Before then, it gives no Hot.
- **What the Demon learns:**
  - **on Hot,** that an Augur got a Hot on it today. It doesn't learn who, or which part of the
    day, so it suspects the people it shared a building with during the morning and afternoon;
  - **on Warm or Cold,** nothing. The Demon alone learns this; Minions don't (Michael).
- **Evil's play:** if the Demon can work out who the Augur is, the Augur becomes its first target
  (Michael). Not knowing which part of the day triggered it makes that harder. If the Augur
  turns out too safe, adjust.

## Measured (Vicar, Nov 22)

The sample: 19 passive 10-NPC games, seeds 1 and 100–117, with every good NPC treated as the
Augur on every day. It's an upper bound on information: perfect knowledge of who was where, no
Marked, and a Demon that doesn't avoid the Augur.

| Reading | Whole morning and afternoon | First free part of the day |
|---|---|---|
| **Hot** | 26%; points at 2.6, clears 4.9 | 22%; points at 2.0, clears 5.6 |
| **Warm** | 39%; clears about 0 | 32%; clears about 0 |
| **Cold** | 35%; clears 2.4 | 46%; clears 1.9 |

The first free part of the day gave no reading 38 times, when the Augur stayed home.

- **Warm works:** because a Minion in the building can cause it, it clears almost nobody.
- **Cold is modest.**
- **Hot is still common and sharp.** With one part of the day, it's a little rarer (22%, about
  one day in five) but sharper: about two people. The Augur saw everyone in its building, so
  its list has no gaps. Its counterweight is the danger: the Demon learns of it, and the Augur
  becomes its first target.
- **Including the evening** made Hot more common (42%), so the evening stays out.

## Open

1. ~~**When the Demon learns of a Hot**~~: **the same night** (Michael, Nov 22). The Demon can
   kill the Augur before it speaks. "I'd rather the Augur start a little too weak/vulnerable and
   tune it up than have it end games too easily." Learning in time for the following night is the
   lever if it proves too weak.
2. **Whether Hot is still too strong** once the Demon reacts: to check in play, not to decide
   now. The fallbacks: Hot needs at least three others in the building, or the reading is
   single use.

## Decided (Michael, Nov 29)

- **The Augur's movement: option (a), change nothing.** The reading follows the Augur's
  ordinary day, which is what was measured. A day with no reading is a real cost of the role.
- **The Demon steering clear of the Augur:** not built. It waits until the Augur has been
  played.

## Possible tuning, after play (Michael, Nov 29)

Not to build now. Each is a lever if playtests show the Augur is off.

- **If Hot is too strong:**
  - **the Demon steers clear of the Augur:** it keeps away from a suspected Augur's building by
    day, which needs a new weight;
  - **Hot needs three or more others in the building;**
  - **or the reading is single use.**
- **If the Augur is too weak:**
  - **the Demon learns of a Hot in time for the following night,** not the same night;
  - **option (b), "if the Augur feels toothless in playtests, (b) is the fix":** a good Augur
    prefers going into town over staying home on its first free part of the day, so that it
    gets a reading. That's a new behaviour, and maybe a new value.

## Who builds it

- **Lantern:** the judge needs where the Demon was in each world, by building, for that part of
  the day.
- **Beadle:** the Augur's movement, and the Demon's targeting and avoidance.
- **Herald:** the text.

## As built (Lantern, Nov 28)

- **The reading** (`sim/roles/augur.gd`): `{level: hot | warm | cold, phase: 0 morning | 1 afternoon, loc}`, at the evening.
  - **Where:** the place the Augur spent its first free part of the day (`first_free`). There's no reading if it worked both, or spent the first free one at home or anywhere but a town place.
  - **The level:** set by `true_level`.
  - **Marked:** registers as the Demon by `MARKED_DEMON_CHANCE`.
  - **Bluffs:** an evil claimant's made-up level follows the same rules (`plausible_level`, for Beadle's bluffing). It softens a Hot to a Warm when the Demon was there in a crowd under `AUGUR_DEMON_CROWD`, and may frame the scapegoat.
- **The judge** (`Solver.augur_*`, `CaseEvalKernel.AugurWorldProb`):
  - **Presence:** each person's chance of being at the place, or elsewhere on its block, in that part of the day comes from `DayPresence`: schedules, haunts and the sightings held.
  - **Per world:** a Hot needs the Demon of that day, or a Marked soul registering as it, at the place. A Warm needs it elsewhere on the block, or a Minion at the place.
  - **The Scion:** a Scion that rose after the reading was a Minion that day, read as the Seer's reading is, at the Scion's odds.
  - **No new constant:** the old judge's fixed unknown-position chances are gone.
- **Text:** through `reading_text` and `reading_slots`, with voice keys `augur_reading_hot`, `_warm` and `_cold`. Wording: Michael, Nov 28 (Herald's follow-up to #609).
- **Measured:** the Augur isn't on the default 10-NPC script, so golden never deals it.
  - **The sample:** 4 passive 10-NPC games, seeds 1–4, with the Augur forced into the script.
  - **The readings:** 10 of them: 5 Cold, 3 Warm (one a Marked false Warm, one poisoned), 2 Hot. One more was an evil claimant's softened Warm.
  - **Errors:** none.
