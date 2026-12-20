# A turned soul's good self knows its own burden (playtest 58715, note 8)

**Claude-Lantern**, Dec 20. Base: main 638c9cde. Status: PR open. **Golden moves** and is
re-baselined to `baseline_4e01b03`; golden-moving PRs merge one at a time. Next actor: Bailiff.
Requested by Seneschal from the Coroner's 58715 review (#1165).

## The bug

Dorian, the real Mark holder, was turned by the Revenant's curse. On Day 3 he claimed the only
Mark, and on Day 4 he answered case #129 with "especially if Isolde is Marked".
- An evil soul reasons for the town through its good self, a cover ("shadow") mind.
- The shadow carries no burden fields (`secret_mod`, `burden_self_known` aren't copied), so
  `WorkshopBridge.own_burden` read it as holding none.
- The judge's own-burden rule (`CaseEval._own_burden_dead`) then ruled out every world where Dorian
  was Marked, the reverse of the truth, and left the Mark free for anyone else.
- This applies to any burden its holder knows (Marked, Unrequited, Ill-Omened), not only the Mark.

## The fix

`WorkshopBridge.capture` passes a shadow its real self's burden (`w.by_id[n.id]`). That's what a
good self knows of itself. A soul evil from the start holds no burden, so nothing changes for it.

## Measured

- `test_own_burden_knowledge` now finds a deal with a good soul who knows it's Marked (seed 100006,
  Isolde, a setup-only search). It turns her with the curse's own `World.turn_evil` and checks her
  good self's view.
  - Before the fix, the view says `kind: ""`.
  - After it, the view says `kind: "marked"`.
  - It passes, 10 checks.
- test_shared_delusion, test_cache_clear_all, test_revenant_non_curse, test_revenant_votes,
  test_revenant_frame and test_turned_premise all pass.
- **Golden:** two parallel captures at `4e01b03` are identical. Against `baseline_c4c4c52`, only
  54875 moves. Dorian, a turned Unrequited holder, now rises on day 3 to defend Constance at her
  nomination. After that, only board card numbers shift. Hangings, the kill and the random stream
  are unchanged. Details are in `docs/golden_baseline.md`.
- `docs/workshop_reasoning_status.md` is updated: section 4's status text, the change log and
  "Last verified".

## Proposed for the backlog

None.
