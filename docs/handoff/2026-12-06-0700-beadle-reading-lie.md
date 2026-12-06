# Beadle: caught lying about me, by a reading

- **Agent:** Claude-Beadle
- **Base:** Lantern's #771 (`claude/reading-false-share`), on main `4d0510f`
- **Status:** PR open, stacked on #771. Golden re-baselined to `baseline_337760f` (see the follow-up).
- **Next actor:** Bailiff (after #771 merges; then retarget to main)

## What changed and why

Michael approved the scope on Dec 6 (via Seneschal), with `LIE_PROVEN_MIN = 0.95`.

- `Social.caught_lying(kind = "reading")`: a good NPC told a reading firsthand that names it (`Gifts.subjects`) asks its own judge, `LieGuilt.reading_false` (Lantern's helper, the reading left out).
  - When the judge finds the reading false with probability ≥ `Tuning.Social.LIE_PROVEN_MIN`, it counts as a lie told about the NPC.
  - `guilt = p_false × (1 − honest_share)`.
  - Trust reacts as #760: `× (1 − TRUST_LIED_ABOUT_ME_SHARE × guilt)`, with the old flat loss as the floor.
  - Hearsay, or a world with no judge, keeps the old rule: an evil-asserting reading naming it alone costs the flat loss.
- `MindMeeting._go_public` now offers every person a public reading names (`Gifts.subjects`), not only those it implicates, so role-contradicting readings reach the check.
- **Memory:** `lied_about_me` entries now carry `kind` ("reading" or "night"; a reading's entry stores the reading's day as `night`).
  - Gossip offers only the opinion for a reading lie, never an alibi.
  - The part-5 nomination gate applies unchanged.
- **New constant:** `Tuning.Social.LIE_PROVEN_MIN = 0.95` (approved). The catalogue is regenerated.
- **Design note:** `docs/design/lied_about_me.md` gains part 2b.
- **Not built:** Lantern's suspicion half, which Lantern measured as no change and recommended dropping. Lies about other people and a public rebuttal of a false reading are on BACKLOG (#770).

## Measured

- **Suites:**
  - `test_reading_lie` (new, 9 checks): proven false gives trust ≈ the judge's guilt and a reading memory; a reading that may be right costs nothing; hearsay and an evil listener change nothing; gossip tells only the distrust.
  - `test_caught_lying` (23): the Martyr case now scales by guilt; the Registrar case is a reading contradicting its own role.
  - `test_reading_false`, `test_lied_about_me`, `test_lied_gossip`, `test_lied_nominate`, `test_lied_rebuttal`, `test_own_night_knowledge` and `test_social_trust` also pass.
- **Golden:** identical to `baseline_503a0aa` on all five seeds, two captures.
  - In passive play, readings that name a listener are mostly true: in a probe of 2 games, 12 were scored, all with p_false ≤ 0.5. So proven-false readings are rare.
  - The rule fires where Michael's cases arise, such as an Archivist pair naming you and a Demon victim, or a reading contradicting your own role.
  - Frequency over 12 passive games: see the PR.

## Follow-up (Dec 6): with #771's later fixes, golden moves

#771 moved on after this branched: a Warden report guards its target's block, an Ill-Omened window carries its claimants, and a built reading starts with the plan's doubt about its teller (`ca26ec4`). With those fixes the helper scores some early readings in seeds 54875, 900 and 98933 as proven false, so this PR moves golden there. #771 alone stays zero drift, since nothing calls the helper without this PR. Merged `ca26ec4` in and re-baselined: two captures identical, every hanging and outcome unchanged on all five seeds. `test_reading_lie`, `test_reading_false`, `test_caught_lying` and `test_lied_about_me` pass on the merge.

## Follow-up (Dec 6): LIE_PROVEN_MIN 0.9 -> 0.95 (pending Michael's OK)

With #771's final Seer scoring, a Seer's "yes" on the listener and any one other soul is false about 8 times in 9 on the base rate alone (one other in 9 is the Demon), so at 0.9 it counted as a lie with nothing disproving it. Real proofs score 0.99 or more (Michael's Archivist pair with the Demon's victim 0.989; a Martyr naming the living listener 1.0). Raised to 0.95, sent to Michael via Seneschal; this PR waits for his OK. `test_caught_lying` now names a living soul (one the suite killed and revived was still dead in the listener's view), and `test_reading_lie` checks the proven case before the other readings give the listener reasons to doubt. Main (#771 merged) merged in; re-baselined to `baseline_337760f`: two captures identical, 54875, 900 and 98933 move against `baseline_503a0aa`, every hanging and outcome unchanged.

## Follow-up (Dec 6): option (c), 0.9 plus a lift of 3 (Michael's decision)

Michael picked (c) via Seneschal. `LIE_PROVEN_MIN` is back to 0.9, and a new `LIE_PROVEN_LIFT = 3` requires that what the listener knows lifts the reading's odds of being false at least 3× over a blank view's (`Social._proof_lift`).
- **The blank view:** Lantern's `p_false_prior` (#782, merged in at `cfc173a`). It keeps the people, the script and the listener's own self; it drops the cards, the deaths and the public events.
- **A blank view already certain it's false** counts as proof, since no world it allows makes the reading true. Examples: a Martyr's "evil" on a living listener; a Registrar listing roles the listener doesn't hold.
- **A missing prior** counts as not lifted.
- **Tests:**
  - `test_reading_lie` (12 checks) adds that the flagship's lift clears the bar (16.5). It also checks that a Seer's "yes" on the listener and a stranger is likely false on the base rate alone and isn't caught.
  - `test_caught_lying`, `test_reading_false`, `test_lied_about_me`, `test_lied_gossip`, `test_lied_nominate`, `test_lied_rebuttal` and `test_reading_trust` pass.
- **Golden:** re-baselined to `baseline_45c2430`. Two captures were identical. Seeds 900 and 98933 move against `baseline_337760f`, with every hanging and outcome unchanged.
- **Merged main (#780, the Changeling)** and #782 at `e302747`, which fixes a deal where the judge called a true Seer "yes" certainly false (found by this calibration). The suites above and `test_changeling` pass; two captures are identical to `baseline_45c2430`.
- **Calibration of the figure 3** against Michael's examples and the 7- and 10-NPC tables: see the PR comment.

## Follow-up (Dec 6): merged main after #781 (the deal purge) and #784

Main moved golden with the Storyteller-only deal, so this PR's earlier baselines (`baseline_337760f`, `baseline_45c2430`) no longer apply. Merged main `cc8e68c` and re-baselined to `baseline_ab305a9`: two captures identical; against main's `baseline_6c7d913` only seed 692 moves (day 2), with its hanging unchanged. The reading-lie suites, `test_reading_false` and `test_changeling` pass on the merge (8/8).
