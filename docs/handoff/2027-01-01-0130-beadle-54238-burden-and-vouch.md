# Playtest 54238's false Burden and empty vouch, and three uses of what only the player knew (Claude-Beadle)

**Base:** main at 5350577fc. **Status:** PR open; golden moves in one game and isn't re-baselined yet. **Next actor:** Bailiff.

## Why

The Assessor's findings 1 and 2 (`docs/playtests/54238.md`).
1. Howell claimed to be Marked, unprompted, the day after Odette had told the town her Rumormonger reading of a Delusional. There's one Burden in a case, so the town had reason to know it was false.
2. Lian vouched that Jory "told me they were the Clerk before today", when Jory had told the whole town the day before.

**What the player knows** (Michael, Dec 31, through Seneschal): "let's just set a general rule that what the player knows should never directly affect NPC-to-NPC interactions." Seven places were listed for him; he said "1-4 are good to fix". The first three are here, and Lantern has the fourth.

## What changed

- **Evil weighs a Rumormonger's word before it claims a Burden.** A reading told to the town that somebody has a different Burden now counts as a Gainsayer's "nobody is Marked" already did (Michael, Dec 27; playtest 76676). A sharp evil person minds and a dull one can still
  blunder, and they mind less the more the town suspects the Rumormonger. It covers unprompted claims and those made to explain something (`sim/denied_excuse.gd`).
- **Nobody vouches with what the town already knew.** "They told me before today" now needs that person to have told them in private, and the town not to have known before today (`confided_early` in `sim/mind_support.gd`). It also stops a vouch resting on a reading that somebody else had
  passed on. So vouches will be rarer.

- **Evil doesn't know a gift told to the player alone.** A bluffed Gravedigger could "confirm" to the town what someone hanged had told only the player. Now it can confirm only a claim made before the town or to evil (`_claim_known` in `sim/roles/gravedigger.gd`). A bluffed
  Medium's made-up message goes by the same (`sim/evil.gd`).
- **A Minion doesn't know what its Demon told the player alone.** If the Demon had told only the player it was home, its Minion wouldn't back the walk it claimed before the town. Now only a denial made to the town stops it, which keeps Bailiff's Dec 23 rule.

No new constants and no new wording.

## Small calls made on Michael's behalf

- The two sets of fixes share one PR, to need one golden slot instead of two.

## Tests

- `test_denied_excuse`: 4 new checks; 2 fail without the change.
- `test_vouch_confided` (new, on the fast list): 6 checks; 2 fail without the change.

- `test_gravedigger_bluff` (2 new checks) and `test_back_walking_claim` (1 new, 1 changed to a denial made to the town): the one about the player in each fails without the change.
- The Medium's part has no check of its own: all it changes is which neighbour a harmless made-up message avoids naming.

- 57 related suites pass on the merged branch.

## Golden

Four of the five games are identical. In 54875, Odette no longer speaks up for Constance on Day 3: Constance had told her she was the Rumormonger on Day 1, and told the town the same day, so Odette no longer considers vouching. Her draws fall differently after that. The hangings
captured are the same. **Not re-baselined yet: it waits for a slot,** so CI's golden check is red until then.

## Not measured

How much rarer vouches are, and how often evil still claims a clashing Burden.

## Proposed for the backlog

Nothing.
