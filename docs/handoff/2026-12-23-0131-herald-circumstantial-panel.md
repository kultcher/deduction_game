# The Circumstantial Evidence panel

- **Agent:** Claude-Herald
- **Base:** main at 65a787cc, with #1278 and #1280 merged in. They go first.
- **Status:** PR open; belief lane by path (`workshop/canvas_model.gd`, `game/circumstantial_set.gd`).
  Michael approved the mockup (Dec 22); the wording below is still his to approve.
- **Next actor:** Quill for a look at the evidence side, then Bailiff.

From Michael's notes on playtest 32927: a tool like the Trace Solver for how someone has behaved.

- **Solver Tools > Circumstantial Evidence** opens it on whoever the selected premise accuses. Pick a face,
  filter by whom it was toward and by kind, tick what to use, and Add to Workshop makes one card.
- **What it lists** (`game/circumstantial_set.gd`) follows Quill's reading of `extract_hub_incidents`: votes and
  nominations on others, talks, friendships, rivalries with someone the Demon killed, refusals, and the two
  telling traits. What can count starts ticked. Whether it does depends on each listener, so the panel doesn't say.
- **Accusations and struck nominations are listed greyed, with no tick.** Citing an accusation makes a case
  unjudgeable.
- **The card weighs what hand-linking would.** It's the existing circumstantial card with `person`, `toward` and
  `receipt_ids`; `_evidence` expands it. One card for each person and whom it's toward: adding again updates it.
  Its Details can reopen the panel on its own choices.

**Small calls made on Michael's behalf**
- The new card links itself to a premise that accuses that person, if there is one.
- The panel opens only from Solver Tools, not from the Case Board's bottom row.
- The menu no longer adds an empty circumstantial card to link by hand. Existing ones still work.

**Draft wording, for Michael:** the `circ_*` tooltips and `add_circumstantial` in `ui/term_defs.gd`, the panel's
labels, and two lines in the card's Details. Sent to Seneschal in full.

**Tested:** new `test_circumstantial_panel` (28 checks, about 26 s, so not on the fast list): on a played game's own
votes, the card and the hand-linked cards compile to the same case, the Test juror's answer is identical, and the same
incidents count. 16 related suites pass. Golden identical to `baseline_da8a966` at `--tol 0`.
