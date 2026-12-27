# Maniac `report_error` walk-cache split & `_contest_cards_sig` comment fix

- **Base:** `4fe402a22` (`argon/maniac-report-error`)
- **Status:** Ready for review
- **Next actor:** CI/Codex, Lantern (review safe `report_error` split and two-listener bell-doubt test), then Bailiff
- **Author:** Argon

## What changed and why

Follow-up PR after #1498 merged (`4fe402a22`), implementing both items requested by Seneschal / Lantern:

1. **Safe `report_error` split** (`workshop/maniac.gd`, `workshop/live_activity_pack.gd`, `workshop/live_activity_factors.gd`, `workshop/live_activity.gd`):
   - **Left untouched per Lantern:** `workshop/case_eval_classes.gd:78-79` and `workshop/connections.gd:711-712` are completely unchanged, so two listeners who doubt a bell or Gravedigger reading differently still get distinct compiled cases and `Connections` keys.
   - `workshop/maniac.gd`: added `Maniac.walk_signature(view, cards)` (returns bell nights only; `Maniac.signature` is preserved).
   - `workshop/live_activity_pack.gd`: for `sexton` and `gravedigger` reports, writes `nw_err` into `card_doubles[out_i * 2 + 1]` instead of `report_error` (the C# kernel never reads that slot for those roles; Night Watch, Wakeman, and Monitor still carry `report_error`).
   - `workshop/live_activity_factors.gd`:
     - Added `_strip_maniac_err(c)` and applied it in `_strip_mix_card`, `_contest_cards_sig`, and `_build_card_face_meta` (`card_raw_err`).
     - Switched `core_env_key` in `_build_mix_ctx` from `Maniac.signature` to `Maniac.walk_signature`.
     - Split `_maniac_factor` into `_maniac_walk_factor` (empty `bells`/`readings`), `_maniac_bells_and_readings(view, ids, cards)` (listener's exact `report_error`/`broken_chance`), and `_attach_maniac_readings(factor, br)` (shallow-copies factor and any `list_mix`/`dark_mix` branches without mutating cached dicts).
     - Threaded `walk_only: bool = false` through `_factors_cs`, `_dark_mix`, `_list_mix`, and `_factors_core`. `_core_cache` stores walk-only factors; direct callers (`walk_only = false`) attach on return.
   - `workshop/live_activity.gd`: when `Maniac.possible(view)`, builds `walk_cards` (stripping `report_error` only from `sexton`/`gravedigger` reports), keys `LiveActivity.cache` using `movement_inputs(view, walk_cards, {}, true)` and `Maniac.walk_signature(view, walk_cards)`, stores walk-only factors in `LiveActivity.cache`, and attaches each listener's exact `bells`/`readings` onto a shallow copy before `_ensure_factor_handle` on both hits and misses.

2. **`_contest_cards_sig` comment placement** (`workshop/live_activity_factors.gd`):
   - Moved `_contest_cards_sig(cards)` above the entire doc comment for `_sighting_contests` and gave it its own one-line doc comment.

3. **Two-listener different-doubt regression tests** (`tools/test_movement_cache_order.gd`):
   - On a real 7-NPC Maniac town (`ScriptDef` with `maniac`, `world_options.identities = true`, victim killed on night 2), verifies two listeners doubting the same Sexton bell (`0.05` vs `0.40`):
     - Share 1 `LiveActivity.cache` walk entry (`1 -> 1`).
     - Keep distinct `maniac.bells[0].broken` values (`0.05` vs `0.40`) and distinct C# handles (`0` vs `2`).
     - Produce different `LiveActivity.scores` (`max diff = 1.719902`) and match cold exactly in both forward (`a_err=0, b_err=0`) and reversed (B then A) orders.
     - Repeat the same check for a Gravedigger reading naming a Minion (`cache=1`, handles `0` vs `2`, score diff `2.320505`, matches cold).
     - Confirm `CaseEval.compile` keeps distinct entries for differing bell `report_error` (`compiled=3`, `A=0.863720/0.863720`, `B=0.708390/0.708390`).

## Measured

### Maniac ON vs OFF (solo Windows Debug, 10 NPCs, passive autoplay to Day 4)

| Case | OFF wall | ON wall | ON/OFF ratio | Delta | `la` ratio | `cec` ratio | ON `compiled` / `hnd` / `hv` |
|---|---:|---:|---:|---:|---:|---:|---|
| `Demon 1001` (prev **2.08x**) | 53,697 ms (D4 ex=2) | 101,738 ms (D4 ex=1) | **1.89x** | +48,041 ms | 3.07x | 2.11x | 393 / 1,359 / 1,515 |
| `Breathstealer 1001` (prev **1.55x**) | 48,440 ms (D4 ex=2) | 69,702 ms (D4 ex=1) | **1.44x** | +21,262 ms | 2.16x | 1.85x | 180 / 826 / 1,876 |
| `Demon 1004 (bells)` | 40,856 ms (D4 ex=2) | 38,587 ms (D4 ex=2) | **0.94x** | -2,269 ms | 0.90x | 1.21x | 1,451 / 1,763 / 821 |
| `Breathstealer 1003 (bells)` | 47,654 ms (D4 ex=2) | 63,243 ms (D4 ex=2) | **1.33x** | +15,589 ms | 2.00x | 1.68x | 1,277 / 7,409 / 1,612 |

Note: `Demon 1001` and `Breathstealer 1001` ON still crossed `_factor_handle_cap = 8192` once during Day 4 (flushing `_compiled`), whereas `Demon 1004` (`la_cache=279` vs `411` OFF) and `Breathstealer 1003` (`hnd=7,409`) stayed under the cap.

### Verification
- `dotnet build Demonologist.csproj -c Debug --nologo -v q`: 0 errors.
- Test suites (`tools/run_gd_tests.py`): **7/7 passed; failures: none** (`test_maniac_judge` 9.0s, `test_maniac_handover` 10.2s, `test_vindictus_judge` 11.8s, `test_movement_cache_order` 31/31 checks, `test_cache_clear_all` 4.9s, `test_contest_batch_parity` 5.1s, `test_workshop_factor_cache` 4.7s).
- **20-town Maniac belief parity** (`demon:1001..1006`, `breathstealer:1001..1005`, `vindictus:1001..1005`, `daykiller:1001..1004`; 17 with ≥1 hanging, 7 with ≥2 hangings, 11 with Sexton bells, 5 with Warden guards):
  - Cold vs warm (forward listener order): **exact `0` on all 20 towns**.
  - Cold vs warm (reversed listener order): **exact `0` on all 20 towns**.
  - All 9 towns unaffected by `#1499` (including `breathstealer:1004`, `daykiller:1004`, `demon:1004`, `vindictus:1004`, each with 4–5 bells and 2 hangings) matched `#1498`'s saved beliefs at exact `0.00e+00`.
- **`Connections.cache_verify`** on 5 diverse towns:
  - `demon:1001`: 6,436 hits, 7,313 misses, **0 wrong**
  - `demon:1003` (2 bells): 4,768 hits, 5,219 misses, **0 wrong**
  - `breathstealer:1001`: 7,050 hits, 6,244 misses, **0 wrong**
  - `vindictus:1002`: 2,691 hits, 4,723 misses, **0 wrong**
  - `daykiller:1001`: 6,103 hits, 8,394 misses, **0 wrong**
  - Total: **27,048 hits, 0 wrong**.
- **Dual parallel golden captures (Windows)** vs `tools/golden/baseline_c227cc2`:
  - Capture A vs Capture B (`--tol 0 --ignore engine`): **all 5 seeds identical**.
  - Baseline vs Capture A (`--tol 1e-12 --ignore engine`): **all 5 seeds match within `1e-12`** (`seed_98933_10` identical; others standard Windows-vs-Linux float rounding). `BASELINE` not overwritten.

## Not measured
- No Release/export build timing (Debug only).
- No 13/4 synthetic sweep.
- `report_error` split on `broken_chance` left unchanged (only `report_error` on Sexton/Gravedigger stripped from walk keys/packing).
