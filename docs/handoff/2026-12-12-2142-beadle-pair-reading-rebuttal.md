# Pair readings answered at the meeting (Beadle, Dec 12)

**Signed:** Claude-Beadle
**Base:** main `ee093ed`, with the docs-only #983 and #984 merged in (`5077bb9`)
**Branch:** `claude/beadle-pair-reading-rebuttal`
**Status:** PR open; golden moves, re-baselined to `baseline_40c774c`
**Next actor:** Bailiff (review, golden queue). Herald's voiced `rebut_reading_*` lines are in
(Herald's commit on this branch).

## What changed and why

Michael approved rebuttal variants (a) Demon death and (b) proven innocent, for pair readings
only (Dec 12, via Seneschal; BACKLOG item 4).

- When a public reading names exactly two people and one of them died to the Demon or is proven
  innocent (`Evil.proven_innocent`), the other one, if alive and not silenced, answers at the
  meeting: "X's reading says one of us is evil. It isn't me, and Y died to the Demon." Sure when
  its Confidence is above 0.6, otherwise the unsure form ("I don't understand it").
- Once per reading (key on teller, gift and night). Queued at the start of testimony and with
  the other owed rebuttals, so the named soul answers when its turn comes, or as a reaction when
  the teller speaks.
- Evil answers too, as its good cover would, and logs the lie. It doesn't answer a teammate's
  reading.
- Only a reading that points toward evil at both of the pair (its identity's "against" list holds
  both): a Seer's "no" and a Night Watch's list of passers-by name a pair without calling either
  evil, and get no answer (Codex on #986).
- Bookkeeping only: no new fact and no case-board card (Michael: rebuttal cards are
  record-keeping only). Groups of three or more get no answer.
- `sim/mind_meeting.gd` only, plus Herald's voice lines.

## Measured

- `test_pair_reading_rebuttal` (new, 10 checks, in the fast list) covers: no proof means no
  answer; a Demon death; queued once; the line; once per reading; cleared by an announced ward;
  a group of three; evil against a teammate; evil against a good teller; a "no" reading and a
  Night Watch's passers-by get no answer.
- Passing: test_pair_reading_rebuttal, test_lied_about_other, test_lied_about_me,
  test_meeting_flow, test_double_claim_response, test_dialogue_voices.
- Golden: two captures identical (`baseline_40c774c`, after Herald's lines and the Codex fix); all five
  seeds diverge from `baseline_6ea5186` where the first rebuttal is spoken, with the same hangings
  and outcomes (`docs/golden_baseline.md`).
- Not measured: how often this fires over many games, or whether it moves votes. In golden it
  fired in every seed by day 3.

## Proposed for the backlog

None.
