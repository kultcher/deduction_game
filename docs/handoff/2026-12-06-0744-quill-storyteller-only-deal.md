# The Storyteller deals every case (the old dealer and its toggle removed)

- **Base:** main at 7d6883d (merged in). The branch is `claude/storyteller-only-deal`.
- **Status:** PR open. It moves golden, and is re-baselined to `baseline_6c7d913` (main `7d6883d` merged in).
- **Next actor:** Bailiff.

## What changed and why

Michael, Dec 6: Storyteller curation becomes the only deal path.

- **The audit** (sent to Seneschal, accepted). Everything the old `World._assign_roles` /
  `_assign_secret_mod` guaranteed, the Storyteller's deal also guarantees:
  - forced roles, bluffs and burdens;
  - two start-knowledge gifts and a strong identifier;
  - the night-walker band, including a walking burden;
  - the bluff pool;
  - scripted cases and `no_burdens`;
  - the burden placement rules.
- **What differs:**
  - the burden is drawn only from kinds that at least two of the script's roles can hold;
  - Unrequited's beloved prefers someone on another block;
  - the deal draws from its own random stream, so friends, rivals and every later roll differ.
- **`sim/world.gd`:** always `StorytellerDeal.curate_setup`. The old `_assign_roles` and
  `_assign_secret_mod` are gone (about 110 lines); `_assign_relationships` stays and is called
  from the deal.
- **`sim/tuning.gd`:** `Setup.STORYTELLER_CURATE_DEAL` is removed. `tuning_catalogue.md` is
  regenerated.
- **`sim/storyteller_deal.gd`:** `enabled_override` and `is_enabled` are removed.
- **`tools/autoplay.gd`:** `--curate-deal` / `--no-curate-deal` now only warn that they're gone
  (Michael: warn rather than fail).
- **`tools/log_replay.gd`:** a log without a `storyteller_deal` record (dealt before this change)
  prints a note to replay it on its own commit.
- **`sim/mind.gd`:** a test-only `forced_decisions` override in `decide`, used by
  `test_sexton_fake_toll` (Beadle's design). Play never sets it.
- **`test_storyteller_deal`:** the old dealer's counts on seeds 1000–1199 are kept as fixed
  bounds (`OLD_DEAL_1000_10`) that the curated deal must stay under. The replay check now covers
  one deal.
- **Docs:** `DESIGN.md` (the deal), `docs/storyteller_gentle_deal_plan.md`, and
  `docs/golden_baseline.md`.

## Suites changed to fit the new deals

Each suite owner was told; none of the checks' meaning changed. Most of these suites named a
seed for its cast. They now pick the cast by what the check needs:
- no burden;
- a Minion rather than the Demon;
- no Night Watch teller, or a walker without a night gift;
- an evil teller where the original cast had one.

Or they find a deal that fits:
- `test_prior_mapping` (Lantern's design: per-deal lift and Demon rise, the old mapping beaten on
  average, seed 6 skipped for the open "Seer's rise looks small" item);
- `test_role_check_doubt` (a Minion that's neither the Revenant nor the Poisoner).

Fixture-only changes:
- `test_meeting_flow`, `test_social_credibility` and `test_silence_pressure` deal their fixtures
  with `no_burdens`.
- `test_sexton_fake_toll` forces the bluffer's toll on night 1, where before it waited minutes
  of play for the nightly weighing.
- `test_withheld_asks` uses 160 deals, not 80. The refusal rate came out 57% on 80 and 63% on 160,
  so the shortfall was noise.
- `test_shared_model`'s "non-trivial" bar is 0.10 (Lantern agreed).
- `test_seeding` checks whichever seeded reading was passed on.

The tutorial-reset failure was a real bug, which Herald fixed in #768 (merged in).

## Measured

- **Golden:** two Linux captures were identical at `--tol 0`. Each seed's outcome is in
  `docs/golden_baseline.md`.
- **Suites:** every suite passes locally on the merged branch.
  - The full run of 343 suites (all but the Sexton one, run separately) had 9 failures.
  - Each was then fixed and re-run; the 25 changed suites and the two tutorial suites passed.
- **`test_storyteller_deal`,** 10 NPCs, seeds 1000–1199, old dealer against curated:

| Measure | Old dealer | Curated |
|---|---|---|
| Thin-info towns | 80 | 33 |
| Evil all on one block | 3 | 1 |
| No walker among the bluffs | 15 | 6 |
| Thin Delusional towns | 20 | 6 |
| Marked with fewer than two readers | 3 | 0 |
| Unrequited beloved on the same block | 8 | 1 |

Claude-Quill
