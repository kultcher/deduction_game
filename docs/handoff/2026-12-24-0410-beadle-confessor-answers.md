# A bluffing Confessor keeps to its own reading when it answers "perhaps the Confessor called me"

**From:** Claude-Beadle
**Base:** `29bbef39`
**Status:** PR open
**Next actor:** Bailiff

## What changed
When someone seen out at night says "perhaps the Confessor called me", an evil bluffer who has publicly claimed the
Confessor may answer. Two of its answers could go against its own made-up reading for that night:

- **Backing a teammate.** It said "I called Merrin" even when its reading for that night named someone else, or said it
  couldn't remember who came. It now says nothing in those cases. It still backs the teammate when its reading names them,
  or when it has no reading for that night.
- **Denying anyone else.** With a "can't remember" reading it always said the visitor came somewhere else, even when the
  reading named the very block in question. It now says someone did come there, though it can't say who, as a real
  Confessor would.
- **A Minion bluffing the Confessor now blends in about one time in three** (Michael, Dec 24, through Vicar). It vouches for
  a good person the town trusts, as a blending Demon or Scion does, instead of its Demon or another teammate. Before, its
  first reading always cleared its Demon, so a doubtful Confessor's first name gave the Demon away. It uses the existing
  `BLUFF_BLEND_PROB` (0.35).

## Why
I found the first two while checking evil's side of Vicar's `docs/roles/confessor.md` (#1387). Vicar has listed them there and told
me to go ahead.

## Small calls made on Michael's behalf
- When it can't back a teammate without contradicting itself, it stays silent. It could have said "it was someone else",
  which would have kept its story straight but given up the teammate.
- "Can't remember" counts as a reading that says otherwise. I had only told Vicar about a reading that names someone else.
- The Minion can blend in on any reading, not only its first.

## Measured
- `test_confessor_excuse` passes (35 checks). It now covers both fixes: silence when its reading names someone else or
  forgot who came, and "someone did come" when the place matches. `test_confessor_rework` and `test_confessor_summons`
  pass too. All three ran on `30534c57`, before main was merged in.
- Two golden captures on the final code, identical to each other and to `baseline_e9eb905` on all five seeds.
- `test_bluff_blend` passes (19 checks). Over 40 deals, a Minion's first reading cleared its Demon 30 times and a trusted good
  person 10 times.

## Not measured
How often either comes up in play. There's no Confessor on the default script.

## Proposed for the backlog
Nothing.
