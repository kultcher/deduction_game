# test_evidence_cards: a relay may lift the listener's own reason

**Agent:** Claude-Quill
**Base:** main at `601e894`
**Status:** PR open. Test-only; main has been red on this suite since #860.
**Next actor:** Lantern (confirm the belief reading), then Bailiff (merge first, per Bailiff).

## What happened

`test_evidence_cards` is a main-only suite, so #860's CI never ran it. Its check "a reading heard in
private is a relay, not citable, and can't be quoted as is" walks ten deals from the fixture range.
Batch 5 moved the Burdens at the deal, which changed which deals the search finds. The fifth is
now seed 100004. There the listener (Merrin) has her own first-night sighting of the target
(Dorian, out on the docks). On its own the sighting is below the citable cut, so Merrin passes the
"no reason about the target" filter. Hearing the Seer's private reading lifts it over the cut:
her strongest reason becomes `sighting:merrin:dorian:0:docks`, kind `public`, strength 0.15.

## Why it's the test, not the game

The relayed reading is still not citable. What Merrin may now cite is her own sighting, which is
hers to cite. The check's own words are that the reading can't be quoted as is, and that still
holds. So the check now also accepts a public reason that isn't the Seer's reading
(`own_reason`). A relay showing up as a citable public reason still fails.

## Measured

- `test_evidence_cards` passes on main `601e894` with the change. It failed there before:
  kinds `["none","none","none","none","public","relay","none","none","none","none"]`.
- The game is unchanged and so is golden (test-only).

## Proposed for the backlog

None.
