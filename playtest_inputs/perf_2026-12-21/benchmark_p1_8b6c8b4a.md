# Performance Benchmark Report — Phase 1 (`8b6c8b4a`)

**Pinned SHA:** `8b6c8b4a` (`origin/main` after PR `#1186`, incremental daily `Connections.core`)  
**Machine:** Windows 11 Pro `10.0.26300` · Intel Core i5-12400 (6C/12T) · 15.78 GB RAM (`1.19 GB` free at start) · Balanced power plan  
**Runtime:** Godot `4.7.2.stable.mono.official.ed1daf0bf` · .NET `10.0.400` · `Debug` C# build  
**Raw JSON:** [bench_8b6c8b4a.json](file:///C:/Users/kultc/.gemini/antigravity/brain/4cd71dab-caa3-45e8-b453-011e5c079e39/scratch/bench_8b6c8b4a.json)  
**Mode:** Headless, one game at a time, clean detached worktree at `.claude/worktrees/argon-benchmark`. No tracked files modified.

---

## Executive Verdict

- **Can we support 13 NPCs with 4 evils (`13/4`, `102,960` worlds)?** **Not cleanly on exact full-universe evaluation today.** On a synthetic fixed-evidence benchmark (`live_activity: false`, 18 cards, 4 doubted), `13/4` is **6.0× slower cold** (`455 ms` vs `75 ms`) and **4.8× slower warm** (`196 ms` vs `41 ms`) than `10/3`. Applying that multiplier to a real late-game `10/3` dawn (`~30 s` on `#35941`) projects roughly **`2.5–3+ minutes` per dawn** before accounting for extra NPCs or `live_activity` routes.
- **13 NPCs with 3 evils (`13/3`, `34,320` worlds)?** **Heavy but structurally plausible** — only **1.9×–2.2×** `10/3` in the synthetic kernel test. The **4th evil** (`13/3 → 13/4`, `3.00×` worlds) is the bigger jump (`2.5×–2.7×` compute), not adding NPCs.
- **Best immediate investment for 10 NPCs:** Eliminate the **`65.2 s` (`20.2%`)** of duplicate `Connections.core` rebuilds in `Credibility._agreement` and `InfluenceEvidence` outside normal belief refreshes — plus land `#1175` (`LiveActivity` exact route-match batching) and cut `2^k` doubted-reading cost.

---

## 1. Section 4 — `7 → 13` NPC Scaling (Synthetic, `live_activity: false`)

All 7 world counts matched Astra's table exactly (`["marked", "delusional", "unrequited", "ill_omened"]`, `identities: true`, `0` errors, all `impossible: false`). Fixed evidence volume: **6 sparse cards** (`0` doubted, `7` judgements) and **18 dense cards** (`4` doubted at `0.65`, `22` judgements).

| Size | Worlds | vs `10/3` | `WorldDomain` (ms) | `RegisterPacked` (ms) | Sparse Cold / Warm (ms) | Dense Cold / Warm (ms) | Dense vs `10/3` (Cold / Warm) | Static Mem (MB) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `7/2` | `840` | `0.08×` | `11.9` | `1.0` | `26.5 / 4.0` | `26.8 / 24.5` | `0.36× / 0.60×` | `91.3` |
| `10/3` | `10,080` | `1.00×` | `11.5` | `11.8` | `24.9 / 6.1` | `75.4 / 40.5` | `1.00× / 1.00×` | `111.4` |
| `11/3` | `15,840` | `1.57×` | `19.3` | `19.6` | `31.6 / 9.3` | `95.9 / 51.9` | `1.27× / 1.28×` | `124.0` |
| `12/3` | `23,760` | `2.36×` | `31.7` | `29.0` | `55.2 / 15.5` | `157.0 / 66.0` | `2.08× / 1.63×` | `141.1` |
| `12/4` | `63,360` | `6.29×` | `67.4` | `82.2` | `106.1 / 18.4` | `292.4 / 126.9` | `3.88× / 3.13×` | `227.8` |
| `13/3` | `34,320` | `3.40×` | `38.7` | `43.0` | `63.4 / 11.4` | `168.1 / 78.3` | `2.23× / 1.93×` | `163.8` |
| `13/4` | `102,960` | `10.21×` | `112.3` | `132.3` | `164.9 / 26.7` | `455.3 / 195.7` | **`6.04× / 4.83×`** | `313.4` |

**Instrumented C# breakdown (dense cold, 22 judgements):**
- `10/3` (`66.5 ms` self): `case_eval_compile` `22.5 ms` (33.8%), `pack_inputs` `17.3 ms` (26.1%, `RegisterPackedUniverse` `11.8 ms`), `world_domain` `16.2 ms` (24.4%), `channel_sum_product` `10.5 ms` (15.7%).
- `13/3` (`165.9 ms` self): `pack_inputs` `54.5 ms` (32.8%, `RegisterPackedUniverse` `44.3 ms`), `world_domain` `45.9 ms` (27.7%), `case_eval_compile` `45.9 ms` (27.7%), `channel_sum_product` `19.6 ms` (11.8%).
- `13/4` (`461.3 ms` self): `pack_inputs` `160.1 ms` (34.7%, `RegisterPackedUniverse` `136.2 ms`), `world_domain` `134.6 ms` (29.2%), `case_eval_compile` `122.2 ms` (26.5%), `channel_sum_product` `44.3 ms` (9.6%).

> [!IMPORTANT]
> **Structural check:** `WorldEntry` already supports up to 18 people (18-bit `Evil` and `Holders` masks), so 13 NPCs hit zero structural limits. The bottleneck is purely world-count scaling: adding the **4th evil** (`13/3 → 13/4`) multiplies worlds by `3.00×` and runtime by `2.50×–2.71×`. On `13/4`, `RegisterPackedUniverse` alone takes `136 ms` cold (though cached across warm listeners).

> [!NOTE]
> **Calibration caveat:** Real late-game `10/3` dawns (`live_activity: true`, ~100–300 judgements/listener with `core`/`items`/`cases`) take **`20–31 s`**, ~500× larger than the synthetic `40.5 ms` warm kernel probe. Extrapolating `13/4` directly from the `4.8×–6.0×` factor puts a dense `13/4` dawn in the **`2–3+ min`** range unless we bound worlds or cut redundant work first.

---

## 2. Post-`#1186` Real-Log Baselines (`8b6c8b4a`)

### Case `#35941` (6 days, non-curse, heavy poisoning/doubt — `votes_match=true`)

| Metric | Pre-`#1186` (`fba5138e`) | Post-`#1186` (`8b6c8b4a`) | Delta |
|---|---:|---:|---:|
| Total all commands | `336.6 s` | `322.8 s` | **`-13.9 s` (`-4.1%`)** |
| `connections/core` leaf | `136.9 s` | `124.6 s` | `-12.3 s` (`-9.0%`) |
| `connections/items` leaf | `40.9 s` | `40.8 s` | `-0.1 s` |
| `connections/cases` leaf | `30.7 s` | `29.9 s` | `-0.8 s` |
| Bare `jury_refresh` (`Credibility`/`Influence`) | `66.5 s` | `65.2 s` | `-1.3 s` (`-2.0%`) |
| Nested `belief_refresh/belief_refresh` | `25.5 s` | `21.6 s` | `-3.9 s` (`-15.3%`) |
| `listener/presentation` | `38.2 s` | `38.3 s` | `+0.1 s` |
| Unprofiled overhead | `68.2 s` | `67.4 s` | `-0.8 s` |
| Day 6 dawn (`seq 1673`) | `36.00 s` | `30.80 s` | `-5.20 s` (`-14.4%`) |
| Day 4 dawn (`seq 1221`) | `31.98 s` | `29.91 s` | `-2.07 s` (`-6.5%`) |
| Day 5 dawn (`seq 1503`) | `28.27 s` | `25.57 s` | `-2.70 s` (`-9.6%`) |

*(Note: `STATE DIGEST first differs after seq 49` due to `#1186`'s core-memory metadata keys; `votes_match=true` across all 224 commands.)*

**Why `#1186` only saved `4.1%` here:** On `#35941`, almost every dawn delivered new poisoned readings, deaths, or claims, triggering `#1186`'s safety guards for full core rebuilds on most listeners.

**Per-action waits on `#35941` (`8b6c8b4a`, commands > `100 ms`; `15` commands over `5 s`):**

| Action bucket | Count | Total (s) | Median (ms) | p95 (ms) | Max (ms) | Target (ms) | Over target | Over `5 s` |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Conversation (`ask`/`press`/`answer`) | `10` | `11.3` | `764` | *(n<20)* | `3,321` | `250` | `9 / 10` | `0` |
| Advance testimony | `47` | `47.8` | `464` | `3,020` | `5,739` | `500` | `23 / 47` | `1` |
| Nomination / vote | `19` | `71.4` | `2,157` | *(n<20)* | `14,350` | `1,000` | `13 / 19` | `6` |
| Present a case | `4` | `31.8` | `6,432` | *(n<20)* | `17,128` | `2,000` | `3 / 4` | `2` |
| Dawn (`lookout`/`ward`/`search`) | `7` | `112.1` | `20,358` | *(n<20)* | `30,804` | `3,000` | `5 / 7` | `4` |
| Other (`wait`/`done`/etc.) | `15` | `47.0` | `2,902` | *(n<20)* | `8,971` | — | — | `2` |

### Case `#58715` (6-day Revenant curse log — **DIVERGED**)

- **Result:** `votes_match=false`, stopped early at `day=4 state=night` (`225` steps, `93.1 s` total). Logged vote 6 was `edda:odette,isolde`; replayed vote 6 was `edda:isolde`. First state digest diff: `seq 36` (`go odette`).
- **Peak RSS (measured via `Get-Process Godot*`):** **`1,799.7 MB` (`1.80 GB`)**. *(Note: `#35941`'s `Start-Process` handle captured the console stub at `6.5 MB`; future runs should poll `Get-Process Godot*` like `#58715` did.)*
- **Top spikes before divergence:** `seq 956` `lookout square` **`17.6 s`**, `seq 579` `lookout square` **`10.5 s`**, `seq 845` `present 129` **`5.7 s`**. Not directly comparable as a 6-day total to pre-`#1186` because of the Day 4 divergence.

### Micro-Baselines on `8b6c8b4a`

- **`profile_case_eval_town.gd` (`seed 692`, 10 NPCs, 6 readings, 9 listeners, `10,080` worlds):**
  - Cold first case: prepare `25 ms`, eval **`259 ms`**
  - New case (readings cached): prepare `20 ms`, eval **`115 ms`**
  - Exact repeat: prepare `19 ms`, eval **`15 ms`**
- **`profile_c0.gd` (`seed 42`, 7 NPCs, to Day 4, `160` refreshes, `wall = 24.6 s`):**
  - `live_activity` **`44.7%`** (`10.3 s` self), `channel_sum_product` **`16.1%`** (`3.7 s`), `pack_inputs` **`13.1%`** (`3.0 s`), `world_domain` **`9.3%`** (`2.1 s`), `outer_prep` **`8.8%`** (`2.0 s`), `case_eval_compile` **`6.3%`** (`1.4 s`), `reason_attribution` **`1.9%`** (`0.4 s`).
  - Top marshaling costs: `LiveActivity.routes` (`1,283 ms`), `RoleConstraints.fits_weights` (`699 ms`), `LiveActivity.factors_profiles` (`478 ms`).

---

## 3. Top 3 Ranked Optimization Opportunities

| Rank | Opportunity | Surface on `#35941` | Confidence | Type |
|---:|---|---:|---|---|
| **1** | **Eliminate duplicate `Connections.core` rebuilds in `Credibility._agreement` and `InfluenceEvidence`** | **`65.2 s` (`20.2%`)** — up to `38%` of Day 4/6 dawns & `79%` of Day 6 `vote yes` | **High** | Exact reuse / avoid redundant rebuild (zero gameplay drift if core is reused or comparison deferred/cached) |
| **2** | **Land `#1175` (`LiveActivity` exact route-match batching) + reduce `2^k` doubted-reading cost in `Connections.core`/`items`** | **`124.6 s` `core` + `40.8 s` `items` (`51.5%`)**; `live_activity` is **`44.7%`** of `profile_c0` | **Med–High** | Exact route batching first (zero drift); approximate doubt cap only with Lantern/Michael gameplay review |
| **3** | **Instrument & cut unprofiled meeting/presentation overhead + nested `belief_refresh/belief_refresh`** | **`67.4 s` unprofiled + `21.6 s` nested (`27.6%`)** | **High** (once profiled) | Exact reuse / deduplicating double-refreshes |

*(All figures above are **estimated ceilings** from measured span totals, not yet implemented savings. `#1186` itself is the only measured production delta: `-13.9 s` / `-4.1%` on `#35941`.)*

---

## 4. Recommendations

- **For 10 NPCs:** Stay on exact solving. Attack **#1** (`Credibility._agreement` + `InfluenceEvidence`, cleanest `20%` surface with zero gameplay change), land **#1175** (exact `LiveActivity` route batching), and profile **#3** (the `67.4 s` unprofiled + `21.6 s` nested refresh chunk) before considering any approximate doubt cap.
- **For 13 NPCs:**
  - **`13/3` (`34,320` worlds):** Viable as a future experiment *after* #1–#3 land (`~2×` `10/3` cost).
  - **`13/4` (`102,960` worlds):** **Do not ship on the exact full-universe solver.** To support `13/4` comfortably inside Astra's dawn/vote budgets, it needs a shadow-validated bounded evaluator (Astra §5) — or a smaller evil count / world cap — plus background execution overlapped with reading time.

### What Phase 2 would add next (if desired)
- 12-deal passive/active cohort (fixed before timing, including 7-NPC controls) run overnight with `Get-Process Godot*` RSS polling.
- One matched headless vs rendered run checking `time to first visible feedback` and longest frame gap with PR `#1207`'s live deliberating overlay.
- Synthetic `live_activity: true` stress check on `13/3` and `13/4` (to measure route-factor scaling on top of world-count scaling).
