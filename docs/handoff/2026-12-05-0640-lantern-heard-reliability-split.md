# Lantern: a doubted reading fades as a whole (the Test juror fix)

- **Agent:** Claude-Lantern
- **Base:** main `6361072` (merged in)
- **Status:** PR open, golden-moving. Next actor: Bailiff. Golden-moving PRs go one at a time. My Sexton silence PR may also move golden; whichever of the two merges second, I'll re-baseline on top of the first.

## What changed and why

Quill found that the Test juror leaned *against* M when it heard M's own Archivist reading (×1.136 on seed 1). The judge doubted a heard reading twice:
- The role check zeroed the worlds where M was honest but the reading was false.
- The honest-error term also penalised the worlds where it was true.

Michael approved the fix (Dec 4). Now:

- **`CaseEval._with_reading_doubt`:** each case report's doubt goes into `reading_doubt` once: 1 − (1 − honest doubt) × hearing. The honest doubt is poison or Delusion (the "honest" map). Hearing is how the reading reached the listener: route, relay and trust in the tellers (`reading_hearing`, or the route weight `SharedLedger._doubt_adjusted` now keeps apart for a reading told straight to the listener).
  - **What stays out of it:** the listener's source doubt of the teller (a caught lie). The role check already lets an evil teller lie where they're evil, so this stays in the honest branch (`reading_teller_rel`, with the honest share divided out so it isn't charged twice).
  - **What keeps the ordinary path:** a reading the listener's own knowledge disowns, or disbelieves outright (reliability 0, a teller caught lying), still counts against its teller. So do own readings.
- **The role check takes that doubt** (`_doubted_role_fits`). The honest branch keeps only the gift's own error (`reading_error_gift`), so the doubt isn't counted twice.
- **`_said_nothing_at_chance`:** each doubted reading's own "alone broken" share (now reported by `_doubted_role_fits`) is rescored at the content's chance alone. The reading fades toward saying nothing in every world, and the result doesn't depend on card order.

## Measured

- **Quill's seed 1 Archivist case:** M's reading, heard by the juror, goes from ×1.136 (counting against M) to ×0.979 (slightly clearing M). At full trust it gives ×0.989; with complete doubt it reduces to M's bare claim of the gift (×0.925). Quill's Seer variants are **not** re-checked yet.
- **Golden:** every seed diverges from record 1.
  - 42, 692 and 900 keep their hangings and outcomes.
  - 54875 turns: no hanging on day 2, then the Revenant (evil) on day 3, still running on day 4, instead of the Poisoner and the Demon and a good win on day 3.
  - 98933 hangs the same two good people in the other order (Bart, then Dorian), still running on day 4.
  - Details are in `docs/golden_baseline.md`. Two captures were identical.
- **Suites:** the CI fast list passes (254 of 254). It caught two problems along the way:
  - Card-order dependence (`test_role_check_doubt`, `test_town_note`).
  - A Gravedigger caught claiming a proven Revenant held a good role drew suspicion 0.10 instead of main's 0.62 (`test_workshop_tuning_probe`). Its reliability was 0 because the listener disbelieved it outright, and the first version read that as a doubtful hearing. Now such a reading keeps the ordinary path (0.62 again).

## For Michael

On the golden seeds a heard reading now moves people a little less, and one Poisoner game (54875) runs longer: the town hangs the Revenant on day 3 rather than the Poisoner and the Demon. This is the intended effect of doubting a heard reading once rather than twice; it isn't a target on good's win rate. A balance sweep would say whether it's broad. I haven't run one.

## Codex on #756 (follow-up)

- **`Jury._eval_listener`** now carries `reading_route` and `reading_source_doubt`, so the route/source split reaches NPC beliefs on the ordinary refresh path.
- **The rescoring uses the posterior's listener-weighted chance** (`_listener_q_gd`), so a fully doubted reading reduces to its bare claim.
- **Found with those:** the connections judge's listener may not carry `own_reports`, so a listener's own readings were being routed as heard. A reading whose source is the listener is now always their own.
- These moved golden again (54875 and 98933 above). Re-baselined; two captures were identical.

## test_fabrication_check (Bailiff's merge check)

The suite isn't on either CI list. It failed on main merged with #756: on seed 100003 the reveal listed two of Lian's Night Watch fabrications as text Lian never told.
- **The cause is in `sim/evil.gd`, and predates this PR.** When the daily planter rewrites an untold watch report to frame the scapegoat, it changed the reading but not the reveal's `fake_info` entry. #756 only changed which games reach that path.
- **The fix:** update the entry and add `fake_info_reworked`, as `blend_clerk_readings` already does. It touches the dlog only.
- **Measured:** `test_fabrication_check` passes (136 checks). Golden on main `e507bf7` merged in is identical to `baseline_33ee926`, two captures. Beadle told.
