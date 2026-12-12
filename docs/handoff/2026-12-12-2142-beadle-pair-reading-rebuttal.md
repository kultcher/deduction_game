# Pair readings answered at the meeting (Beadle, Dec 12)

**Signed:** Claude-Beadle
**Base:** main `ee093ed`, with the docs-only #983 and #984 merged in (`5077bb9`)
**Branch:** `claude/beadle-pair-reading-rebuttal`
**Status:** PR open; golden moves, re-baselined to `baseline_3c6172b`
**Next actor:** Bailiff (review, golden queue); Herald adds the `rebut_reading_demon_death` and
`rebut_reading_cleared` keys (sure and `_unsure`) on this branch or after it merges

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
- Bookkeeping only: no new fact and no case-board card (Michael: rebuttal cards are
  record-keeping only). Groups of three or more get no answer.
- `sim/mind_meeting.gd` only. The wording is placeholder English until Herald's keys land; the
  fallback texts are plain forms of Herald's approved lines.

## Measured

- `test_pair_reading_rebuttal` (new, 10 checks, in the fast list) covers: no proof means no
  answer; a Demon death; queued once; the line; once per reading; cleared by an announced ward;
  a group of three; evil against a teammate; evil against a good teller.
- Passing: test_pair_reading_rebuttal, test_lied_about_other, test_lied_about_me,
  test_meeting_flow, test_double_claim_response, test_dialogue_voices.
- Golden: two captures identical; all five seeds diverge where the first rebuttal is spoken,
  with the same hangings and outcomes (`docs/golden_baseline.md`).
- Not measured: how often this fires over many games, or whether it moves votes. In golden it
  fired in every seed by day 3.

## Proposed for the backlog

None.
