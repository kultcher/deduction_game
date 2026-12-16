# The acting layer to main: attention, the squash and the lift by badge (Dec 16)

**Agent:** Claude-Lantern · **Base:** main `407f1331` (after #1052) · **Branch:** `claude/agency-acting-layer`
**Status:** golden-moving code PR, re-baselined (`baseline_ec12e14`) · **Next actor:** Seneschal's final
gate (passive 300 and bot 150, main against this branch), then Codex, Beadle's review of the vote side,
and Bailiff (golden-moving check and merge). Tell Vicar when it lands (DESIGN.md and CHANGELOG).

## What changed and why

Michael, Dec 15: "loosen the perfect solver math" (acting layer and attention); Dec 16: lift by badge,
nominations graded, no lift for an ungraded citation, and to main once Quill's scenario suite is done.
This ports the agency lead pair's mock (`mock/agency-act-attn`, `-votes`) into real code: the
constants are in `sim/tuning.gd` and nothing reads the environment.

- **Attention** (`Connections.attention`): an item of others' cards counts at 0.5 + 0.5 × e^(−days ×
  decay), decay 0.7 a day at Insight 0 down to 0.2 at Insight 1, days since its newest card was
  learned or brought up again. Own readings and the core count in full.
- **The squash** (`Connections.act_squash`): what an NPC acts on is its prior plus 0.7 of the judge's
  move in log-odds. Proved and settled people keep the judge's value. The judge's value comes back as
  `judge_posterior`.
- **The lift** (`Connections.lift_shares`): a stored case's cards count at their badge's share instead
  (weak 0.8, moderate 0.9, strong or damning 1.0; no badge, none), fading by the case fade a day. The
  badge is the Test juror's category: on a presentation the one the player saw, and on an NPC
  nomination the juror's grade of the nominator's claim from its cited cards (`game/case_lift.gd`).
  A citation with no graded case behind it only refreshes attention.
- **Reason attribution**: `drop_card_posterior` (the leave-one-out behind stated reasons) applies the
  same layer, so it compares like with like against the acting posterior. This is the one deliberate
  change from what was gated: the mock compared a squashed posterior against an unsquashed one.
- **Vote side** (Beadle's, carried here as constants): `VOTE_BASE_NEED` 0.52 → 0.45,
  `NOMINATION_BASE` 0.65 → 0.57, `NOMINATION_FLOOR` 0.40 → 0.32. The new
  `Meeting.SUSPECT_NAMING_FLOOR` = 0.40 (Michael, Dec 16) keeps the day-defence and agreement bars at
  their gated value; whether to lower it is Beadle's backlog item.
- **Hooks:** the presentation snapshot carries `lift_cat`, and `SharedLedger` copies it into the
  stored case. `WorkshopBridge.capture` grades each stored nomination. `jury_consequences` passes the
  listener's recency to the juror's refresh. `Game.new_case` clears the badge cache.
- `Connections.acting_layer` (on) gives the judge's value everywhere, for arithmetic tests.
- `test_beliefs`: the own-reading check compares against the value before the reading, not a fixed
  0.12, which the squashed value just missed (0.1197).
- Docs: `docs/belief_model.md` (new section), `docs/workshop_reasoning_status.md` (quick answer 2,
  the connections model, the acting layer, recency, change log), `docs/golden_baseline.md`.

## Small calls made on Michael's behalf

- The Workshop badge's neutral juror reads the acting value, as in every gated run. `judge_posterior`
  is there for anything that needs the exact deduction.
- Badges are cached per case and day. A presentation's key includes its case's content, so a case
  edited and presented again the same day is graded afresh. The cache is cleared at each new case.
- The day-1 fade of a lift reuses `CONNECTIONS_CASE_FADE` (0.5), as gated, with no new constant.
- No presenter trust on the lift: the badge already measures the case.

## What I measured, and on what

- **Fidelity:** with the reason-attribution change backed out and the defence and agreement bars at
  the new floor (as the mock had them), the branch captured identical at `--tol 0` to the gated mock
  (`mock/agency-act-attn-votes` with its env flags and #1053 merged in) on all five golden seeds.
- **Golden:** captured twice at `ec12e14`, identical. Every seed diverges from the first refresh. For
  each seed's outcome, see `docs/golden_baseline.md`.
- **Suites, run locally:** `test_beliefs`, `test_connections_cache`, `test_joint_reasons` and
  `test_codex_fixes` pass. CI's full run on the branch is in progress.
- **Gates:** the gated mock pair (passive 300, bot 50; in the ACT_LIFT report) holds momentum near
  baseline. The final gate on this branch is Seneschal's (passive 300, bot 150, with the agency
  probes); its results go in the PR.
- **Not measured here:** the 7-NPC town, and Quill's scenario suite (S1–S9), which comes in with its
  own commit.

Claude-Lantern
