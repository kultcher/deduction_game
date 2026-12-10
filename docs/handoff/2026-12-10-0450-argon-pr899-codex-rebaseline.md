# PR #899 Codex P2 fix & Linux golden re-baseline (after merging #902, #898, #900)

**Signed:** Argon
**Base:** `main` at `b8d7b44b`
**Status:** Re-baselined from CI run `48472497958` (`3e82111`); ready to verify final Linux `--tol 0` CI and merge `#899`.
**Next actor:** CI, then Bailiff / merge `#899`.

## What changed and why

1. **Merged the ready non-golden PRs to `main` first (per golden-queue rule):**
   - `#902` (`argon/release-readiness-1-3`) -> `077d0776`
   - `#898` (`claude/vagabond-room-strip`) -> `fde5e633`
   - `#900` (`claude/vagabond-secrets-cleanup`) -> `b8d7b44b`
2. **Merged `origin/main` into `claude/vagabond-seer-reveal` (`265d45b8`):** resolved `tools/test_dialogue_voices.gd` key count conflict (`334` + `4 chime` = `338` keys).
3. **Fixed unresolved Codex P2 on `#899` (`3e82111b`):**
   - `sim/mind_meeting.gd`: `_go_public` now also runs `_seer_late_doubt(w, n, lines, shared_this_turn)` on the ordinary `share_readings = true` testimony path, and `_seer_late_doubt` skips `e in just_shared` so newly told `"yes"` readings do not also trigger `seer_yes_doubt_late` on their telling turn.
   - `tools/test_seer_yes_aside.gd`: added ordinary `_public_disclosure` checks for a previously shared doubted `"yes"` (once-per-game) and for `just_shared` exclusion on the telling turn.
   - Replied on thread `PRRT_kwDOVLvC-87CGgAp`, resolved it, and re-ran `@codex review` (Codex approved `3e82111b` with 0 findings).
4. **Re-baselined golden capture from Linux CI run `48472497958` (`golden-linux`):**
   - Added `tools/golden/baseline_3e82111/`, removed `tools/golden/baseline_746342d/`, updated `BASELINE` in `.github/workflows/ci.yml` and `docs/golden_baseline.md`.

## Measured

- **Local targeted suites (on `3e82111b`, Windows):** `test_seer_yes_aside`, `test_dialogue_voices`, `test_meeting_flow`, `test_gift_doubt_good`, `test_pressed_again_podium` — 5/5 pass.
- **CI on `3e82111b` (run `48472497958`):** `Suites (1/4–4/4)` all pass. `Golden diff (Linux)` produced `golden-linux`.
- **Golden diff (`baseline_746342d` -> `baseline_3e82111`, Linux `--tol 0`):**
  - `54875` (221 records) and `98933` (275 records): identical.
  - `42` (7 NPCs): diverges day 2 (`Isolde` bluffing `seer` names scapegoat `Nisha` with `seer_yes_names`, shifting day 2 accusations); `Kiran` nominates `Merrin` (`demon`) on day 3 and `Merrin` hangs 3–2 (`good` wins day 3; was `Kiran` hanged day 3, continuing to day 4).
  - `692` (10 NPCs): diverges day 2 (`Fenwick` bluffing `seer` names `Merrin` with `seer_yes_names`); `Hollis` (`demon`) still hangs day 3 (5–3) and `good` wins day 3.
  - `900` (7 NPCs): diverges day 2 (`Constance` bluffing `seer` names `Greta` with `seer_yes_names`, drawing `Odette` and `Isolde`); `Greta` (`dowser`) now hangs day 2 (nominated by `Isolde`, 4–2; was day 3 by `Constance`), still running day 4.
