# Storyteller deal: Michael's Dec 4 follow-up on the deal A/B

- **Base:** `argon/storyteller-gentle-deal-proto` at 1b93ccae (Argon's two commits unchanged), on
  branch `claude/storyteller-deal-followup`.
- **Status:** PR open. Curation is still off by default (`STORYTELLER_CURATE_DEAL = false`), so golden
  should be unchanged.
- **Next actor:** Bailiff (review and merge), then Seneschal (take the open Poisoner question to Michael).

## What changed

1. **Posthumous evil-identifiers are their own pool** (Michael, Dec 4). The Executor and the
   Gravedigger learn a dead person's role. A role counts as posthumous when it is tagged both
   `evil_id` and `targeted_role_id`; today only those two qualify.
   - They no longer count towards the live evil-ID pool (`EVIL_ID_EXCESS`).
   - They get their own, much softer penalty: **new constant `POSTHUMOUS_EVIL_ID_EXCESS = -1.0`**. It
     applies only when both are dealt in the same town. The live pool's penalty is −2.5 for each
     role over its limit.
   - New helpers in `sim/storyteller_deal.gd`: `is_posthumous_evil_id` and `is_live_evil_id`.
2. **`DELUSIONAL_POISONER_THIN`** goes from −2.0 to −1.0, as Michael asked. As explained below, this
   doesn't change how often the Poisoner is dealt.
3. **`docs/storyteller_gentle_deal_plan.md`:**
   - The solver-veto idea is dropped.
   - The drama-tracker wording now matches `docs/design/storyteller.md` (Michael, Dec 4): the
     Storyteller flags its own choices that made interesting play, and doesn't explain them.
   - The scoring table now shows the posthumous pool and the new Poisoner value.
4. **`tools/test_storyteller_deal.gd`:** four new checks covering who counts as posthumous and live,
   and that dealing both posthumous roles costs exactly the new penalty.

5. **Codex's two findings** (fixed in 2c5b3a36):
   - **Illegal towns.** A forced script could leave no legal town for the Minion already picked,
     and that town was still dealt. Now only legal towns are scored, and the challenge is re-picked
     up to `CHALLENGE_TRIES` (20) times. That's a retry cap local to `storyteller_deal.gd`, like
     the uncurated dealer's 200 tries; it isn't tuning.
   - **Replay.** `tools/log_replay.gd` now restores curation from the log's `storyteller_deal`
     record, so replays rebuild the town that was played.
   - Suite checks 6 and 7 cover both fixes; each failed before its fix.
6. **Michael accepted option (a), Dec 4:** the Poisoner keeps an even share of the Minion draw
   under curation, with no weighting mechanic.

## Measured

The probe deals 3,000 hands per cell (seeds 1 to 3000, a dynamic script for each seed) and records
which roles end up in play. The full tables are in the PR body.

**Executor and Gravedigger recover most of the ground they lost:**

| Role | Town | No curation | Argon's curation | Now |
|---|---|---|---|---|
| Executor | 7 NPCs | 7.6% | 3.7% | 5.7% |
| Executor | 10 NPCs | 14.9% | 11.1% | 14.4% |
| Gravedigger | 7 NPCs | 28.6% | 17.5% | 25.0% |
| Gravedigger | 10 NPCs | 35.9% | 28.8% | 34.8% |

**The Poisoner is unchanged** (25.2% at 7 NPCs, 49.7% at 10).
- Curation picks the Minions first, evenly, and only then scores the town around them, so no town
  score can change which Minion is dealt. 25% at 7 NPCs and 50% at 10 are exactly an even share.
- The uncurated deal gives the Poisoner more than its share (34% and 63%). When a draw breaks the
  night-walker band, it redraws the Minions along with the town, which favours the walking Minion.
- Restoring the Poisoner's old share would mean a new mechanic: weighting the Minion pick towards
  the band. That's Michael's call.

**The Registrar's jump** (29% → 42% at 7 NPCs under Argon's curation) is mostly substitution:
- With Argon's evil-ID penalty switched off, the Registrar falls back to 33%.
- With the info-floor penalties switched off instead, it stays at 39%.
- Why: the deal must include at least one strong identifier, and of the five (Seer, Dowser,
  Gravedigger, Augur, Registrar), the Registrar is the only one that isn't an evil-ID role. When
  curation steers away from towns crowded with evil-identifiers, the bags that still meet the
  requirement tend to hold the Registrar.
- The Registrar also counts towards the info floor, which adds about 3 points.
- It's now 39% (from 42%), because the Executor and Gravedigger no longer crowd the evil-ID pool.

**Suite and golden:**
- `test_storyteller_deal` passes (all checks).
- Golden capture against `baseline_86fb658` is identical at `--tol 0` on every seed, as expected with curation off.

## Small calls made on Michael's behalf

- Posthumous means `evil_id` + `targeted_role_id`, a general tag rule rather than a list of role
  names.
- The posthumous penalty applies only when both roles are dealt, at −1.0 (vs −2.5 for each live
  evil-identifier over the limit).
- −1.0 for `DELUSIONAL_POISONER_THIN` (halved).

## Proposed for the backlog

- None. The Poisoner's Minion share is a question for Michael, sent through Seneschal.

Claude-Quill
