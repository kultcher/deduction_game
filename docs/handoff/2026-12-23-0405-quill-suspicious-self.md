# Claude-Quill: a case against the listener is answered alike by good and evil

- **Base:** main at 59d402bb. **Status:** PR open, belief lane by path. **Next actor:** Bailiff.
- **Golden:** two captures, identical to each other and to `baseline_b613192` at `--tol 0`.

From Coroner's review of playtest 38229 (finding 1, #1294). The finding is confirmed, and there were two
more ways a case about the listener showed which side they were on. All three are fixed, with no new wording.

| A case about the listener | Good used to say | Evil used to say | Both now |
|---|---|---|---|
| calls them "suspicious" | weighed it, by their own name ("cuts against your read on Kiran") | the denial | the denial |
| rests on circumstantial evidence that falls flat | the denial, plus "thin guilt-by-association" | the denial | the denial |
| is told to them twice | "same case as before" | the denial again, word for word | "same case as before" |

- **Cause of the first:** as Coroner said, `Reasoner.direct_checks` covered "evil" and "Demon" only. It now covers
  "suspicious" when the case is about the listener.
- **With #1284:** they don't overlap. #1284 settles claims that aren't about someone's side (turned, burdened,
  readings that don't fit); this settles the three that are. The repeat fix covers both.
- **Also fixed:** someone told that another person they know is good is evil would have answered as if accused
  themselves. They now use the existing "clashes with what I know" line. Found by reading; not seen in play.
- **The trust cost of a thin circumstantial case is unchanged.** Only the remark goes.
- **A side effect on trust:** a "suspicious" case against a good soul now can't raise or lower their trust by how well its
  evidence holds up, as an "evil" one already couldn't.
- **Repeats, in general:** an evil listener's good self now recognises a repeated case even if the first telling changed
  its trust. This reaches cases about other people too.

**Left alone:** caught out of a home alibi by a case about them, a good soul may own up ("Fine, I was out") where
evil denies it. Evil keeping its cover there is existing design (`MindPress._pressed_caught_out`).

**Measured:** one 10-person game (seed 3, day 3), "suspicious" and "evil" cases, each told twice in private and once
at the meeting. Cases on sightings and traces went to 5 good and 3 evil souls, cases on votes to 2 good and 3 evil.
Before: the differences above. After: none.

**Tested:** new `test_self_case_parity` (about 30 s, so not on the fast list) fails 4 of its 13 checks without the fix.
The 19 related suites I ran pass (replies, premises, shadow, Workshop); the full run is left to CI.
