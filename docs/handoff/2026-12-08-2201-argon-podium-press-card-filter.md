# 2026-12-08-2201 — Argon — Podium press-card Night Watch routing and category filtering (`argon/podium-press-card-filter`)

**Base:** `9ed08759` (`origin/main`), branch `argon/podium-press-card-filter`  
**Status:** Ready for review (belief CI lane; zero golden drift vs `baseline_1861169`)  
**Next actor:** CI/Codex -> Beadle & Quill (`sim/mind_podium.gd`, `tools/test_meeting_m2b.gd`) -> Herald (`ui/main_pickers.gd`) -> Bailiff (merge)  
**Overlapping files:** None (standalone vs `#888` and `#890`).

## What changed and why

- **Route Night Watch `info` cards to night-account press (`sim/mind_podium.gd`):**
  - Added `_is_nightwatch_sighting(d, card)` matching `kind == "info"`, `role == "nightwatch"`, `source != d.id`, and `d.id in data.seen`.
  - Updated `press_card()` so Night Watch reports route to `press_night()` (just like `sighting` cards and 1-on-1 confrontation in `game/game_conversation.gd:38`), including evil Unrequited cover and `night_route_rebuttal` using `data.block` and `info:<source>:<nd>:nightwatch` scope, instead of falling through to `press_readings()` (`"I've told the town everything my gift has shown me."` on an already-claimed nominee).
- **Filter `Press them with a card…` to set response categories (`sim/mind_podium.gd`, `ui/main_pickers.gd`):**
  - Added `MindPodium.card_category(w, d, card)` returning `"claim"` (rival public claim to `d.claimed_role`), `"night"` (`sighting`/`secret`/`vigil` at `C.NIGHT` with `source != d.id`, or `_is_nightwatch_sighting`), `"gift"` (reading naming `d`, pairing `d`, or naming `d`'s `home_block` when `options(w, d).gift != ""`), or `""` (drops `alibi`, `trace`, self-sourced cards, already-disclosed readings on a claimed nominee with no remaining gift/readings press, tavern gossip, non-pressable, and non-workshop-usable cards).
  - Simplified `MindPodium.card_fits()` to `card_category(w, d, card) != ""`.
  - In `ui/main_pickers.gd:press_menu()`, disabled `"Press them with a card…"` with tooltip `"No cards on the board give %s something specific to answer."` when `m.g.board.any(fits)` is false.
- **Tests (`tools/test_meeting_m2b.gd`):**
  - Expanded `_test_cards()` to cover Night Watch `info` routing (`mode == "night"`, even when `options(w, d).gift == ""`), filtering out `info` readings once `gift == ""`, rejecting `alibi`/own-`claim`/empty Night Watch cards, and keeping rival `claim` cards (`"claim"`).

## Measured

- **C# build (`wt-podium-press`):** `dotnet build Demonologist.csproj -c Debug --nologo -v q` — `0 Error(s)`.
- **Suites (`run_gd_tests.py`, Windows):** `7/7 suites passed; failures: none`
  - `test_meeting_m2b` (`46.5s`), `test_pressed_again_podium` (`47.2s`), `test_night_sighting_rebuttal` (`59.9s`), `test_burden_unrequited` (`7.9s`), `test_main_view_ui` (`9.2s`), `test_meeting_flow` (`28.2s`), `test_beliefs` (`5.1s`).
- **Golden captures (`tools/golden_capture.gd`, Windows):** Two parallel captures matched identically at `--tol 0 --ignore engine` across all 5 seeds (`42`, `900`, `54875`, `692`, `98933`).
- **Golden diff vs `tools/golden/baseline_1861169` (`--tol 1e-12 --ignore engine`):** All 5 seeds matched within `1e-12` (zero drift; `BASELINE` untouched).

Signed: Argon
