# 2026-12-04, Claude-Lantern: the game-knowledge rates, items 1–6 and 1b (`claude/game-knowledge-rates`)

- **Base:** main `7707664`. **Status:** PR open; it moves golden, re-baselined to `baseline_1b3e149`. **Next actor:** Bailiff.
- **What:** Michael's Nov 30 rule, "NPCs don't know how the game is played", applied to the judge. I built it myself as Argon is away. Each item is its own commit, as in my Nov 30 brief.
  1. **An own "home" at human rates:** anyone at home says "home", an evil person out says it too, and a good person out, told on by another, rarely would. Before, the rates were 0.9 / 0.7 / 0.3. A refusal's evil 0.7 becomes 1.0 too.
  1b. **An own "home" counts only on a contested night:** `LiveActivity.contested_alibis` drops it from the movement factor when nothing else that night could place anyone out.
  2. and 4. **Comments only:** `GOOD_OWN_ALIBI_OUT` and `BURDEN_BLUFF_REACTIVE` are now worded as a person's guesses.
  3. **The Hexer and Breathstealer:** read from people's ordinary whereabouts, with no assumed hunt. `HEX_SEEK_SHARE` and `BREATH_HUNT_REACH` are removed, and `HEX_OWN_WORK_WEIGHT` is kept and re-commented.
  5. **A minion's night-walk rate from the public script:** w/M + (1 − w/M) × the ordinary rate. It reaches the kernel as a leading `(-3, thousandths)` pair in the demon-event list, and `script_minions` joins the cache keys.
  6. **A broken Monitor's word:** neutral.
- **Measured:** all of these pass: `test_own_alibi_lies`, `test_caught_lying`, `test_caught_lie_softening`, `test_caught_out_ladder`, `test_press_caught_out`, `test_refusal_answer`, `test_refusal_juror`, `test_relayed_alibi`, `test_workshop_refusals`, `test_workshop_live_activity`, `test_movement_cache_order`, `test_walker_self_conviction`, `test_nightwatch_whole_list`, `test_workshop_regressions`, `test_workshop_vote_and_alibi`, `test_day_presence`, `test_monitor_rework`, `test_demon_types` and `test_demon_declaration`. Golden was captured after each golden-moving item; see `docs/golden_baseline.md`.
- **Tests updated to the new rules:**
  - `test_day_presence`: the hunt and seek-share checks.
  - `test_monitor_rework`: a broken Monitor is neutral.
  - `test_workshop_vote_and_alibi`: see the flag below.
- **Flag for Michael:** doubting a Night Watch report against a "home" alibi used to raise the watcher (to about 0.12). Now the watcher dips (0.100 → 0.079), because an evil alibi-giver always says "home" and the alibi-giver becomes the likelier liar (0.169).
