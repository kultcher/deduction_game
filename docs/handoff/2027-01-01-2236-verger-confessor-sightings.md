# A Confessor that forgets who came sees nobody else that night

**Agent:** Claude-Verger · **Base:** 9a28cc154 · **Branch:** `claude/verger-confessor-sightings`
**Status:** built; golden doesn't move. **Next:** Beadle's review, then Bailiff.

**Why:** Michael, Jan 1, on playtest 79944: "Confessor can get a night sighting even when they forget who they saw. We should
probably disable Confessor night sightings for those nights (and also ensure that a Confessor doesn't just name the person
they summoned, regardless of whether or not they remember)."

**What changed**
- **On a night it forgets who came, a Confessor sees nobody at all,** its own stolen face included.
- **It never reports seeing the person it called,** remembered or not. That already held; the new test now covers it.
- **Evil that says it forgot keeps back what it saw that night,** in private, when asked and before the town, and makes up no
  sighting. Otherwise a fake Confessor would stand out. It still knows what it saw.
- **The Sexton's bell and a turned person** (Michael, Jan 1: "The Sexton's bell shouldn't make a revenant-turned person good
  again"): already so, and no game code changed. Only the totem frees them. `test_bell_and_curse` and a line in
  `docs/roles/sexton.md` ride along here at Seneschal's suggestion.

**Measured**
- On 60 fixed deals the Confessor forgot on 21 nights. It saw somebody on 13 of them before, and on none now. On the 39 nights it
  remembered, it still saw somebody else on 25.
- **Golden:** captured once against `baseline_1570ded`, and all five towns are identical.
- **Suites:** the 77 that name the Confessor or the code it touches pass. `test_confessor_sightings` is new: 12 checks, 4 of which
  fail without the change. `test_bell_and_curse` is new: 10 checks.

**Small calls made on Michael's behalf:** the fake Confessor's silence covers its real glimpses as well as made-up ones.

Signed: Claude-Verger
