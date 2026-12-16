# Tutorial Start flow (Agnes end-of-talk request, click enforcement, Hollis tavern haunt)

- **Agent:** Argon
- **Base:** `b02d0627` (`origin/main`), branch `argon/tutorial-start`
- **Status:** PR open; local tutorial, vigil, and gossip suites green; zero golden drift
- **Overlapping files / merge order:** Touches non-overlapping lines in `ui/tutorial.gd`, `ui/tutorial_text.gd`, `docs/tutorial_steps.md`, and `tools/test_tutorial_walkthrough.gd` also touched by open PR #870 (`argon/tutorial-structural`). **Merge PR #870 first.**
- **Next actor:** CI / Codex, Beadle (review — `sim/` & `game/` scripted lookout & tavern haunt), Herald (review — tutorial steps & UI), then Bailiff (merge)

## What changed and why

Addresses the five non-`"""` **Start** items from Michael's tutorial fixes list (leaving wording items for Michael's pass):

1. **Remove highlight box in Agnes's conversation (`ui/tutorial_steps.gd`):**
   - Dropped `"spotlight": "conversation"` on Agnes's Day 1 talk steps.

2. **Move Agnes's lookout request to the end of her conversation (`sim/tutorial_case.gd`, `sim/vigil_suspect.gd`, `game/game_conversation.gd`, `ui/main_actions.gd`):**
   - Added optional `"when": "end"` to scripted `lookouts` (`VigilSuspect.scripted_suspect()` / `VigilSuspect.ask(w, n, timing = "start")`).
   - When `questions_left <= 0` in `GameConversation._talk_command()`, fires `_maybe_lookout_ask(g, n, "end")` before closing; if active, holds the conversation open until answered (`yes` / `no`), then closes into the afternoon. Omitted `"0 questions left"` from the prompt on end-of-talk requests.
   - In `MainActions.talk()`, when `not pending_request.is_empty() and questions_left <= 0`, hides Ask/Offer/Present/Leave buttons and the `"Anything else you do counts as no."` hint so only the request's agree/decline buttons appear.

3. **Enforce Agnes's clicks & block leaving early (`ui/tutorial.gd`, `ui/main_pickers.gd`, `ui/tutorial_steps.gd`, `ui/tutorial_text.gd`, `docs/tutorial_steps.md`):**
   - `Tutorial.refuse()` now checks step `forbid` before `ALWAYS_COMMANDS` so forced tutorial beats can explicitly block `bye`/`leave`/`done`/`decline`/`no`.
   - Added `Tutorial.decorate_popup(root)` (called from `Pickers.show`) using step `popup_buttons`, and `until.pending_request` matching in `Tutorial._done()`.
   - Split Day 1's Agnes talk into:
     - `d1_talk`: requires asking about her gift first (`ask gift`, greying out `"…if they are the <Role>"` guesses in the `ask_gift` popup and forbidding `bye`/`leave`/`done`).
     - `d1_talk_rest`: allows spending Questions 2 and 3 freely while greying out `Leave` and `Offer` (and forbidding `bye`/`leave`/`done`/`offer`/`promise`) until `pending_request == "lookout"`.

4. **Enforce agreement with Agnes's promise (`ui/tutorial_steps.gd`, `ui/tutorial_text.gd`):**
   - Added `d1_promise` (triggered at `pending_request == "lookout"`): allows only `yes`/`y`/`accept`/`promise`/`agree`, forbids `no`/`n`/`refuse`/`decline`/`bye`/`leave`/`done`, and leaves only `"Watch Hollis tonight"` enabled (`Not tonight` disabled with tooltip) until `C.AFTERNOON`.

5. **Tavern gossip guarantees Hollis's tavern haunt (`sim/scripted_case.gd`, `sim/world.gd`, `sim/tutorial_case.gd`, `sim/social_tavern.gd`):**
   - Added optional `"haunts"` (`ScriptedCase.apply_haunts(w)`) and `"tavern_haunts"` (`ScriptedCase.tavern_haunts(w)`) for scripted cases.
   - `sim/tutorial_case.gd` guarantees `"tavern"` in Hollis's haunts and injects Hollis's tavern haunt into Day 1 evening gossip (`SocialTavern.tavern_evening_gossip`, deduped against drawn items), adding `"tavern"` to `g.known_haunts["hollis"]` so finding him there on Day 2 afternoon connects cleanly.

## Measured

Ran after the final edit on `argon/tutorial-start`:

- **Suites (`python tools/run_gd_tests.py`):** **8/8 passed; failures: none**
  - `test_tutorial_case`: PASS (7.1s)
  - `test_tutorial_walkthrough`: PASS (21.7s, 48 checks, 0 failures)
  - `test_tutorial_controller`: PASS (9.2s)
  - `test_tutorial_kit`: PASS (8.6s)
  - `test_vigil_suspect`: PASS (29.3s, 62 checks, 0 failures)
  - `test_npc_interactions`: PASS (23.1s)
  - `test_buildings_tavern_town_hall`: PASS (15.3s)
  - `test_gossip_tiers`: PASS (5.2s)
- **Golden verification (`tools/golden_capture.gd` + `tools/golden_diff.py --ignore engine`):**
  - Determinism (Capture A vs Capture B at `--tol 0`): `seed_42_7`, `seed_54875_10`, `seed_692_10`, `seed_900_7`, `seed_98933_10` — **all 5 identical**.
  - Drift check (Capture A vs `tools/golden/baseline_edac8bf` at `--tol 1e-12`): `seed_42_7` identical (195 records); `seed_54875_10` (221), `seed_692_10` (282), `seed_900_7` (218), `seed_98933_10` (277) match within `1e-12` (Windows float rounding only; baseline untouched — zero drift).

— Argon
