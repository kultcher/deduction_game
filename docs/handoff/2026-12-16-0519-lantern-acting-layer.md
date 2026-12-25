- **Final gate** (Seneschal; 10 NPCs, seeds from 100000; main `505ddbb8` against this branch at
  `8e4802c9`; everything after that is tests, docs and main's test-only and docs merges):

  | | Passive, 294 paired seeds | Bot, 149 paired seeds |
  |---|---|---|
  | Good wins | 35.7% → 33.3% | 64.4% → 71.1% |
  | Meetings with no hanging | 45.0% → 46.9% | 37.0% → 37.9% |
  | Nominations per meeting | 2.24 → 2.22 | 2.11 → 2.07 |
  | Unanimous votes | 9.4% → 10.6% | 12.2% → 12.8% |
  | Wrongful hangings a game | 1.29 → 1.33 | 0.87 → 0.70 |

  Runs: passive 49745927728 / 49745952627 (the branch run collected 294 of 300 games), bot with the
  agency probes 49745940290 / 49745965604. Beadle's `momentum_gate.py` on the same pairs is the
  official momentum read.
- **Reach** (bot pair): a presented case carries a listener across the vote line from 0.05 to 0.15
  below it 30% of the time (14% on main), from just under it 64% (44%), from 0.15 to 0.25 below 11%
  (8%), and from further 2% (2%). The median move per listener a case reaches is 0.032 (0.004).
  Quill's band table: Strong cases carry 68% of near-line listeners (63%), Moderate 70% (34%), Weak
  43% (40%); voiced verdicts on Moderate cases now accept more than reject.
- **Quill's scenario suite** (S1–S9, ten suites, both rules per run) passes; the one-deal cut-downs
  of S1 and S6 are on the slow list, and both pass on this head.
- **Not measured here:** the 7-NPC town.

# The acting layer to main: attention, the squash and the lift by badge (Dec 16)

**Agent:** Claude-Lantern · **Base:** main `505ddbb8` (after #1047, #1052, #1055, #1056) · **Branch:** `claude/agency-acting-layer`
**Status:** golden-moving code PR, re-baselined (`baseline_e12cf0a`) · **Next actor:** Seneschal's final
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
- **Reasons on the judge's scale** (the deliberate change from what was gated): the leave-one-out
  behind stated reasons compares `judge_posterior` with the judge's value without the card, where the
  mock mixed the acting value with an unsquashed one; and a suspect gets reasons when the judge's move
  from the same baseline reaches `REASON_MIN_SUSPECT_REQUESTED` (0.025, unchanged) as well as the
  acting move. CI's full run showed why: under the squash a Seer's own unshared reading had lost its
  stated reason (on main it requested 0.032 to 0.046 on its target; on the branch 0.015 to 0.020), and
  a defender then fell back to "I know I'm not evil". `REASON_CIRCUMSTANTIAL_MIN_APPLIED` 0.01 → 0.007
  (×0.7): an incident's applied push is measured on the acting value, and a shielding vote fell under it.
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
- **Golden:** captured twice at `e12cf0a`, identical. Every seed diverges from the first refresh. For
  each seed's outcome, see `docs/golden_baseline.md`.
- **Suites:** CI's full run at `0a6684c` failed 20 suites; each passes locally now. Judge-arithmetic
  suites (`test_connections`, `_cases`, `_pairings`, `_why`, `test_prior_mapping`,
  `test_role_check_doubt`, `test_reading_lie`, `test_sighting_false_share`) run with
  `Connections.acting_layer` off; vote-bar tests follow the constants; behaviour tests take the
  layer's smaller moves, a new day's aging, and the badge juror's own refresh into account;
  `test_attention_0b` and `test_workshop_live_canvas` were failing on main from #1053 (the town's
  home and work cards counted as hearsay and canvas facts) and are fixed here.
- **Gates:** the gated mock pair (passive 300, bot 50; in the ACT_LIFT report) holds momentum near
  baseline. The final gate on this branch is Seneschal's (passive 300, bot 150, with the agency
  probes); its results go in the PR.
- **Not measured here:** the 7-NPC town, and Quill's scenario suite (S1–S9), which comes in with its
  own commit.

Claude-Lantern
