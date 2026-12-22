# Performance Benchmark Report — Phase 2 (`6509b0bf`)

**Pinned SHA:** `6509b0bf` (`origin/main`, exact gameplay preserved; zero tracked files modified)  
**Machine:** Windows 11 Pro `10.0.26300` · Intel Core i5-12400 (6C/12T) · `15.78 GB` RAM (`1.87 GB` free at start; **`2.59–4.28 GB` free** throughout cohort) · Balanced power plan  
**Runtime:** Godot `4.7.2.stable.mono.official.ed1daf0bf` · .NET `10.0.400`  
**Raw JSON:** [bench_p2_6509b0bf.json](file:///C:/Users/kultc/.gemini/antigravity/brain/4cd71dab-caa3-45e8-b453-011e5c079e39/scratch/bench_p2_6509b0bf.json)

---

## Executive Recommendation — First Optimization Prototype

**Prototype #1: Defer `InfluenceAttribution.compare()` off the live vote path (to game end / reveal), and skip or reuse `Credibility._agreement()` when inputs match the dawn refresh.**

- **Measured recoverable compute on `#35941` (`8b6c8b4a`):** **`65.20 s` (`20.2%` of the entire game)** — 100% of bare `jury_refresh`:
  - **`25.74 s` (`39.5%`) — `InfluenceAttribution.compare()` during votes:** Accounts for **`63.4%` of all `vote` wall time** (`40.58 s` total; only `3.85 s` is actual belief refresh!). [influence_record.gd](file:///c:/Users/kultc/OneDrive/Desktop/Godot/Demonologist/game/influence_record.gd#L1) explicitly documents these as ***"Post-case observations (Michael, Dec 17). Per Game, never read by a decision."*** **Implementation risk: Very low.** Exact gameplay behavior is unchanged.
  - **`39.46 s` (`60.5%`) — `Credibility._agreement()` at dawn:** Accounts for **`30%` of Day 6 dawn** (`9.24 s` of `30.80 s`). Runs *before* the dawn `Mind.refresh_beliefs`, rebuilding `Connections.core` from scratch even when a mind has zero `players_word` entries or unchanged evidence. **Implementation risk: Low–medium** (reusing/caching the no-player-word core or skipping when `players_word == 0`).
- **Total computation vs perceived responsiveness (distinct!):**
  - **Perceived UI freeze is already solved on `6509b0bf`:** Rendered mode kept `max_frame_gap_ms` at **`17.1–17.3 ms`** (`60 FPS`, `ttfb ≈ 421–424 ms`), versus `2,224.5 ms` blocking in headless.
  - **Total forced wait is NOT solved:** Even with a **Release C# build (`1.274×` faster, `-21.5%`)**, dawns and `ask about <name>` still hit **`17.6–19.8 s`**. Cutting total computation (Prototype #1 above, then `#1175` `LiveActivity` route-match batching + `unprofiled` `testimony`/`nominate`/`wait` cleanup) is required for both 10 NPCs and the long-term **`13/4`** target.

---

## §A — Representative Gameplay Performance (`6509b0bf`)

### 1. Debug vs Release C# Build (matched `seed 692`, 10 NPCs, `--dynamic`, active)

| Metric (`seq 1..80`, `identical_cmds=True`) | Debug DLL | Release DLL | Delta / Ratio |
|---|---:|---:|---:|
| Matched `seq 1..80` command time | `139.25 s` | `109.28 s` | **`1.274×` (`-21.5%`)** |
| Commands completed in `360 s` wall cap | `80` (D4 AM) | `119` (D5) | `+48.8%` throughput |
| `ward fenwick` (`seq 39`) | `25.99 s` | `19.77 s` | `1.31×` |
| `ask about constance` (`seq 56`) | `25.64 s` | `19.46 s` | `1.32×` |
| `vigil docks` (`seq 74`) | `20.21 s` | `17.60 s` | `1.15×` |
| Peak Working Set / Paged Memory | `1,800 / 3,137 MB` | `1,967 / 1,923 MB` | *(Free RAM: `1.85` vs `3.40 GB`)* |

*(Both hit the `360 s` cap because `autoplay.gd`'s Analyst bot spends `~221 s` outside `g.command()`. The rest of Phase 2 stays on `Debug` for CI/editor parity.)*

### 2. Contemporary 10-NPC Cohort (12 deals, **ALL `899` commands including `< 100 ms`**)

- **6 passive (`54875, 692, 98933, 1001, 1002, 1003`):** **0 timeouts**, `11.7 s – 159.6 s` cmd sum (`peak_ws`: `858 – 1,946 MB`).
- **6 active (`54875, 692, 98933, 1004, 1005, 1006`):** `3` completed (`50.9 s`, `78.7 s`, `171.9 s` cmd sum) and **`3` retained as `300 s` wall timeouts** (`692`, `1004`, `1006`; `peak_ws`: `1,408 – 1,914 MB`).

| Action bucket | Count | Median (ms) | p95 (ms) | Max (ms) | Target (ms) | Over target | Over `5 s` |
|---|---:|---:|---:|---:|---:|---:|---:|
| Conversation (`ask`/`press`/`talk`/etc.) | `302` | `2.3` | `4,482` | `31,298` | `250` | `57` | `14` |
| Dawn / night (`vigil`/`ward`/`sleep`/`search`) | `54` | **`5,286`** | **`25,460`** | **`37,249`** | `3,000` | `32` | `28` |
| Nomination / vote | `108` | `353` | `2,559` | `9,994` | `1,000` | `30` | `1` |
| Present a case | `22` | `2,744` | `7,615` | `9,562` | `2,000` | `19` | `4` |
| Other (`wait`/`done`/`go`/etc.) | `413` | `6.4` | `5,134` | `25,710` | — | — | `21` |

**7-NPC controls (passive, additional):** `900` (`8.5 s` cmd sum, max `1.34 s`, `461 MB`) and `42` (`11.6 s` cmd sum, max `4.02 s`, `445 MB`) — **`0` commands over target, `0` over `5 s`**.  
**Top 5 stalls (all 10-NPC active):** `vigil docks` **`37.2 s`** (`1006`), `vigil square` **`32.8 s`** (`1005`), `ask about merrin` **`31.3 s`** (`1005`), `ask about constance` **`27.9 s`** (`692`), `ward fenwick` **`25.9 s`** (`692`). Total stalls > `5 s`: **`68` / `899` (`7.6%`)**.

### 3. 3× Fresh-Process Repeatability (`seed 54875`, 10 NPCs)

- **Passive (`rng=8688838028630048121` identical):** wall `16.73 / 17.61 / 16.74 s`, cmd sum `11.65 / 12.01 / 11.45 s`, peak WS `858.1 / 857.3 / 856.5 MB`.
- **Active (`rng=8479529158791142481` identical):** wall `134.85 / 133.41 / 134.83 s`, cmd sum `50.86 / 50.43 / 50.95 s`, max `12.93 / 12.46 / 12.76 s`, peak WS `1,542.6 / 1,597.4 / 1,594.6 MB` (`static_peak_mb = 825.8 MB` identical).  
*(Repeat variance is `< 1.1%` on active wall time — confirming the `2.6–4.3 GB` free RAM during Phase 2 avoided paging distortion.)*

### 4. Historical Logs Validation on `6509b0bf` & Revenant Scan

| Log | Recorded SHA | `votes_match` | Ended | First diff | Wall (s) | Peak WS (MB) |
|---|---|---:|---|---|---:|---:|
| `case_35941` | `fba5138e` | `false` | D3 meeting | `seq 49` | `43.5` | `903.6` |
| `case_58715` | `2659c188` | `false` | D4 meeting | `seq 36` | `67.8` | `1,198.0` |
| `case_73956` | `54efc172` | `false` | D5 meeting | `seq 47` | `64.0` | `1,350.0` |
| `case_73881` | `aa46659b` | `false` | D1 meeting | `seq 57` | `8.4` | `495.5` |
| `case_90470` | `e5465679` *(pre-Storyteller)* | `false` | D2 approach | `seq 46` | `9.9` | `554.6` |

All 5 historical logs are preserved under `scratch/hist_logs/`, and all 5 diverged on `6509b0bf` after recent gameplay PRs (`#1220`, `#1224`, `#1230`, `#1234`, Storyteller rework). Scanning `2000..2004` with `--force-minion revenant --passive` produced `curse_events=0` (`2000`: 6d/`164 s`, `2001`: 4d/`77 s`, `2002`: 3d/`79 s`, `2003`: 3d/`30 s`, `2004`: `180 s` timeout on D4 night, `1.68 GB`); synthetic post-curse scaling is measured directly in §C.

---

## §B — Recoverable Work & Exclusive Breakdown (`case_35941`, `8b6c8b4a`, `votes_match=true`)

### 1. Exact Attribution of `65.20 s` Bare `jury_refresh`

| Caller path | Verb bucket | Seconds | Share of bare `jury_refresh` | Deferrable / Reusable? |
|---|---|---:|---:|---|
| **`Credibility._agreement()`** | `lookout` (`32.45 s`) + `ward` (`7.02 s`) | **`39.46 s`** | **`60.5%`** | **Reuse** when `players_word == 0` / overlap with dawn |
| **`InfluenceAttribution.compare()`** | `vote` (`25.74 s`) | **`25.74 s`** | **`39.5%`** | **Defer to game end** (never read by decisions) |
| All other verbs | `testimony`/`case`/`wait`/etc. | **`0.00 s`** | **`0.0%`** | — |

### 2. Attribution of `67.40 s` Unprofiled Overhead (by verb)

`testimony`: **`14.56 s`** · `nominate`: **`12.27 s`** · `wait`: **`11.96 s`** · `vote`: **`10.89 s`** · `case`: **`8.24 s`** · `ask`: **`3.34 s`** · `lookout`/`ward`/`search`: **`3.79 s`** · `hear`: **`2.09 s`**.

### 3. Worst Exclusive (Non-Overlapping) Spans

- **Worst Dawn (`D6 seq 1673 lookout docks`, `30.80 s`, `1.16 s` unprofiled):** `9.24 s` (`3×`) `Credibility._agreement` `core` + `5.64 s` (`5×`) normal `core` + `4.95 s` (`2×`) nested `core` + `2.63 s` (`5×`) normal `cases` + `1.57 s` `ownership_after` + `1.18 s` nested `cases`.
- **Worst Vote (`D4 seq 1471 vote no`, `9.68 s`, `4.17 s` unprofiled):** `3.28 s` (`8×`) `InfluenceAttribution` `core` + `0.97 s` (`8×`) `InfluenceAttribution` `cases` + `0.56 s` (`8×`) `InfluenceAttribution` `items` + `0.40 s` (`8×`) `InfluenceAttribution` `consequences` (**`5.21 s` / `54%` pure post-case observation!**) vs `< 0.25 s` real `belief_refresh`.
- **Worst Presentation (`D4 seq 1458 case 167`, `17.13 s`, `3.60 s` unprofiled):** `7.30 s` (`4×`) `initial_refresh` `core` + `1.47 s` `cases` + `1.31 s` `ownership_after` + `0.84 s` `presentation` + `0.62 s` `consequences` + `0.56 s` `items`.
- **Worst Testimony (`D5 seq 1581 testimony`, `5.74 s`, `2.67 s` unprofiled):** `1.04 s` `cases` + `0.77 s` `ownership_after` + `0.54 s` `ownership_before` + `0.35 s` `items` + `0.30 s` `core`.

---

## §C — Extended Synthetic Scaling (`6509b0bf`, `live_activity: true` & Doubt Sweep)

### 1. `live_activity: true` Scaling (fixed vs proportional, post-curse, whole town; `k=4`, all `impossible: false`)

| Label | Size | Cards | Post-curse | First listener (ms) | Whole town (ms / N) | Static peak (MB) |
|---|---|---:|---|---:|---:|---:|
| `la_fixed_10_3` | `10/3` | `18` | no | `458.2` | `2,517.7` (`7`) | `294.3` |
| `la_curse_10_3` | `10/3` | `18` | **yes** | `496.6` | — | `294.3` |
| `la_fixed_13_3` | `13/3` | `18` | no | `1,064.4` | `8,996.1` (`10`) | `294.3` |
| `la_prop_13_3` | `13/3` | `24` | no | `1,035.6` | `9,193.5` (`10`) | `294.3` |
| `la_curse_13_3` | `13/3` | `18` | **yes** | `754.7` | — | `294.3` |
| `la_fixed_13_4` | `13/4` | `18` | no | `873.1` | `4,630.2` (`9`) | `303.1` |
| `la_prop_13_4` | `13/4` | `24` | no | `1,389.9` | `9,448.0` (`9`) | `363.7` |
| `la_curse_13_4` | `13/4` | `18` | **yes** | **`1,502.7`** | — | `294.3` |

*(With `live_activity: true`, moving from `10/3` to proportional `13/4` raises whole-town time **`3.75×`** (`2.52 s → 9.45 s`), and post-curse single-listener `13/4` hits **`3.03×`** `10/3` (`497 ms → 1,503 ms`). Note `la_fixed_13_4` ran faster than `la_fixed_13_3` on this synthetic card layout because fewer movement states survived constraint pruning.)*

### 2. True `reading_doubt` Sweep (`roles: true`, hitting `_doubted_role_fits`, all `impossible: false`)

| Size | `k=0` (`1` combo) | `k=2` (`4`) | `k=4` (`16`) | `k=6` (`64`) | `k=8` (`256`) | `k=10` (`1,024`) | `fits_calls` (`k=0→10`) |
|---|---:|---:|---:|---:|---:|---:|---|
| `10/3` | `97.2 ms` | `76.0 ms` | `79.7 ms` | `102.9 ms` | `125.0 ms` | `130.3 ms` | `6 → 7 → 9 → 13 → 15 → 15` |
| `13/3` | `132.8 ms` | `164.1 ms` | `179.0 ms` | `219.7 ms` | `239.1 ms` | `248.6 ms` | `6 → 7 → 9 → 13 → 15 → 15` |

**Key nuance:** `_doubted_role_fits` groups doubted readings by **teller/role**, so when 10 doubted readings come from 5 tellers (`3` Seer, `2` Surveyor, `2` Dowser, `1` Archivist, `2` Rumormonger), `fits_calls` plateaus at `15` instead of `1,024`. The real `2^k` blow-up happens when **many distinct tellers** are doubted simultaneously *plus* `live_activity` routes vary per world.

---

## §D — Player-Visible Responsiveness (Matched Headless vs Rendered, `seed 692`, `6509b0bf`)

| Action | Mode | `wall_ms` | `ttfb_ms` | `max_frame_gap_ms` | `overlay_shown` |
|---|---|---:|---:|---:|---|
| `seq 3` `wait` (enter D1 meeting) | Headless | `2,213.7` | `2,213.7` | `2,213.7` | `false` |
| `seq 3` `wait` (enter D1 meeting) | **Rendered** | `2,283.4` | **`424.4`** | **`17.1`** | `true` |
| `seq 9` `sleep` (D2 dawn) | Headless | `2,224.5` | `2,224.5` | `2,224.5` | `false` |
| `seq 9` `sleep` (D2 dawn) | **Rendered** | `2,397.9` | **`420.6`** | **`17.3`** | `true` |
| Overall (200 steps) | Headless / Rendered | `6,138 / 8,325` | — | `2,224.5 / 50.3` | `0 / 2` |
| Peak RSS (`PeakWorkingSet64`) | Headless / Rendered | — | — | `756.8 / 1,080.4 MB` | *(+`324 MB` UI/GPU)* |

**Work safely overlappable with player reading time (zero speculative state):**
1. **`InfluenceAttribution.compare()`** — inputs are frozen at ballot close; defer completely to reveal/end-of-game (hides `63.4%` of vote wait even with `0 s` reading time!).
2. **`Credibility._agreement()`** — can run after dawn's narrative appears or be skipped/reused when `players_word` is empty.
3. **`Release` C# build** — free `1.274×` (`-21.5%`) win on shipped builds with zero code risk.

---

## Ranked Optimization Plan

| Priority | Work | Impact (measured / est.) | Risk | Category |
|---:|---|---|---|---|
| **1** | **Defer `InfluenceAttribution.compare()` off live votes** | **`25.74 s`** on `#35941` (`63.4%` of vote wait) | Very low | Total compute (exact) |
| **2** | **Reuse/skip `Credibility._agreement()` when `players_word` is empty or cache no-player-word core** | Up to **`39.46 s`** on `#35941` (`30%` of D6 dawn) | Low–med | Total compute (exact) |
| **3** | **Land `#1175` (`LiveActivity` route-match batching) + instrument `testimony`/`nominate`/`wait` unprofiled time (`67.4 s`)** | `44.7%` of `profile_c0`; `38.8%` of `#35941` | Med | Total compute (exact) |
| **4** | **Investigate `ask about <name>` (`31.3 s` / `27.9 s` spikes in active cohort)** | Top non-dawn stall in 10-NPC active play | Low–med | Total compute (exact) |
| **5** | **Keep `13/4` long-term: bounded/sampled evaluator (shadow-only)** | Needed only once #1–#4 squeeze exact solver | High (gameplay review) | `13/4` scaling |
