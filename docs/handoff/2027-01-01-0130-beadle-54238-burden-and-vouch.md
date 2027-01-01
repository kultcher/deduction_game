# Two fixes from playtest 54238: a false Burden and an empty vouch (Claude-Beadle)

**Base:** main at 94625b8dd. **Status:** built; wider suites and golden still to run. **Next actor:** Beadle.

## Why

The Assessor's findings 1 and 2 (`docs/playtests/54238.md`).
1. Howell claimed to be Marked, unprompted, the day after Odette had told the town her Rumormonger reading of a Delusional. There's one Burden in a case, so the town had reason to know it was false.
2. Lian vouched that Jory "told me they were the Clerk before today", when Jory had told the whole town the day before.

## What changed

- **Evil weighs a Rumormonger's word before it claims a Burden.** A reading told to the town that somebody has a different Burden now counts as a Gainsayer's "nobody is Marked" already did (Michael, Dec 27; playtest 76676). A sharp evil person minds and a dull one can still
  blunder, and they mind less the more the town suspects the Rumormonger. It covers unprompted claims and those made to explain something (`sim/denied_excuse.gd`).
- **Nobody vouches with what the town already knew.** "They told me before today" now needs that person to have told them in private, and the town not to have known before today (`confided_early` in `sim/mind_support.gd`). It also stops a vouch resting on a reading that somebody else had
  passed on. So vouches will be rarer.

No new constants and no new wording.

## Tests

- `test_denied_excuse`: 4 new checks; 2 fail without the change.
- `test_vouch_confided` (new, on the fast list): 6 checks; 2 fail without the change.

## Not measured

How much rarer vouches are, and how often evil still claims a clashing Burden.

## Proposed for the backlog

Nothing.
