# Index `GameBoard.all_receipts(g)` once in `WorkshopCanvas.supports()`

- **Agent:** Argon
- **Base:** `7cc10ace6` (`origin/main`, `BASELINE = tools/golden/baseline_3c93fda`) on branch `argon/supports-index`
- **Status:** Ready for review (zero drift at `--tol 1e-12` on Windows vs `baseline_3c93fda`; `--tol 0` self-diff identical across dual runs; 10/10 targeted suites passed)
- **Next actor:** CI / Codex → **Quill** → **Bailiff** (merge when green on Linux CI at `--tol 0`)

## What changed and why

Following `#1477` (`CardPicks.heard` calling `ProfileJudge.judge(..., {"hearing_only": true})`), profiling `playtest_84166` day 3 (`142` usable cards) and day 4 (`169` usable cards) showed that `85–87%` of `CardPicks.board_odds` was spent in `WorkshopCanvas.supports(g, value)` calling `Evidence.normalize_card(c)` inside an `O(value.cards × pool)` nested loop (`~23k` calls per invocation on day 4), invoked three times per `ProfileJudge.judge` (`snapshot`, `_public_hearing`, and `public_claims_for`).

- **`game/workshop_canvas.gd` (`supports()`):**
  - Returns early when `value.get("cards", [])` is empty.
  - Loops once over `GameBoard.all_receipts(g)`, skipping `c.kind == "deduction"` and `c.get("deleted", false)`.
  - Indexes `str(Evidence.normalize_card(c).id)` and each `str(alias)` in `c.get("alias_ids", [])` using `if not by_id.has(...)`, keeping the first match in board order (including an earlier receipt's alias taking precedence over a later receipt's canonical id).
  - Looks up each id in `value.cards` identically, preserving `"Missing or changed original evidence: " + key`.
  - Did **not** touch `game/card_picks.gd` (Quill's open PR covers it), `town_note()`, or `card_is()`; did **not** add `board_odds` caching.
- **`tools/test_workshop_canvas.gd`:** added `_supports_index()` checking first-match board order for duplicates, earlier `alias_ids` precedence over a later canonical id, skipping `deleted` and `deduction` receipts, missing-id reporting, and empty cards.

## Measured

### Solo before/after benchmark (`playtest_84166`, Windows Debug C#)

All `supports.numbers`, `supports.issues`, `board_odds.weights` (cold & warm), and `CaseEval` world-weight digests matched **bit-for-bit** before and after across all three boards.

| Board | `supports()` | `PJ.judge(hearing_only)` | `SourceDoubt + _public_hearing` | `board_odds` (cold) | `board_odds` (warm after town) |
|---|---|---|---|---|---|
| `day3` (`142` usable, `104` compiled, `rc_cnt=0`) | `479.9 → 4.8 ms` (**`100x`**) | `1,602.4 → 50.8 ms` (**`31.5x`**) | `965.2 → 12.5 ms` (**`77x`**) | `1,811.3 → 277.1 ms` (**`6.5x`**) | `1,756.9 → 246.8 ms` (**`7.1x`**) |
| `day4` (`169` usable, `126` compiled, `rc_cnt=0`) | `687.1 → 6.2 ms` (**`111x`**) | `2,180.5 → 80.6 ms` (**`27.1x`**) | `1,430.5 → 21.9 ms` (**`65x`**) | `2,543.4 → 393.5 ms` (**`6.5x`**) | `2,525.4 → 333.1 ms` (**`7.6x`**) |
| `day4 + reading_challenges` (`rc_cnt=1`) | `703.1 → 5.4 ms` (**`130x`**) | `2,716.1 → 554.6 ms` (**`4.9x`**) | `1,398.4 → 14.8 ms` (**`94x`**) | `2,610.0 → 406.4 ms` (**`6.4x`**) | `2,513.1 → 334.5 ms` (**`7.5x`**) |

*(Note: on `day4 + reading_challenges`, the `~474 ms` difference between `PJ.judge(hearing_only)` with `rc_cnt=1` (`554.6 ms`) and without (`80.6 ms`) is `ReadingChallenges.assess` on the active reading challenge. `CardPicks.board_odds` builds `_whole_board` without `reading_challenges`, so `board_odds` stays `~335 ms` warm.)*

### Verification

- **10/10 targeted suites passed:** `test_card_picks` (`43.5s`), `test_workshop_canvas`, `test_workshop_live_canvas` (`28.1s`), `test_workshop_cases` (`5.9s`), `test_workshop_presentation` (`8.7s`), `test_workshop_profile_receipts` (`7.4s`), `test_workshop_reading_challenges` (`15.2s`), `test_workshop_factor_cache` (`4.8s`), `test_case_choices` (`13.6s`), `test_playtest_84166` (`24.2s`).
- **Golden dual parallel captures (Windows vs `tools/golden/baseline_3c93fda`):**
  - `--tol 0 --ignore engine` self-diff: **identical** on all 5 seeds (`42`: 187, `54875`: 307, `692`: 358, `900`: 178, `98933`: 270).
  - `--tol 1e-12 --ignore engine` vs `baseline_3c93fda`: **matches within tolerance** on all 5 seeds (`seed_98933_10` identical; Windows vs Linux float rounding on the other 4; `BASELINE` untouched).

### Not measured

- Linux CI `--tol 0` against `baseline_3c93fda` (local capture is Windows).
- Full CI fast + slow suites.
