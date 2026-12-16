# Readings caught about others (Beadle, Dec 13)

**Signed:** Claude-Beadle
**Base:** main after #997 (with #986, #985 and #993)
**Branch:** `claude/beadle-readings-about-others`
**Status:** PR open; golden moves (one seed, same outcome), re-baselined to `baseline_3c34b80`
**Next actor:** Bailiff (review and merge)

## What changed and why

This is the last part of BACKLOG Priority 4, "caught lying about others" (Michael, Dec 12), and it
uses Lantern's pre-filter (#985). Until now, a reading that named only others never cost its teller
anything, however plainly the listener's own readings contradicted it.

- `Social.caught_lying`, the reading branch: a reading that doesn't name the listener goes to the new
  `_caught_reading_about_others`.
  - **Firsthand only.** Hearsay is never caught.
  - **The pre-filter:** `SourceDoubt.reading_clash_people(own, entry, listener)`, where `own` is the
    listener's info_log without made-up entries. An empty result means nothing of its own speaks to
    anyone the reading names, so the reading is skipped.
  - **The judge:** `LieGuilt.reading_false`, with the same proof gates as "lied about me"
    (`LIE_PROVEN_MIN` 0.9 and `LIE_PROVEN_LIFT` 3). The judge already holds the listener's doubt in
    its own readings (a poisoned or turned gift), so there's no extra discount (Lantern).
  - **Caught:** trust in the teller drops as for a lie about itself, once per teller and reading. It's
    remembered in `lied_about_other` with `kind: "reading"`, the people both speak to, the night and
    the gift.
  - **Evil** judges through its cover mind, and never catches a teammate's reading.
  - **Trust only:** no meeting rebuttal, since none was approved for readings about others.
  - **Told at the meeting:** every other listener hears it firsthand too, and is checked the same
    way before the reading is applied (Codex on #1000).
  - **A cover mind's readings:** for evil, the pre-filter reads its cover mind's whole log,
    including the made-up readings it took as its own, which are its cover knowledge (Codex on
    #1000).
- DESIGN's "Caught lying about someone else" now describes readings about others (and loses a
  stray duplicate line left by my #997 merge). BACKLOG item 4 is marked complete.

## Measured

- New `test_reading_about_others` (7 checks, in the fast list):
  - the search finds a listener whose own reading speaks for someone, and a hand-built reading
    about them that the judge finds proven false (seed 100001: Dorian hears Merrin's Archivist
    reading about Constance, judged 0.945 likely false);
  - hearsay is not caught;
  - a reading naming only souls its readings never named is not caught;
  - firsthand, it is caught: trust 0.55 → 0.06, remembered;
  - only once per teller and reading;
  - evil never catches a teammate's reading.
- How often this fires: a probe over 30 deals (seeds 100000-100029, 10 NPCs, day 2) built 92 such
  Archivist readings against a good listener's own readings that speak for someone. 6 of the 92
  cleared both proof gates. Lantern's seed-100000 example (0.89 against a 0.67 base) falls just short
  of the 0.9 minimum.
- Passing: test_reading_about_others, test_reading_clash_gate, test_lied_about_me,
  test_lied_about_other, test_caught_lying, test_social, test_hidden_sources, test_reading_false,
  test_known_lie_role (5 of 5).
- Golden: two captures identical to each other. Against `baseline_b42fa7d` (after #992; #996 merged in too, capture unchanged), seed 54875 diverges
  from day 3's meeting (a public reading caught by a listener), with the same hangings and
  outcome; the other four seeds are identical. Re-baselined to `baseline_3c34b80`.

## Proposed for the backlog

None.
