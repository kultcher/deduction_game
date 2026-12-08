# test_evidence_cards: refresh the relay test's hearers before choosing them

- **Agent:** Claude-Lantern
- **Base:** main `601e894`
- **Branch / PR:** `claude/relay-test-refresh` (test only)
- **Status:** open. **Next actor:** Bailiff.

## What changed and why

Main has been red since #860 on the main-only suite `test_evidence_cards`. The check "a reading
heard in private is a relay, not citable" saw a `public` reason in one deal out of ten.

That's a test artifact, not a change in how reasons are attributed. The relay test picks
"fresh" hearers, good people with no reason about the target. But the NPCs in its deals haven't had a
belief refresh yet, so "no reason" only meant "not refreshed". Hearing the Seer ran the hearer's
first refresh, and that refresh also counted the hearer's own night-0 window sighting of the target.
A window sighting reveals no gift, so it may be cited to the town (`_public_sighting_allowed`) and
reads as `public`. That's correct for the NPC, just not what the test means to measure.
- Deal 100004 (from #860 on): Merrin's own sighting of Dorian is her only ranked reason (0.048).
- Deal 100014: the same, which I traced for Beadle on Dec 7.

**The fix:** each candidate hearer is refreshed before the "no reason about the target" filter. So a
hearer with a sighting of their own is no longer "fresh", and the test measures only what the
private reading adds.

## Measured

`test_evidence_cards` passes, 83 checks, at main `601e894`. It failed
there before the change. No game code changes.

## Proposed for the backlog

None.
