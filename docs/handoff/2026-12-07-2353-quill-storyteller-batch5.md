# Storyteller batch 5: the rest of the gifts and the Burdens

**Agent:** Claude-Quill
**Base:** main at `98f73f8`
**Status:** PR open, waiting for CI and Codex. It re-baselines golden to `baseline_edac8bf`.
**Next actor:** Bailiff (review, golden queue, merge). It conflicts with #858 (batch 4) only in
DESIGN.md. Whichever merges second takes both paragraphs.

## What changed and why

Michael's go for batch 5 came through Seneschal on Dec 7, with an evil-lean rule for each item.
The good lean stays neutral for now. A broken reading is still never the truth. Leaning evil,
each broken gift gives Michael's reading at least the lean's share of the time. Otherwise
(neutral, or a good lean, since a broken gift is an evil ability) it gives that reading half
the time and the old reading the rest. With the Storyteller off, everything draws exactly as
before.

- **Chronicler** (`evil_reading`): three good souls who held no Burden, the town's most
  suspected first, so the "minion" among them is innocent. Michael's two audibles each take a
  seat: a trusted Demon (the town's less suspected half), and an evil soul bluffing a Burden.
- **Confessor:** inverted. An evil soul is always remembered as good, and a good soul always
  leaves no memory (as before). Neutral keeps the old rate: an evil soul with a claim is
  remembered as good 60% of the time.
- **Psychologist** (`weightiest`): two true statements, the weightiest. A gift reading outweighs
  a sighting, a sighting outweighs an alibi, and words pointing at an evil soul come first.
- **Executor:** the Gravedigger's mistaken reading (`mistaken_options`), but a charge the Demon
  killed never reads as evil (any Demon or Minion role). Its Marked role now leans as the
  Gravedigger's does: a Minion really in play.
- **Revenant** (`curse_target`): the curse takes the yes-voter the Demon would most like gone.
  That's its hunting priorities (`Evil.claim_threat` + `Evil.intel_threat`), called, not
  changed. A voter among the town's top three suspects is passed over.
- **Burdens, where dealt** (`StorytellerDeal.burden_holder_score`, `Storyteller.evil_pick`):
  setup choices, at the setup share.
  - **Unrequited:** the most crowded block, with an evil beloved.
  - **Ill-Omened:** a night walker first, then a gift with no readings.
  - **Delusional:** any gift whose readings matter (ongoing, first-night, the Martyr or the
    Warden), never the Veteran.
  - **Marked:** no rule, as Michael said.
  - When the options all score alike, there's no draw at all, so the Storyteller's stream runs
    on unchanged.
- **Marked:** the Confessor's check and the Martyr's declaration (whether the condemned counts
  as good) were still drawing the world's flat 50%. Both are now on the per-lean rates (0.80
  evil, 0.65 neutral, 0.50 good), with 50% when the Storyteller is off. I told Seneschal.
- **Tests:** new `tools/test_storyteller_batch5.gd` (30 checks), in the fast list after batch 3.

## Small calls made on Michael's behalf

- **Chronicler "favouring suspected":** the three most suspected by the town's ranking. The dead
  come after the living.
- **Chronicler audibles:** taken whenever they apply ("consider naming"), each replacing the
  least suspected pick.
- **Psychologist "high-impact":** the weighting above.
- **Executor:** any Demon or Minion role counts as "evil". A Marked registration on the Demon's
  victim follows the judge's Marked rule as before, since only the broken reading was named.
- **Revenant "strongly distrusted":** the town's top three suspects, as in batch 3.
- **Ill-Omened "draws suspicion":** a gift with no readings to vouch for its holder.
- **Delusional:** "keep it open to first-night roles, Martyrs and Wardens" is read as one tier
  with the ongoing gifts, not a lower one.
- **Martyr's Marked check:** moved onto the per-lean rates as a Marked check, which Michael didn't
  name. Easy to revert if he'd rather not.

No new constants. The tuning catalogue is unchanged.

## Measured

- `test_storyteller_batch5`: 30 checks pass.
- 27 related suites pass:
  - the burdens and Unrequited suites;
  - the Confessor and Martyr suites;
  - delusional reading, shared delusion, Marked role weight, own burden knowledge;
  - Revenant non-curse, execution aftermath, `test_roles_official`;
  - Storyteller batches 1–3 and 5, deal, lean and Steward Dec 7.
- Golden moves on two seeds; see `docs/golden_baseline.md`. Two captures were identical.

## Proposed for the backlog

None.
