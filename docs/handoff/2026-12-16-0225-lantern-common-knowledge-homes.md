# Common knowledge: every mind holds the town's home and work cards (Claude-Lantern)

- **Base:** `main` at `fb20b592`. Branch `claude/common-knowledge-homes`.
- **Status:** PR open, golden-moving (re-baselined to `baseline_2d92814`). Golden-moving PRs merge one
  at a time; Beadle's Revenant PR is also queued, order to agree with Bailiff.
- **Next actor:** Bailiff (review, merge order).

## What changed and why

Michael decided on Dec 15 that NPCs know common knowledge from the start (BACKLOG section 6,
`[decided]`). Until now a mind held a home or work card only once a case or a tell brought it; the
judge already knew homes and workplaces from the view, but a reading or trace couldn't be paired
with the card that says who lives or works there.

- `game/workshop_bridge.gd`: `_town_profile` adds the town's home and work receipts
  (`GameBoard._home_cards`, source "town") to every mind's own receipts at capture, good minds and
  evil cover minds alike. The player's own view is unchanged.
- The cards are built from each person's current home and workplace (`GameBoard.town_profile_cards`,
  shared with the player's setup receipts), not copied from the setup receipts: a home moved after
  setup otherwise left a stale card the judge rejected, which blocked the whole solve
  (`test_meeting_flow` caught it in CI).
- `workshop/reasoner.gd`: the town cards are always in view and outside a bounded listener's card
  budget (`Reasoner.common_knowledge`), so twenty background cards never push a reading or sighting
  out of attention.
- Two existing tests counted a mind's facts and now count the town cards too
  (`test_workshop_public_evidence`); `test_execution_aftermath`'s exact-parity check is now net of
  each target's acting suspicion, which the shared solve's execution priority moved by 0.005.
- Tests that count, index or list a mind's facts, owners, view cards or attended cards now leave the
  town cards out (helpers `_without_town` / `Reasoner.common_knowledge`): `test_mechanics_relays`,
  `test_workshop_live_cognition`, `test_workshop_ownership`, `test_workshop_reading_identity`,
  `test_presentation_contracts`, `test_workshop_presentation`, `test_workshop_provenance`. With the town
  cards excluded each passes unchanged, so relays, ownership and provenance behave as before.
- **One real behaviour change, in a fixture:** `test_workshop_regressions`' hub voice check (seed 2502)
  puts a farthing at "the Bakery or the Tavern" against a Bakery worker, and the deal's Merrin works at
  the Tavern. Knowing that from the start, the listener now has two candidates for the trace, the hub's
  stage-1 gate drops to zero and the reply becomes the thin-association pushback. That is what common
  knowledge implies, so the fixture (which already hand-sets workplaces) now gives nobody else a job
  at either place; the check is still "a grounded hub lands". In play: a location trace weighs less
  against a suspect when someone else is known to work at one of its places.
- Bonds and haunts are not included. Bonds wait on Michael (who knows which relationships);
  haunts are local knowledge.
- `tools/test_common_knowledge_homes.gd` (fast list): every mind holds both cards for every
  townsperson and its belief view reads them as home and work context; the player's view gains
  none. Fails 6 of 7 without the change.
- `docs/workshop_reasoning_status.md` updated (section 2, change log).

## What I measured, and on what

- **Golden (5 seeds, every refresh paired):** suspicion identical for every listener and target in
  every refresh; every reply, nomination, vote, hanging and winner identical. Only stored facts differ.
  Captured twice, identical at `--tol 0`. (The first capture, before the budget exemption, also changed
  one Hollis line on 98933; that's gone.)
- **Before building, on the mock branch (`MOCK_PROFILE_HELD`), against flags off:** 300 passive
  seeds from 100000 (run 49678941723): good wins 34.3% → 34.3%, no-hang meetings 45.8% → 45.8%,
  nominations 2.27 → 2.27, unanimous 8.9% → 8.9%, wrongful hangings 1.32 → 1.32. 50 bot seeds (run
  49678959694): every momentum gate within about a point, reach unchanged.
- **The agency probe (run 49672976567):** when a case brought home or work context to a trace the
  listener already held, the trace's push rose by a mean of +0.02 log-odds. So common knowledge costs
  the player almost nothing on trace cases.
- Suites run locally: `test_common_knowledge_homes`, `test_workshop_profile_receipts`,
  `test_workshop_profile_traces`, `test_judge_for_profile`, `test_home_refusals`,
  `test_execution_aftermath`, `test_meeting_flow`, `test_workshop_public_evidence`, plus the seven
  above and `test_workshop_regressions`, `test_beliefs`, `test_mechanics_defences`,
  `test_workshop_reading_challenges`, `test_shared_model`: all pass.

## Small calls made on Michael's behalf

- Home and work only, and for evil cover minds as well as good minds (it's common knowledge).
- The cards enter as each mind's own held receipts, the same route a mind's own readings take.
- Town home and work cards sit outside the attention budget for every case, including a player's case
  that brings one.
