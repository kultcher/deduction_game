# Argon: NPC behaviour & hygiene fixes from Steward A2–A6 / Section D (`argon/pr695-beadle-npc-fixes`)

- **Base:** `origin/main` (`ae12cd76`), branch `argon/pr695-beadle-npc-fixes`
- **Status:** PR open, zero drift.
- **Next actor:** CI / Codex review → **Beadle** (NPC behaviour review) → **Bailiff** (merge).
- **Overlapping open PRs:** touches `sim/evil.gd` and `sim/roles/warden.gd` (also touched by PR #804 / #734) and `tools/ci_fast_suites.txt` (also touched by PR #818 / #686); no semantic conflict, either can merge first with a standard rebase.

## What changed and why

Carries out the remaining NPC behaviour and hygiene findings from PR #695 (`docs/maintenance/2026-11-30.md`):

1. **A2 — Remove obsolete promised-Lookout kill/poison penalties:**
   - Removed `KILL_PROMISED_VIGIL_PENALTY` and `POISON_PROMISED_VIGIL_PENALTY` from `sim/evil.gd` (`choose_kill_target` and `choose_poison_target`) and `sim/tuning.gd` (regenerated `tuning_catalogue.md`). Promised-**ward** avoidance (`_knows_promised_ward_tonight` / `KILL_PROMISED_WARD_PENALTY`) is preserved intact.
   - Updated `tools/test_evil_play.gd` (`_test_evil_promised_vigil_and_ward_avoidance`) to verify promised Lookouts no longer steer Demon kills while promised wards still do.

2. **A3 — Evil Lookout ask uses no world RNG and logs its lie:**
   - Added `Evil._bluff_reason_options` / `Evil.bluff_reason_deterministic` in `sim/evil.gd` using `MindDialogue._day_roll(n.id + ":" + t.id, w.day, 0x100D)` (existing callers keep `Evil.bluff_reason`).
   - Switched `VigilSuspect.why_for` (`sim/vigil_suspect.gd`) to `bluff_reason_deterministic` so teaser and request return the same reason without touching `w.rng`.
   - Updated `VigilSuspect._request` to log a `dlog.think(n.id, "lie", ...)` entry and `"lie": true` on `lookout_ask` when evil swaps its top shadow suspect for the scapegoat or cites a fabricated reason.
   - Added deterministic RNG & lie-logging checks in `tools/test_vigil_suspect.gd`.

3. **A4 — Evil Warden podium/duty save claims log a lie:**
   - Updated `warden.gd:night_duty_alibi` (`sim/roles/warden.gd`) so when an evil Warden bluffer claims a quiet-night save via podium/night-duty alibi (`fact.get("save_claim", false)`), it logs `w.dlog.think(n.id, "lie", ...)` matching `answer_gift_custom`. Added check in `tools/test_warden_saves.gd`.

4. **A5 — Summoned non-walking evil does not log a false Confessor-excuse lie:**
   - In `sim/mind_defence.gd` (`2b'`), restricted `ConfessorExcuse.evil_excuse` to nights where `d.history` starts with `"night:"` (really out on its own errand).
   - In `2c` (`dispute_night`), allowed a defender whose `moves.is_empty()` and whose `d.history` does not start with `"night:"` (summoned in a trance) to take `press_night` → `"home"` → honest `ConfessorExcuse.excuse_line` without logging a summons lie or appending to `lied_nights`. Note `framed_night_of` intentionally keeps `if d.is_evil(): return -1` so step `1. reveal` for walking-role bluffers is untouched. Added check in `tools/test_confessor_excuse.gd`.

5. **A6 — `talked_with` covers tavern whispers and night-1 conference:**
   - Updated `sim/social.gd:tavern_whispers` and `sim/evil.gd:gather_night_intel` (day 0 first-night conference) to set `talked_with[partner.id] = w.day` for both teammates wherever `share_intel` runs. Added checks in `tools/test_evil_access.gd`.

6. **Section D — Hygiene:**
   - Updated `sim/tuning.gd` (`WARDEN.save_claim_bonus`) comment to cite Michael's Nov 20 approval (`0.3 approved Nov 20`, removing `# proposed value, for him to confirm`).
   - Sorted the 5 bottom out-of-order entries in `tools/ci_fast_suites.txt` (`test_confessor_rework`, `test_movement_cache_order`, `test_public_view_hangings`, `test_refusal_answer`, `test_refusal_juror`) alphabetically.

7. **Held back intentionally:**
   - **A7** (Augur podium defence group from `m.history` vs observed) left for Beadle's design call.

## Measured

- **Suites (9/9 passed on `argon/pr695-beadle-npc-fixes`):** `test_evil_play`, `test_evil_access`, `test_vigil_suspect`, `test_confessor_excuse`, `test_warden_saves`, `test_warden_challenge`, `test_day_defence`, `test_framed_defence`, `test_mechanics_defences`.
- **Golden:** two local parallel captures identical at `--tol 0`; diff vs `tools/golden/baseline_fb9179f` matches at `--tol 1e-12 --ignore engine` (zero drift, baseline untouched).

## Proposed for the backlog

None.

**Signed:** Argon
