# Role & Movement-Rule Performance Ablation (`a7efc9ad`)

Measured on PR `#1287` (`a7efc9ad`, based on `3abfb84d`), **10 NPCs**, passive mode, day limit `4`, uncontested Windows (`Godot v4.7.2.stable.mono`). All runs cleared `WorkshopCaches.clear_all()` between games and used `SolverBackend.profiling_enabled = true`.

## Headline Findings

1. **Burdens more than double total solver cost:** removing burdens dropped `ms/refresh` from `120.2` to `55.3` (`-54.0%`, structural lower bound).
2. **Town movement roles dominate over Scion:** Night Watch (`+79.9% ms/r`, `4.5x Live`), Confessor (`+57.1% ms/r`, `2.9x Live`, `2.5x Domain`), Monitor (`+34.9%`), Warden (`+34.0%`), Hexer/`daykiller` (`+30.5%`), and Lamplighter (`+25.0%`, `3.6x Live`) all outweighed Scion (`+17.9%`).
3. **Sighting contests are 54–70% of `live_activity`**, and neither heuristic shortcut (`prune_silent` or `SIGHTER_CONTEST_MAX = 1`) offers a good trade-off between speed and belief integrity.
4. **Exhaustive lists are Night Watch's real culprit**, not seeing people: Night Watch forces both 9-person `silent` omission entries and `_list_mix` whole-factor doubling (`2x–4x` `_factors_core`).

---

## 1. Role-Ablation Sweep (3 seeds: `101`, `102`, `103`, summed)

`control` uses `maniac` + `changeling`, 1 burden (`DEFAULT_SECRETS`), `demon`, and 12 light town roles (`nightwatch`, `warden`, `lamplighter`, `confessor`, `monitor`, `magistrate` removed). Minion cells replace `changeling` so every minion pairs with `maniac`.

| Cell | Wall (ms) | Refr | `ms/Refr` | vs `control` | `Live` (ms) | `CSP` (ms) | `Domain` (ms) | `Compile` (ms) | `Pack` (ms) | Days | Notes |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| `no_burdens` | 49,128 | 889 | 55.3 | -54.0% | 4,093 | 10,647 | 4,439 | 5,843 | 4,459 | 12 | 1 |
| `town_magistrate` | 83,354 | 734 | 113.6 | -5.5% | 5,378 | 23,278 | 10,905 | 12,180 | 6,866 | 11 | 3 |
| `minion_revenant` | 95,074 | 804 | 118.3 | -1.6% | 2,561 | 27,564 | 13,720 | 12,903 | 7,531 | 12 | 2 |
| **`control`** | **85,735** | **713** | **120.2** | **—** | **5,833** | **23,223** | **9,532** | **13,215** | **7,157** | **11** | |
| `minion_poisoner` | 87,077 | 684 | 127.3 | +5.9% | 2,007 | 29,884 | 12,180 | 12,384 | 5,516 | 12 | 3 |
| `demon_breathstealer` | 84,128 | 637 | 132.1 | +9.9% | 6,870 | 23,317 | 9,716 | 12,719 | 7,533 | 11 | |
| `minion_scion` | 105,434 | 744 | 141.7 | +17.9% | 3,811 | 32,167 | 16,465 | 15,324 | 8,590 | 12 | |
| `town_lamplighter` | 96,051 | 639 | 150.3 | +25.0% | 21,099 | 22,317 | 11,620 | 12,057 | 11,518 | 10 | |
| `demon_daykiller` (Hexer) | 92,421 | 589 | 156.9 | +30.5% | 6,359 | 26,673 | 10,484 | 16,644 | 7,670 | 12 | |
| `town_warden` | 131,951 | 819 | 161.1 | +34.0% | 10,534 | 38,816 | 19,964 | 17,587 | 10,515 | 11 | |
| `town_monitor` | 106,095 | 654 | 162.2 | +34.9% | 8,479 | 30,252 | 12,298 | 20,329 | 9,423 | 12 | |
| `town_confessor` | 144,789 | 767 | 188.8 | +57.1% | 17,054 | 43,073 | 23,557 | 19,111 | 11,389 | 12 | |
| `town_nightwatch` | 140,970 | 652 | 216.2 | +79.9% | 26,317 | 35,877 | 16,872 | 16,842 | 12,884 | 11 | |
| `default_script` | 198,737 | 823 | 241.5 | +100.9% | 55,631 | 47,357 | 23,040 | 19,259 | 19,767 | 12 | 4 |

**Notes & caveats:**
1. **`no_burdens`:** `rumormonger` logged a nil-String script error during setup because `secrets` was empty. Treat `-54.0%` as a structural lower bound showing how strongly the burden axis multiplies `CSP`, `Domain`, and `Compile`.
2. **`minion_revenant`:** the Revenant curse never fired on seeds `101–103` (`CURSE:0`), so it was essentially flat here. The known blowup only activates after the curse fires (4-column profiles + converted-only contest branches).
3. **`minion_poisoner` and `town_magistrate`:** passive 4-day games generate fewer doubted readings and talk-event cache busts than active late games, so Poisoner's `2^k` doubt tail and Magistrate's `SOFT_EVENTS` invalidation cost are understated here.
4. **`default_script`:** seed `103` had `CURSE:1` (`67.2 s`, `Live 19.6 s`), while seed `102` had **no curse** (`lamplighter` + `changeling` + `poisoner`) and still took **`103.7 s` (`Live 32.8 s`)**.
5. **Changeling signal:** replacing `changeling` in `control` with `poisoner`, `scion`, or `revenant` cut `Live` from `5,833 ms` down to `2,007–3,811 ms` (`~2–3x` lower), because Changeling disables "certain" movement counts and adds stolen-face tracking.

---

## 2. Movement-Rule Ablation (`54875`, `692`, and forced `daykiller` `101`)

| Config | Seed | Wall (ms) | Refr | `ms/Refr` | `Live` (ms) | `Pack` (ms) | `CSP` (ms) | `Domain` (ms) | `Compile` (ms) | Days |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `full_baseline` | 54875 | 62,001 | 187 | 331.6 | 11,183 | 6,465 | 15,220 | 12,680 | 5,718 | 3 |
| `no_sighter_contests` | 54875 | 68,018 | 189 | 359.9 | 5,147 (-54.0%) | 6,140 | 21,083 | 14,506 | 8,146 | 4* |
| `no_quiet_guards` | 54875 | 65,642 | 187 | 351.0 | 11,695 | 6,959 | 16,301 | 13,190 | 6,169 | 3 |
| `no_contests_no_guards` | 54875 | 68,750 | 189 | 363.8 | 5,111 | 6,237 | 21,346 | 14,707 | 8,272 | 4* |
| `full_baseline` | 692 | 50,766 | 246 | 206.4 | 12,988 | 5,009 | 11,446 | 4,230 | 4,903 | 4 |
| `no_sighter_contests` | 692 | 31,074 | 186 | 167.1 (-19.0%) | 3,850 (-70.4%) | 3,186 | 8,782 | 3,341 | 3,936 | 4 |
| `no_quiet_guards` | 692 | 51,660 | 246 | 210.0 | 13,158 | 5,150 | 11,671 | 4,328 | 5,038 | 4 |
| `no_contests_no_guards` | 692 | 31,069 | 186 | 167.0 | 3,780 | 3,201 | 8,792 | 3,336 | 3,946 | 4 |
| `hexer_on` | 101 | 30,898 | 250 | 123.6 | 2,952 | 2,698 | 9,629 | 3,559 | 5,522 | 4 |
| `hexer_factor_off` | 101 | 30,659 | 250 | 122.6 | 2,636 (-10.7%) | 2,686 | 9,689 | 3,550 | 5,489 | 4 |

*\*On `54875`, turning sighter contests off changed votes so the game ran to day 4 instead of ending on day 3, pushing `CSP` up.*

**Boundary packing breakdown on `full_baseline`:**
- **`seed 54875`:** `LiveActivity.routes` `2,108.8 ms` (`5,468` calls), `RoleConstraints.fits_weights` `2,000.1 ms` (`8,512` calls), `LiveActivity.factors_profiles` `781.6 ms` (`1,988` calls), `LiveActivity.scion_split_profiles` `340.5 ms` (`1,294` calls).
- **`seed 692`:** `LiveActivity.routes` `1,241.9 ms` (`3,674` calls), `LiveActivity.factors_profiles` `1,132.5 ms` (`2,561` calls), `LiveActivity.scion_split_profiles` `799.9 ms` (`2,359` calls), `RoleConstraints.fits_weights` `723.3 ms` (`5,629` calls).

**What we can stop worrying about:**
- **Warden `QUIET_GUARD_MAX`:** `no_quiet_guards` didn't save measurable time on `54875` or `692`; Warden's `+34%` cost comes from its night-walking sightings and domain/CSP constraints.
- **Hexer's `hex_kills` factor:** only `0.3 s` (`1.0%`) on forced `daykiller` seed `101`. Hexer's real `+30.5%` cost is `day_demon_share` mixing in `CSP`/`Compile` plus keeping `view.day` in `Connections` cache keys.

---

## 3. Sighting-Contest Levers Experiment (`54875`, `692`, `nw_102`)

Tested two candidate mechanic shortcuts in an isolated detached checkout of `a7efc9ad`:
- **`prune_silent`:** only attach `silent` Night Watch omissions when a person has a sighting, walking-role claim, or non-silent contest entry.
- **`contest_max_1`:** cap `SIGHTER_CONTEST_MAX` from `2` to `1`.

| Seed | Variant | Wall (ms) | `ms/r` | `Live` (ms) | `Pack` (ms) | Same outcome? | Refreshes `>= 0.01` | Max susp diff |
|---|---|---:|---:|---:|---:|---|---:|---:|
| 54875 | `baseline` | 78,087 | 417.6 | 13,158 | 8,431 | — | — | — |
| 54875 | `prune_silent` | 63,537 (-18.6%) | 339.8 (-18.6%) | 11,502 (-12.6%) | 6,657 | YES | 0 / 187 | 0.0000 |
| 54875 | `contest_max_1` | 73,233 (-6.2%) | 383.4 (-8.2%) | 10,537 (-19.9%) | 7,410 | NO (`d3 -> d4`) | 27 / 152 | 0.2018 |
| 54875 | `both` | 70,996 (-9.1%) | 371.7 (-11.0%) | 10,499 (-20.2%) | 7,183 | NO (`d3 -> d4`) | 27 / 152 | 0.2018 |
| 692 | `baseline` | 53,324 | 216.8 | 13,650 | 5,289 | — | — | — |
| 692 | `prune_silent` | 55,247 (+3.6%) | 224.6 (+3.6%) | 14,487 (+6.1%) | 5,543 | YES | 158 / 246 | 0.2201 |
| 692 | `contest_max_1` | 49,391 (-7.4%) | 200.8 (-7.4%) | 11,850 (-13.2%) | 4,896 | YES | 16 / 246 | 0.0274 |
| 692 | `both` | 51,568 (-3.3%) | 209.6 (-3.3%) | 12,313 (-9.8%) | 5,117 | YES | 158 / 246 | 0.2201 |
| `nw_102` | `baseline` | 59,428 | 300.1 | 12,110 | 5,663 | — | — | — |
| `nw_102` | `prune_silent` | 59,645 (+0.4%) | 301.2 (+0.4%) | 12,259 (+1.2%) | 5,736 | YES | 66 / 198 | 0.0660 |
| `nw_102` | `contest_max_1` | 55,942 (-5.9%) | 269.0 (-10.4%) | 9,312 (-23.1%) | 5,457 | NO | 100 / 108 | 0.3319 |
| `nw_102` | `both` | 56,091 (-5.6%) | 269.7 (-10.2%) | 9,362 (-22.7%) | 5,472 | NO | 101 / 108 | 0.3319 |

*(Note: `54875` `baseline` had host jitter — `62.0 s` in §2 vs `78.1 s` here — inflating `prune_silent`'s apparent wall drop on that seed.)*

**Conclusion: neither shortcut is worth taking.**
- **`prune_silent`** barely saves compute because `alt_cache` is already keyed by the **subset of tellers stripped**, not by person `pi`; once any single person triggers `[watcher]`, everyone else with `[watcher]` hits `alt_cache` for free. Meanwhile, dropping `silent` contests for unclaimed walkers (e.g. a Demon or Minion) shifted `158/246` refreshes on `692` (up to `0.2201`).
- **`contest_max_1`** only saves `6–7%` wall time (`13–23%` `Live`) while altering outcomes on `2/3` seeds (`max_d = 0.2018` and `0.3319`).

---

## 4. Night Watch vs Monitor & Design Guardrails

### Why Night Watch is `3x` heavier than Monitor in `Live` (`26.3 s` vs `8.5 s`)
- **Monitor** skips `_sighting_contests` whenever it sees a role (`walked == true`), folding broken/evil odds analytically into `_build_monitor_tables_cs` (`MonitorScoreWorld`). It only enters `_sighting_contests` on "nobody walked" nights (`_monitor_nobody`).
- **Night Watch** is an exhaustive list on every night, which forces both **(a)** positive `by_person` + 9-person `silent` omission entries and **(b)** `_list_mix` recursion (running `_factors_core` `2x–4x` for sound vs broken/duty-only lists).
- **Lamplighter** (`21.1 s Live`) hits the same `_list_mix` + `_spare_counts` multiplier despite having no sighting contests.

**Back-pocket Night Watch idea (Michael, Dec 23 — parked for later):**
> *"Each night, walks to a block. Learns one person who they saw, or one person who they didn't see, that night."*

Dropping the exhaustive-list guarantee removes both the 9-person `silent` omission fan-out and the `_list_mix` binary tree at once, likely pulling Night Watch from `+80% ms/r` (`26.3 s Live`) down toward `+15–25% ms/r` (`~7–10 s Live`). Requires Vicar/Lantern design sign-off on selection/bluffing rules if revisited.

### Guardrails for future roles & dynamic scripts
1. **Avoid mid-game alignment/identity swaps** that require "before vs after" splits (`Revenant` once fired, `Scion`).
2. **Avoid unbounded "any night could be silently wrong"** effects that feed `2^k` doubt subsets (`Poisoner`, `Ill-Omened`).
3. **Avoid exhaustive "everyone else" movement semantics** (`Night Watch` lists, `Monitor` empty nights), and avoid stacking `Night Watch`, `Confessor`, `Lamplighter`, and `Changeling` heavily on the same dynamic script.
4. **Avoid likelihoods tied to fast-changing meeting/day events** (`Magistrate`, `Hexer`/`Confessor`/`Sexton`/`Augur` forcing `view.day` into `Connections` keys).

### Recommended engineering order (zero gameplay drift)
1. **Pass 3 (exact):** `reason_attribution` reuse, `RoleConstraints.fits_weights` packing (`2.0 s` on `54875`), and `present` `candidate_search` cache.
2. **M2 burden marginalization (exact):** attacks the `~54%` total-cost tax from burdens (and unlocks `13/4` + 2-burden Baron).
3. **C# batching of `_sighting_contests` / `_with_forced`:** attacks the `54–70%` contest cost directly without altering reasoning.
