# Performance Prototypes Report — Phase 3 (`6509b0bf`)

**Base SHA:** `6509b0bf` (`origin/main`; PR `#1175` already in baseline)  
**Prototype worktree:** `.claude/worktrees/mock-p3` (branch `mock/p3-prototypes`, isolated; never merged/pushed). `main` and `.claude/worktrees/argon-benchmark` left untouched.  
**Constraint:** Exact gameplay equivalence throughout — zero approximate reasoning, sampling, doubt caps, or tuning changes.  
**Raw JSON:** [bench_p3_6509b0bf.json](file:///C:/Users/kultc/.gemini/antigravity/brain/4cd71dab-caa3-45e8-b453-011e5c079e39/scratch/bench_p3_6509b0bf.json)

---

## Executive Summary — Prototype Comparison

| Prototype | Target | Measured Before → After | Player-Visible Blocked Time | Memory Cost | Equivalence | Complexity |
|---|---|---|---|---|---|---|
| **B1** (Whole-eval reuse + dawn order) | `Credibility._agreement` | `54875` active: `134.4 → 127.8 s` (`-4.9%`); **0/7 hits on D3** (`reason=pres`) | Unchanged on active games once a case is presented | `0 MB` | **Bit-for-bit identical `rng`** | Low |
| **C1** (Skip redundant `reassess([])`) | `InfluenceAttribution` | `1005` active: `compare()` `5.75 → 5.22 s` (**`-9.3%`**) | `-0.56 s` total vote wait (`-5.3%`) | `0 MB` | **Bit-for-bit identical `summarize_json` + `rng`** | Very low |
| **C2** (Deferred immutable snapshot) | `InfluenceAttribution` | `1005` active: `vote_total` **`10.58 → 5.02 s` (`-52.6%`)**; snap = `117.9 ms` (`4.1 ms/voter`) | **`-5.56 s` live vote wait** (moves `5.75 s` to endgame) | `+18.86 MB` JSON (`~0.65 MB/voter`) | `rng` identical; full worker replay pending | Low–med |
| **C3** (Drain C2 queue during reading) | `InfluenceAttribution` | Modeled on `1005`'s 6 ballots (`456–1,542 ms` each) | **`-5.56 s` vote wait; endgame `0.30 s` at `1 s` reading, `0.00 s` at `3 s`** | `< 4 MB` transient (drop after drain) | Same as C2 | Med |
| **B2** *(next, w/ Lantern)* | `Credibility` `core`/`items` reuse | Ceiling: **`28.8%–52.1%` of dawn** (`8.6–14.1 s`/dawn on `692`/`1005`/`1006`) | Huge dawn cut even when `presentations != {}` | `0 MB` | Needs Lantern review | Med |
| **M2** *(§D feasibility)* | Burden marginalization (only `Delusional` placed) | `10/3`: `10,080 → 3,600` (**`2.8×`**); `13/4`: `102,960 → 34,320` (**`3.0×`**); 2-burden `13/4`: `1.24M → 85.8k` (**`14.4×`**) | Cuts world + `nc` split on `dense_reading` (`2×`) | Lower static mem | Exact summation required | High |

**Recommended PR order:**
1. **C2/C3 (defer + drain `InfluenceAttribution` off the live vote path)** — immediate **`52.6%–67.9%`** cut to vote wait on active games (`6.77 s` on `1006`, `5.05 s` on `1005`, `25.74 s` on `#35941`), tiny snapshot cost (`118 ms` total), `0 ms` endgame stall at `3 s` reading windows.
2. **B2 (coordinate with Lantern: reuse `Connections.core` / `items` inside `Credibility._agreement`)** — unlocks the **`8.6–14.1 s` per dawn** that B1's whole-eval check missed on `reason=pres`.
3. **Profile & fix meeting-entry refresh burst (`ask about` `talk → meeting`) + `press role` (`6.95 s` unprofiled) + `present` `candidate_search` cache (`1,050` misses / `0` hits on `1005`)**.
4. **M2 (marginalize `Unrequited` + `Ill-Omened` + `Marked`)** — essential foundation before any **2-burden Baron** or **`13/4`** target.

---

## §A — Contemporary Slow-Action Diagnosis (`6509b0bf`)

Captured all commands with exclusive `Profiler` spans, phase transitions, emitted `dlog` events, and counters across active seeds **`692`**, **`1005`**, and **`1006`**:

- **`seed 692`** (`90` cmds, `158.0 s` cmd sum, `300 s` cap, `1,595 MB` peak WS):
  - `ask about constance` (`D3`, **`26.62 s`**) & `D2` (**`17.41 s`**): **both were `talk → meeting`** (3rd question of an evening talk auto-opens the full evening meeting inside `ask`), firing `9–17×` `belief_refresh` (`connections_kept: 0` on D3, `think:62–84`).
  - Dawns: `ward fenwick` (`D3`, `25.10 s`) → **`8.55 s` (`34.1%`) `bare_jury`**; `vigil docks` (`D4`, `20.81 s`) → **`10.84 s` (`52.1%`) `bare_jury`**.
- **`seed 1005`** (`83` cmds, `169.1 s` cmd sum, completed in `281.5 s`, `1,943 MB` peak WS):
  - `ask about merrin` (`D3`, **`32.40 s`**) & `D2` (**`20.72 s`**): **both `talk → meeting`**, `11–17×` `belief_refresh`, **`0` kept judgements**, `16.06 s` unprofiled on D3.
  - Dawns: `vigil square` (`D3`, `32.12 s`) → **`12.80 s` (`39.9%`) `bare_jury`**; `ward edda` (`D2`, `7.54 s`) → **`2.17 s` (`28.8%`) `bare_jury`**.
  - Votes: `9.67 s` total → **`5.05 s` (`52.2%`) `bare_jury`** (`InfluenceAttribution`).
  - `press role` (`D3`, **`6.95 s`**): **100.0% unprofiled** (`support_offer: 6`).
  - `present 150` (`D3`, **`9.75 s`**): **`candidate_cache_miss: 1,050`, `candidate_cache_hit: 0`**.
- **`seed 1006`** (`93` cmds, `172.8 s` cmd sum, `300 s` cap, `1,510 MB` peak WS):
  - `ask about nisha` (`D3`, **`25.15 s`**) & `ask about merrin` (`D2`, **`14.68 s`**): **both `talk → meeting`**.
  - Dawns: `vigil docks` (`D4`, `39.03 s`) → **`14.05 s` (`36.0%`) `bare_jury`**; `ward constance` (`D3`, `26.60 s`) → **`10.51 s` (`39.5%`) `bare_jury`**.
  - Votes: `9.97 s` total → **`6.77 s` (`67.9%`) `bare_jury`** (`InfluenceAttribution`).

**Verdict:** The historical `#35941` findings for `Credibility._agreement` and `InfluenceAttribution` are **fully representative** on contemporary `6509b0bf` — in fact, `Credibility._agreement` takes an even larger share of dawn (`29–52%`). And the big `ask about` stalls are strictly the `talk → meeting` auto-transition bundling the entire meeting opening inside the player's 3rd question.

---

## §B — Credibility & Refresh Reuse (Prototype B)

Implemented in `mock/p3-prototypes` ([credibility.gd](file:///c:/Users/kultc/OneDrive/Desktop/Godot/Demonologist/.claude/worktrees/mock-p3/game/credibility.gd), [game_day_night.gd](file:///c:/Users/kultc/OneDrive/Desktop/Godot/Demonologist/.claude/worktrees/mock-p3/game/game_day_night.gd)):
- Never skips `Credibility.dawn` updates when `players_word` is empty — compares **all 7 effective inputs** (`plan.prepared`, `outside`, `pre_eval`, `full`, `marked_questions`, `honest`, `dishonest`) against `g._workshop_evaluations[key]`.
- On dawn, runs `Mind.refresh_beliefs` *before* `Credibility.dawn` only for NPCs with zero `presentations`, zero `connections.words`, and zero `players_word` ledger entries (their refresh never reads `n.credibility`).
- **Results:** bit-for-bit identical `rng` across `54875` passive (`16.82 s`), `54875` active (`127.78 s` vs `134.36 s` mean, `-4.9%`), and `692` passive (`165.05 s` vs `165.93 s`).
- **Critical discovery (`P3_TRACE=1`):** On `54875` active Day 3, whole-evaluation reuse hit **`0 / 7`** — **every single NPC missed with `reason=pres`** because the player had presented at least one public case at the meeting!
- **Next exact step (B2, coordinate with Lantern):** Reuse `Connections.core` and `items` judgements inside `Credibility._agreement` (which strips `presentations` only when combining stored cases, NOT when building the listener's own firsthand `core`!).

---

## §C — Influence Attribution (Prototypes C1, C2, C3)

Measured on contemporary **`seed 1005` active** (`9` vote commands, `6` ballots, **`29 / 29` voter comparisons had `rem > 0`**):

- **Baseline:** `vote_total_ms = 10,579.9 ms`, `compare() = 5,753.4 ms`, `wall = 271.95 s`, `rng = -8589570878827829023`, `summarize_votes = 2`, `unknown = 0`.
- **C1 (Skip redundant `Evidence.reassess(g, plan, v, [])` control rebuild):**
  - `compare() = 5,218.3 ms` (**`-535.1 ms`, `-9.3%`**), `vote_total_ms = 10,017.4 ms` (`-5.3%`), `wall = 267.20 s` (`-1.8%`).
  - **Bit-for-bit identical `summarize_json` and `rng`.** Small gain because `reassess([])` largely hits `Connections._kept` cache while `reassess(removed)` misses on the trimmed card subset.
- **C2 (Defer immutable ballot snapshot to endgame):**
  - `vote_total_ms = 5,019.6 ms` (**`-5,560.3 ms`, `-52.6%` of live vote latency!**).
  - Minimum immutable snapshot cost: **`117.9 ms` total** (`4.1 ms/voter`, `~20 ms/ballot`).
  - Retained serialized size: **`18.86 MB`** across all 29 voter snapshots (`~0.65 MB/voter`). *(Note: endgame replay must also carry `view` for `CaseLift.grade_nomination` inside `trim_nominations`; in this prototype jobs were queued without re-running the worker replay.)*
- **C3 (Drain C2 queue during player reading time):**
  - Per-ballot compute on `1005`: `[455.9, 1492.7, 715.3, 1541.7, 1351.5, 196.3] ms`.
  - Remaining endgame wait: **`5,753.4 ms`** (`0 s`/ballot) → **`297.5 ms`** (`1 s`/ballot, **`94.8%` hidden**) → **`0.0 ms`** (`3 s`/ballot, **`100%` hidden**).

---

## §D — Burden Marginalization Feasibility (`10/3`, `13/4`, 2-Burden Baron)

### Measured Equivalence Classes (`nc`, `6509b0bf`, `roles: true`)

| Size | Layout | Worlds | `nc` | `nc / worlds` | `compile_ms` |
|---|---|---:|---:|---:|---:|
| `10/3` | `sparse_early` (4 cards) | `10,080` | `1,872` | `18.6%` | `35.1` |
| `10/3` | `dense_reading` (12 cards, `marked_registers`) | `10,080` | **`3,888`** | **`38.6%`** | `19.4` |
| `13/4` | `sparse_early` (4 cards) | `102,960` | `16,720` | `16.2%` | `156.7` |
| `13/4` | `dense_reading` (12 cards, `marked_registers`) | `102,960` | **`32,560`** | **`31.6%`** | `173.7` |

*(Adding `marked_registers` readings doubles `nc` because `marked_m` in `workshop/case_eval_classes.gd:231-272` splits classes by Marked holder. Synthetic `movement_heavy` / `burden_active` layouts hit a fixture `team` key mismatch in `CaseEval._evaluate_impl` and are omitted from `nc` counts.)*

### Exact World-Count Reduction & Multi-Burden Foundation

| Configuration | `10/3` Worlds (`g=7`) | `13/4` Worlds (`g=9`) | vs Today |
|---|---:|---:|---|
| 1 burden today (4 mods all placed: `4g`/team) | `10,080` | `102,960` | `1.00×` |
| **M1** (marginalize `Unrequited` + `Ill-Omened`: `2g + 2`/team) | `5,760` | `57,200` | **`1.75× – 1.80×` smaller** |
| **M2** (only `Delusional` placed: `g + 3`/team) | **`3,600`** | **`34,320`** | **`2.80× – 3.00×` smaller** |
| 2 burdens (Baron) full placement (`6g(g-1)`/team) | `90,720` | **`1,235,520`** | **`12.0×` worse** (infeasible) |
| **2 burdens (Baron) under M2 (`3 + 3g`/team)** | **`8,640`** | **`85,800`** | **`10.5× – 14.4×` smaller than full 2-burden** |

**Assessment:** Exact marginalization under **M2** (only `Delusional` placed; `Unrequited`, `Ill-Omened`, and `Marked` summed exactly inside each world for claims, omen window, Unrequited walk, `marked_registers`, and placement rules) is **not just a `3×` speedup for `13/4` — it is the only practical exact foundation for 2 simultaneous burdens (Baron)**, keeping `13/4` Baron (`85,800` worlds) *below* single-burden `13/4` today (`102,960`). Complexity is high (touches `WorldDomain`, `CaseEvalKernel`, `RoleConstraints`, `LiveActivity`, and `Connections` cache keys) and requires Lantern's exact likelihood semantics sign-off.
