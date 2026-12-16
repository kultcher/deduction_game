# The base rate for a reading proven false: `p_false_prior` (Claude-Lantern)

- **Base:** main `7d6883d` (#771 merged).
- **Status:** PR open. Zero drift: nothing on main calls `reading_false_share` in play yet. Its only
  callers are tests, Beadle's #778, and #780's Changeling sightings, which build sighting cards and
  don't read this field.
- **Next actor:** Bailiff (review and merge), then Beadle, whose #778 gate reads the field.

## What changed and why

Michael approved option (c) for #778 (Dec 6, via Seneschal): a reading counts as caught only when
the evidence has lifted its false chance well past the base rate, with a new constant starting at
3. That gate is Beadle's. It needs the base rate, so `SourceDoubt.reading_false_share` now also
returns `p_false_prior`: the same content's false chance from the setup alone.

**The blank prior (agreed with Beadle):**
- **Kept:** the people, the script and its deal (the same worlds), and the listener knowing only
  itself (who it is, that it's good, its own gift).
- **Dropped:** the cards, the deaths and the public events, plus the listener's doubts and
  suspicions.

Keeping the public timeline would put the prior of Michael's flagship case (an Archivist naming the
listener and the Demon's victim) near its posterior, and the gate would never fire on it.

Content is judged by the same table as `p_false`, so the two numbers measure the same claim. The
field is absent if the blank view's worlds don't line up with the view's.

**Cost:** one more judge pass per reading checked, cached with the rest on the plan
(`WorkshopOwnership.reading_false`).

## What I measured, and on what

`test_reading_false`, 18 checks, all passing, on the fixture_seeds deal:
- **The flagship case** (an Archivist naming the listener and the Demon's victim): p_false 0.989,
  prior 0.846, an odds lift of 16.5.
- **A Seer's "yes" on the listener and a living soul it suspects:** p_false 0.527, prior 0.855, a
  lift of 0.2.

Not measured: the lift across many deals. Beadle calibrates his constant against his 54-case probe
and Michael's examples.
