# Limiting NPC narrowing by exclusion: Michael's discussion with Argon

**Status: review and planning only (Michael, Dec 14); on hold from Dec 12.** Lantern leads a review,
with Beadle, Quill and Herald, alongside Astra's design review
[npc_reasoning_player_agency_astra.md](npc_reasoning_player_agency_astra.md); they propose
experiments and a plan, and nothing is built until Michael picks.
Lantern reviewed Argon's prototype the same day and found it needs rebuilding; the findings and six
open questions are in the backlog item. Backlog: Priority item 9, "Limit NPC narrowing by exclusion". Below is the
discussion between Michael ("ME") and Argon, verbatim, including Argon's tool log. Argon's
prototype is `mock/narrowing-suppression` (`9fdb20ee`, never merges); the sweep results are on
`sweep-results/run-48426808454` (main) and `sweep-results/run-48426812647` (prototype). Nothing
here was re-run by Vicar.

---

ME:

So hopping back to that idea about scaling down the weights until something is heard in a case. Can we sim that out a bit, maybe using that last playtest log? Doesn't have to be a perfect recreation, but I just want to get a sense of how much much we would need to cut the weight by for it to matter. I suppose maybe that last playtest case isn't the best since it had such strong clears, but let's start there anyway just to judge the extreme case.

______

ARGON:
Analyzed belief_model.md:L1-120
Analyzed connections.gd:L1-140
Ran inspect case_73881.jsonl structure and key events
Analyzed connections.gd:L160-380
Ran list replay tools and inspect case presentations in 73881 log
Analyzed replay_log.gd:L1-100
Ran locate main combination functions in connections.gd
Analyzed connections.gd:L1600-1760
Analyzed connections.gd:L1761-1960
Analyzed connections.gd:L1961-2047
Ran find callers of workshop/connections.gd
Analyzed connections.gd:L1180-1330
Analyzed log_replay.gd:L1-105
Analyzed jury.gd:L605-655
Analyzed belief_views.gd:L1-90
Analyzed workshop_ownership.gd:L155-200
Used tool: exit_plan_mode
Ran check exact seq numbers in case_73881.jsonl
Ran verify how tools read _workshop_evaluations
Created probe_dampen.gd
Ran run dampening counterfactual probe with Godot · Exited with code 1
Edited probe_dampen.gd
Canceled run dampening counterfactual probe with Godot

Running the dampening counterfactual probe against `case_73881.jsonl` and 5 passive 10-NPC games (`seeds 100000-100004`); waiting for Godot to finish.

Checked task Run dampening counterfactual probe with Godot
Killed task Run dampening counterfactual probe with Godot
Analyzed task-13449.log:L1-119
Edited probe_dampen.gd
Ran run dampening counterfactual probe with Godot

Fixed the property lookup and sped up the 5-game 10-NPC loop; waiting for the probe to finish.

Checked task Run dampening counterfactual probe with Godot
Ran check Day 2/3 deaths and filings in case_73881.jsonl
Ran check replay_log.gd alignment on case_73881.jsonl
Checked task Check replay_log.gd alignment on case_73881.jsonl
Ran check HEAD commit in Demonologist workspace
Checked task Check replay_log.gd alignment on case_73881.jsonl
Ran inspect commits between aa46659b and current HEAD · Exited with code 1
Ran check sim/workshop/game changes between aa46659b and 41e0535b
Ran create sparse replay worktree on aa46659b and build C#
Edited probe_dampen.gd
Ran run 73881 dampening counterfactual on exact commit aa46659b · Exited with code 1
Ran populate sparse aa46659b worktree and run 73881 counterfactual
Checked task Populate sparse aa46659b worktree and run 73881 counterfactual
Killing task Populate sparse aa46659b worktree and run 73881 counterfactual
Ran build C# and run 73881 counterfactual on aa46659b

Replaying `case_73881.jsonl` on its exact commit (`aa46659b`) with C# rebuilt; waiting for the run to complete.

Analyzed task-13493.log:L55-113
Ran remove temporary replay worktree wt-replay-73881

### Takeaway

A **20% cut barely registers** in either `case_73881` or a broader 10-NPC sample — to noticeably soften town's standalone deductions while keeping them from blindly rubber-stamping weak player cases, you're looking at roughly a **50%–65% cut on non-firsthand items**, paired with **credibility-scaled restoration** (`lerp(1 - cut, 1, player_credibility)`) rather than unconditional 100% restoration.

Why:
- **In extreme cases like `73881` Day 3:** Public events (Agnes's Martyr sacrifice clearing Agnes/Bart, plus 3 other deaths) already compress the baseline prior on Odette to **44.5%–64.2%**, and Dorian/Jory/Lian each hold **+1.15 to +1.94 log-odds** in their own firsthand readings (`seed`). Even with an **80% cut** on non-firsthand items, those three sit at **89%–93%** before you present `#138`.
- **On the sheep risk:** If citing a card restores it all the way to **100%** while un-cited board cards stay dampened by `65%–80%`, your cherry-picked cards dominate the log-odds sum — pushing even a **wrong case against an innocent townsperson** well past their baseline (`55.1% -> 59.6%–60.7%`). Scaling the restore by `player_credibility` eliminates that inflation (`55.0%` at every cut level).

---

### 1. Playtest `case_73881.jsonl` (replayed on exact commit `aa46659b`)

Validated `cut = 0%` counterfactual recombination against `Connections.refresh()` (`max_err = 0.000000`).

#### Day 3 pre-case breakdown (before `present 138` / `nominate odette #139`)

| Good listener | Baseline `P(Odette)` | Firsthand `seed` (log-odds) | Non-firsthand (in `#138`) | Actual `P(Odette)` pre-case |
|---|---:|---:|---:|---:|
| **Bartholomew** | `0.445` | `+0.00` | `+1.58` (`+1.38`) | `64.0%` |
| **Dorian** | `0.623` | `+1.56` | `+1.94` (`+2.01`) | `98.4%` |
| **Jory** | `0.642` | `+1.94` | `+2.05` (`+2.06`) | `97.3%` |
| **Lian** | `0.612` | `+1.15` | `+1.88` (`+1.82`) | `98.0%` |

*(Only `case` log-odds are tiny here: `-0.20` to `+0.01`; Agnes's Martyr clearing leaves Bart with `0.00` firsthand on Odette, which is why he's the only real mover.)*

#### Day 3 counterfactual: `P(Odette)` pre-case -> after `present 138` / after `nominate #139`

| Cut on non-firsthand (Mode A: firsthand kept at `1.0`, full restore) | Listeners `>= 50%` | Bart (`seed=0`) | Dorian | Jory | Lian |
|---|---|---|---|---|---|
| **0% (current)** | 4 -> 4 / 4 | `64 -> 64 / 79%` | `98 -> 98 / 97%` | `97 -> 97 / 99%` | `98 -> 98 / 99%` |
| **20%** | 4 -> 4 / 4 | `64 -> 65 / 79%` | `98 -> 98 / 97%` | `97 -> 97 / 99%` | `97 -> 98 / 99%` |
| **35%** | 4 -> 4 / 4 | `63 -> 65 / 79%` | `97 -> 98 / 97%` | `96 -> 97 / 99%` | `97 -> 98 / 99%` |
| **50%** | 4 -> 4 / 4 | `60 -> 65 / 79%` | `96 -> 98 / 97%` | `94 -> 97 / 99%` | `96 -> 98 / 99%` |
| **65%** | 4 -> 4 / 4 | `56 -> 66 / 79%` | `95 -> 98 / 97%` | `92 -> 97 / 99%` | `95 -> 98 / 99%` |
| **80%** | 4 -> 4 / 4 | `51 -> 66 / 79%` | `93 -> 98 / 97%` | `89 -> 97 / 99%` | `92 -> 98 / 99%` |
| **90%** | 3 -> 4 / 4 | `46 -> 66 / 78%` | `91 -> 98 / 97%` | `87 -> 97 / 99%` | `90 -> 98 / 99%` |

Even in **Mode B** (cutting *all* items + `core` unless cited), `Dorian / Jory / Lian` only drop to `85%` at `65%` cut, `76%–77%` at `80%` cut, and `68%–71%` at `90%` cut (restoring to `91%–99%` on `#138`/`#139`).

#### Day 2 pre-Martyr (`seq 757`, Dorian nominates Odette, 6 good listeners)

| Cut (Mode A) | Mean `P(Odette)` | Mean `P(Bart)` | `#1` suspect = Odette | Agnes | Lian | Dorian | Jory |
|---|---:|---:|---:|---:|---:|---:|---:|
| **0%** | `64.2%` | `47.3%` | 4/6 | `60%` | `59%` | `85%` | `83%` |
| **20%** | `62.5%` | `45.3%` | 3/6 | `58%` | `55%` | `84%` | `81%` |
| **50%** | `59.3%` | `42.0%` | 3/6 | `53%` | `49%` | `81%` | `79%` |
| **80%** | `55.1%` | `38.4%` | 3/6 | `47%` | `42%` | `78%` | `76%` |

*(At 50%–65%, Lian switches `#1` suspect from Odette to Fenwick and drops under 50% on Odette, and Agnes crosses below 50% at 80%.)*

---

### 2. General 10-NPC baseline (5 passive games, `seeds 100000–100004`, Days 2 & 3, 48 listener snapshots)

Each snapshot compares **no player case** -> **citing the listener's top 2 non-firsthand items pointing at the true Demon**, alongside a **sheep check** (citing the top 2 non-firsthand items pointing at that listener's highest-suspected *innocent* NPC):

#### Mode A — Full restore (`w = 1.0` when cited)

| Cut | Demon `P` pre -> post | Demon `>= 50%` | `#1` = evil | **Sheep test** (innocent `P` pre -> post) | Innocent `>= 50%` |
|---|---|---|---|---|---|
| **0%** | `49.3% -> 49.3%` (+0.0) | 54% -> 54% | 65% -> 65% | `55.1% -> 55.1%` (+0.0) | 60% -> 60% |
| **20%** | `48.6% -> 50.9%` (+2.2) | 54% -> 54% | 65% -> 67% | `53.7% -> 56.4%` (+2.7) | 60% -> 60% |
| **35%** | `48.1% -> 52.2%` (+4.1) | 50% -> 54% | 69% -> 71% | `52.5% -> 57.4%` (+4.9) | 54% -> 63% |
| **50%** | `47.6% -> 53.6%` (+6.1) | 44% -> 54% | 73% -> 71% | `51.2% -> 58.5%` (+7.3) | 50% -> 63% |
| **65%** | `47.1% -> 55.2%` (+8.1) | 40% -> 56% | 67% -> 69% | `49.8% -> 59.6%` (+9.7) | 46% -> 65% |
| **80%** | `46.6% -> 56.9%` (+10.3) | 31% -> 58% | 67% -> 69% | `48.5% -> 60.7%` (+12.3) | 40% -> 67% |

#### Mode A — Credibility-scaled restore (`w = lerp(1 - cut, 1, player_credibility)`)

| Cut | Demon `P` pre -> post | Demon `>= 50%` | `#1` = evil | **Sheep test** (innocent `P` pre -> post) | Innocent `>= 50%` |
|---|---|---|---|---|---|
| **20%** | `48.6% -> 49.8%` (+1.2) | 54% -> 54% | 65% -> 65% | `53.7% -> 55.1%` (+1.4) | 60% -> 60% |
| **35%** | `48.1% -> 50.2%` (+2.1) | 50% -> 54% | 69% -> 71% | `52.5% -> 55.0%` (+2.6) | 54% -> 60% |
| **50%** | `47.6% -> 50.8%` (+3.2) | 44% -> 52% | 73% -> 71% | `51.2% -> 55.0%` (+3.8) | 50% -> 58% |
| **65%** | `47.1% -> 51.4%` (+4.3) | 40% -> 50% | 67% -> 71% | `49.8% -> 55.0%` (+5.2) | 46% -> 56% |
| **80%** | `46.6% -> 52.1%` (+5.5) | 31% -> 48% | 67% -> 69% | `48.5% -> 55.0%` (+6.5) | 40% -> 56% |

*(At default/mid `player_credibility` ~0.45–0.50 in passive games, credibility-scaling caps a wrong case cleanly back at the `0%` baseline (`55.0%` vs `55.1%`), instead of overshooting it by +3.4 to +5.6 points; earning higher credibility through talks/accurate cases would push restoration above 50%.)*

### Scope & caveats
- **What this measured:** Instantaneous `Connections.combine()` posteriors over already-held cards (verified exact at `cut = 0%`). It did not re-simulate multi-day cascading changes (e.g. dampened Day 1–2 beliefs preventing early Day 2 counter-nominations or changing who survives to Day 3), nor did it dampen `core.lean` in Mode A (Mode B showed only small additional shifts on normal games because most cards on Day 2–3 aren't in `seed`).
- **No repo files modified:** The scratch probe was kept in the conversation scratch folder and the temporary `aa46659b` replay worktree was removed cleanly.

_____
ME: Hm, interesting. So it's reading to me like Lantern's idea might be the better place to start? Would we be able to sim that out as well?
_____
ARGON:
Ran search docs for Lantern's narrowing/exclusion proposal
Analyzed 2026-11-28-0130-lantern-inspector-elimination.md:L1-32
Analyzed 73881.md:L1-100
Ran search docs/design and BACKLOG for Lantern's elimination proposal
Analyzed 73881.md:L100
Ran check BACKLOG.md for Lantern's narrowing/exclusion item
Analyzed 51795_journeys.md:L230-313
Ran find Lantern's exact elimination/narrowing design notes
Analyzed workshop_reasoning_status.md:L100-185
Analyzed connections.gd:L1555-1605
Used tool: exit_plan_mode
Analyzed workshop_ownership.gd:L105-145
Created probe_narrowing.gd
Ran run narrowing counterfactual Part 2 on 10-NPC games

Running the 3-layer narrowing/exclusion counterfactual (`Part 2`: 5 passive 10-NPC games, Days 2 & 3) on `main`; waiting for completion before replaying `73881` on `aa46659b`.

Ran run Part 1 narrowing counterfactual on aa46659b and clean up

Part 2 (5 passive 10-NPC games) finished cleanly; now replaying `case_73881.jsonl` on exact commit `aa46659b` (`Part 1`) with the 3-layer narrowing probe.

Analyzed task-13536.log:L60-130

Yes — **limiting narrowing/exclusion works substantially better than flat card-weight dampening**, for two clear structural reasons:

1. **Direct evidence stays intact; only unmentioned "by exclusion" spillover drops.** That means NPCs still react strongly to sightings, traces, and readings *directly naming* someone, while no longer silently piecing together whole chains of clears onto third parties without the player's lead.
2. **It solves the sheep problem on its own.** Because restoring suppression only unlocks what the existing clearing cards actually imply against your `target`, arguing a weak exclusion case on an innocent townsperson cannot push them above what the full solver (`0%` cut) supports (`55.1%`), unlike card-weight dampening where cherry-picking pushed innocent suspects above baseline (`55.1% -> 60.7%`).

---

### Where NPC exclusion actually lives (3 layers tested)

In `workshop/connections.gd`, exclusion enters in three places, tested individually and together (`All3`) at `max_err = 0.000000` when `k = 0%`:
1. **`L1_shift`**: Suppressing positive global `common_shift` in `combine()`. *(Tiny effect alone: `-0.4` pts Demon at `k = 100%`.)*
2. **`L2_spill`**: Suppressing positive `item.lean[p]` on **unmentioned** people (`p` not named on any card in that item — e.g. a `0` Dowser read or Martyr clear pushing someone outside the read upward). **This is the main engine (~75% of all exclusion pressure).**
3. **`L3_base`**: Blending `logit(baseline[p])` back toward `logit(prior[p])` when public deaths/Martyr clears narrow the pool (`FIXED` dead/Martyr-cleared souls stay pinned). *(Moderate secondary effect: `-3.2` pts Demon at `k = 100%`.)*

---

### 1. Playtest `case_73881.jsonl` (exact commit `aa46659b`)

#### Day 3 pre-case decomposition on Odette (Demon)
| Good listener | `prior -> baseline` (`L3`) | Direct items on Odette | Unmentioned spillover (`L2`) | `combine` `shift` (`L1`) | Current `P(Od)` |
|---|---:|---:|---:|---:|---:|
| **Bartholomew** | `0.300 -> 0.445` (`+0.63`) | **`-0.12`** | **`+1.69`** | `-0.58` | `64.0%` |
| **Dorian** | `0.469 -> 0.623` (`+0.63`) | `+1.85` | `+1.65` | `+0.02` | `98.4%` |
| **Jory** | `0.488 -> 0.642` (`+0.63`) | `+2.09` | `+1.89` | `-0.03` | `97.3%` |
| **Lian** | `0.445 -> 0.612` (`+0.68`) | `+1.46` | `+1.57` | `-0.06` | `98.0%` |

Notice **Bartholomew** had zero direct evidence against Odette (`-0.12`); his entire `64%` suspicion came from narrowing (`+0.63` baseline + `+1.69` unmentioned spillover).

#### Day 3 (`All3` suppression -> player case `#139` restores Odette's exclusion)
| `k` cut on all 3 exclusion layers | Bart `pre -> post` (full / cred-scaled) | Dorian `pre -> post` | Jory `pre -> post` | Lian `pre -> post` | Listeners `>= 50%` pre -> post |
|---|---:|---:|---:|---:|---|
| **0% (current)** | `64 -> 79%` / `79%` | `98 -> 97%` | `97 -> 99%` | `98 -> 99%` | 4 -> 4 / 4 |
| **25%** | `49 -> 79%` / `74%` | `97 -> 97%` | `95 -> 99%` | `96 -> 99%` | 3 -> 4 / 4 |
| **50%** | `34 -> 79%` / `67%` | `95 -> 97%` | `91 -> 99%` | `94 -> 99%` | 3 -> 4 / 4 |
| **75%** | `22 -> 79%` / `60%` | `91 -> 97%` | `84 -> 99%` | `90 -> 99%` | 3 -> 4 / 4 |
| **100%** | `13 -> 79%` / `52%` | `85 -> 97%` | `74 -> 99%` | `83 -> 99%` | 3 -> 4 / 4 |

Compared against flat card-weight dampening (`80%` cut only dropped Bart to `51%`), narrowing suppression drops Bart to `34%` at `50%` and `22%` at `75%` — turning your case `#139` from "already `>= 64%`" into a **+45 to +57 point swing** on the one townsperson who hadn't seen Odette walk.

#### Day 2 Pre-Martyr (`seq 757`, 6 living good listeners)
| `k` cut (`All3`) | Mean `P(Odette)` | Mean `P(Bart)` | `P(Od) >= 50%` | Agne / Lian / Dori / Jory `P(Od)` |
|---|---:|---:|---|---|
| **0%** | `64.2%` | `47.3%` | **5/6** | `60 / 59 / 85 / 83%` |
| **25%** | `58.3%` | `43.5%` | **4/6** | `54 / 52 / 82 / 78%` |
| **50%** | `52.2%` | `39.7%` | **2/6** | `47 / 44 / 78 / 74%` |
| **75%** | `46.1%` | `36.0%` | **2/6** | `41 / 37 / 74 / 68%` |
| **100%** | `40.2%` | `32.4%` | **2/6** | `35 / 31 / 69 / 62%` |

Already at **`k = 50%`**, the number of good listeners over 50% on Odette before the Martyr flips from **5/6 down to 2/6** (and **Lian switches `#1` suspect to Fenwick** even at `25%`).

---

### 2. General 10-NPC baseline (`seeds 100000–100004`, Days 2 & 3, 48 listener snapshots)

| Mode & `k` | Demon `pre -> post` (`Delta`) | Demon `>= 50%` | `#1` = evil | **Sheep test** (top innocent `pre -> post`) | Low innocent `pre -> post` |
|---|---|---|---|---|---|
| **`k = 0%`** (current) | `49.3% -> 49.3%` (`+0.0`) | 54% -> 54% | 65% -> 65% | `55.1% -> 55.1%` (`+0.0`, 60%->60%) | `9.5% -> 9.5%` |
| **`L2_spill` only, 50%** | `45.6% -> 49.3%` (`+3.6`) | 46% -> 54% | 65% -> 71% | `48.9% -> 55.1%` (`+6.2`, 46%->60%) | `8.6% -> 9.5%` |
| **`L2_spill` only, 100%** | `41.6% -> 49.3%` (`+7.7`) | 35% -> 54% | 65% -> 69% | `42.7% -> 55.1%` (`+12.5`, 35%->60%) | `7.9% -> 9.5%` |
| **`All3` full restore, 25%** | `46.6% -> 49.3%` (`+2.7`) | 46% -> 54% | 65% -> 69% | `50.8% -> 55.1%` (`+4.4`, 52%->60%) | `8.6% -> 9.5%` |
| **`All3` full restore, 50%** | `43.7% -> 49.3%` (`+5.6`) | 40% -> 54% | 65% -> 71% | `46.4% -> 55.1%` (`+8.7`, 42%->60%) | `7.8% -> 9.5%` |
| **`All3` full restore, 75%** | `40.7% -> 49.3%` (`+8.6`) | 35% -> 54% | 65% -> 69% | `42.1% -> 55.1%` (`+13.0`, 38%->60%) | `7.1% -> 9.5%` |
| **`All3` full restore, 100%** | `37.5% -> 49.3%` (`+11.8`) | 31% -> 54% | 65% -> 69% | `38.1% -> 55.1%` (`+17.1`, 33%->60%) | `6.4% -> 9.5%` |
| **`All3` cred-scaled, 50%** | `43.7% -> 46.6%` (`+2.9`) | 40% -> 46% | 65% -> 71% | `46.4% -> 50.8%` (`+4.4`, 42%->52%) | `7.8% -> 8.6%` |
| **`All3` cred-scaled, 75%** | `40.7% -> 45.2%` (`+4.5`) | 35% -> 42% | 65% -> 69% | `42.1% -> 48.6%` (`+6.4`, 38%->48%) | `7.1% -> 8.2%` |

### Takeaways & recommendation
- **50%–75% narrowing suppression (`All3` or even `L2_spill` + `L3_base`) looks like the sweet spot:** without the player, good NPCs holding `>= 50%` on the Demon drop from **54% down to 35%–40%** (mean `49.3% -> 40.7%–43.7%`), and presenting a targeted exclusion case swings the Demon up by **+5.6 to +8.6 points** (and **+45 to +57 points** for an uninvolved listener like Bartholomew on 73881 Day 3).
- **Important nuance on `All3` full restore vs cred-scaled:** Even `full restore` under narrowing suppression only restores up to the `k = 0%` ceiling (`55.1%` on top innocent, `9.5%` on low innocent) rather than inflating innocent targets past `0%` like card-weight dampening did (`60.7%`). So if `All3` (`k = 0.50–0.75`) is scaled by `Insight` (say dull NPCs suppress `0.75` and sharp NPCs suppress `0.25`) and restored by player cases, you get real room to lead the town without breaking `Connections.combine()` guarantees or turning town into sheep.
- **Caveat / scope:** Both tests were static single-refresh counterfactuals over held items (verified `0.000000` exact at `k = 0%`). Multi-day dynamic playthroughs (where dampened Day 1–2 exclusion changes Day 1–2 nominations and Demon kills) weren't run yet, and the sparse `aa46659b` replay worktree was removed cleanly with zero repo files modified.
_____
ME:
So in this system, what's the mechanism for the player's cases restoring the exclusion? The big picture question there is: what kinds of cases will work, and which ones won't really create any movement?
_____
ARGON:
Analyzed workshop_reasoning_status.md:L1-99

### How the mechanism actually works

In `workshop/connections.gd`, every stored player case already carries two things we need: the **items/cards you linked** (`cs.keys` / `cs.extra`) and the **subject(s) your premise argues about** (`cs.targets`). Premise centring already uses this to give *brought* cards full weight on `cs.targets` and 1/3 weight on bystanders.

Limiting narrowing is the mirror image on **already-held cards**:

1. **In standing belief (before your case):**
   - **Direct evidence stays at 100%** — any card's lean on a person it actually *names* (sightings, Seer/Archivist/Rumormonger targets, caught lies, and direct clears like Dowser `0` on the people inside the group).
   - **Unmentioned spillover (`L2`) is suppressed by `k`** (e.g. `50%–75%`, optionally scaled by `Insight`) — when Fenwick's `0` clears `{Dorian, Hollis, Jory}`, listeners still clear those three, but only take `25%–50%` of the automatic upward push onto unmentioned people like Odette or Greta.
   - Optionally, **death/public-clear baseline narrowing (`L3`)** is also softened toward `prior` (dead/Martyr-cleared souls stay pinned good, but survivors don't automatically jump from `33% -> 62%` just from counting bodies).
2. **When you present a case naming `target` (`"X is evil"` / `"X is the Demon"`):**
   - For every clearing/narrowing card **you actually linked into the case** (including cards inside linked `"Y is good"` or `"Supporting evidence"` sub-premises), the listener **restores that item's suppressed spillover onto `cs.targets`** — either up to `1.0` or scaled by `player_credibility * fade` (capped at `1.0`, so it never double-counts or exceeds the true solver value).
   - If the case cites death/Martyr/execution cards (or clears), it can similarly restore the suppressed `L3` baseline narrowing on `cs.targets`.
   - Because the Test juror (`Connections.judge_for_profile`) runs the same model, **the `"No New Info"` warning disappears whenever your linked clears actually narrow onto your target.**

---

### What kinds of cases WILL create movement

- **Exclusion / world-building cases using public cards (even 100% public ones):**
  Linking Fenwick's public `0` + Agnes's Martyr clear + Lian's Clerk pair into *"Odette is evil"* now visibly moves undecided listeners (like Bartholomew in `73881`, `34% -> 67–79%`), because you are supplying the connection they didn't make on their own: *"these clears leave Odette."*
- **Combining clears with a moderate direct clue:**
  A pair reading (`{Odette, Bart}`) or a single sighting plus the cards that clear the other candidates gets **both** the existing joint-interaction lift *and* the restored spillover onto the remaining suspect.
- **Interlinked `"Y is good"` -> `"X is evil"` boards:**
  Right now (`docs/workshop_reasoning_status.md` §5), sub-premises mostly just organize cards. Under narrowing restoration, building a `"these people are clear"` branch feeding into `"X is evil"` becomes the exact mechanical way to present a process-of-elimination argument.
- **Persuading fence-sitters and lower-Insight NPCs:**
  Listeners without firsthand evidence on the target (or duller listeners if `k` scales with `Insight`) have the most suppressed spillover to unlock, so your case genuinely leads the undecided middle instead of preaching to people who already saw the Demon walk.

---

### What kinds of cases WON'T move much (and why that's the trade-off)

- **Re-presenting a single already-public *direct* accusation** (e.g., only linking *"Lian saw Odette out"* into *"Odette is evil"* after Lian already announced it):
  Because direct leans on named people stay at `100%`, listeners already counted Lian's sighting against Odette. Unless the sighting was private or you pair it with another card (a contradicting alibi, a second sighting, or clears that narrow the field), it will still read as `"No New Info"`.
  - *(Design check: this is the sharpest difference from your flat card-weight dampening idea. Narrowing suppression rewards **connecting clears/elimination onto a suspect**, not merely reminding town of a single public ping.)*
- **Standalone `"X is good"` cases built from already-public direct clears of X:**
  Direct clearing leans on named people aren't suppressed, so re-citing Fenwick's public `0` to argue *"Dorian is good"* won't move standing suspicion much (though it still works with private info, or to steer protection preference, or as a branch feeding into *"Y is evil"*).
- **Framing an actually-cleared innocent (anti-sheep guard):**
  Even if you link four strong clears of other people into *"Hollis is evil"*, Hollis's own direct clears stay at `100%` (in our 5-game probe, arguing exclusion onto a cleared/low-suspicion innocent only moved them `7.8% -> 8.6–9.5%`).
- **Dumping irrelevant cards into a case:**
  Cards that don't actually narrow the pool onto `target` have `~0` suppressed spillover on `target`, so linking them restores nothing.
- **Listeners who already have strong direct evidence on the target:**
  If Dorian and Lian personally saw Odette out at night, they're already at `83–95%`; your case backs them up rather than flipping them, while flipping the rest of the room (`Bart` and other uninvolved voters).

---

### The design choice in one sentence

- **Narrowing suppression** makes *elimination and world-building* ("these clears leave X") the player's job while keeping NPCs sharp on *direct* clues ("I saw X out", "the Seer pinged X") and naturally preventing sheep behaviour.
- If you *also* want single-card public direct reminders to move people, you'd need a small dose of card dampening (or recency-weighted belief) on top — otherwise narrowing suppression alone is a very clean fit for the Workshop's "connect the board" loop.
_____
ME: Okay, nice. Other big question is how much of a structural change is this? We talking significant architecture work, or something relatively contained?
_____
ARGON:
Analyzed profile_judge.gd:L1-90
Analyzed connections.gd:L1345-1430

It's **relatively contained — not a major architecture rewrite.** Think **1–2 days of focused implementation plus balance/test fallout**, rather than a multi-week rework.

### What DOESN'T need to change (the heavy stuff is untouched)
- **Zero C# solver changes:** `CaseEvalKernel`, `LiveActivity`, `Solver`, universe enumeration, and all `judge_key` caches stay completely untouched — this operates purely on the log-odds outputs `Connections.refresh()` already computes.
- **Zero Workshop UI / save-format changes:** Stored cases already track `cards`, `targets`, `presenter`, `weight`, and `day`.
- **Zero Test juror (`profile_judge.gd`) plumbing:** Because the Test juror and `"No New Info"` town note already run through `Shared.evaluate -> Connections.refresh()`, they pick up the new behaviour automatically.

### Exact files that would change
1. **`workshop/connections.gd`** (~60–100 lines — the entire core):
   - Add a `_named_people(item, by_id)` helper to separate direct leans from unmentioned spillover (`L2`).
   - Apply spillover suppression in `refresh()` **after** storing raw `values[it.key]` (the exact same pattern `premise_centring` already uses on lines 1259–1277, so `core()` and `cases()` interaction math never gets false interactions).
   - Restore suppressed spillover (and optional `L3` baseline narrowing) on `cs.targets` for items cited in stored cases, capped at `1.0` so multiple cases never double-count.
   - Mirror the same logic in `_drop_card_fixed_core()` so `ReasonAttribution` and `cache_verify` stay exact.
2. **`sim/tuning.gd`** (+ `tuning_catalogue.md`): 1–3 new constants (e.g., spillover cut, optional Insight range, optional `L3` baseline cut).
3. **`game/workshop_why.gd`** (~15–25 lines): Keep the debug breakdown aligned with `Connections.refresh()`.
4. **Docs & tests:** `docs/belief_model.md`, `docs/workshop_reasoning_status.md`, new unit checks in `tools/test_connections.gd`, and a **Linux golden re-baseline**.

### Where the real effort & design calls actually sit
The code itself is small; the careful work is in three places:
1. **Balance & test fallout (the biggest time sink):** Because this intentionally lowers standalone NPC certainty, it moves every golden seed and may nudge existing belief/tutorial tests (like whether Dorian still hangs reliably on Day 3 of the tutorial, or whether passive towns stall out too often on a 30-game sweep).
2. **Defining `_named_people()` cleanly on group/area readings:** Straightforward for sightings, Seer/Archivist/Clerk/Dowser/Rumormonger, and alibis; needs an explicit call for block-wide readings like Lamplighter (`"1 walked on the Docks"` — are Docks residents "named" or not?).
3. **Player-only vs general rule + `premise_centring` interaction:**
   - Guardrail check: should an **NPC nominator's** cited clearing cards also restore exclusion on their nominee (scaled by `npc_trust`), keeping the mechanic general rather than player-only?
   - Make sure spillover suppression doesn't awkwardly double-multiply with `premise_centring`'s `0.33` bystander share on brought cards.

*(Ownership note: this is squarely in **Lantern's** lane for `workshop/connections.gd`, with **Quill** checking the Test juror / `"No New Info"` feel and an overnight balance sweep before committing to exact tuning numbers.)*
_____
ME:For sure, will wait for the Claudes to get back before committing, but do you think you could build a prototype on a new branch to do some preliminary testing? Like 20 games on main passive/bot and 20 games on prototype passive/bot. Maybe more depending on the time estimate

_____
ARGON:
Ran fetch and read both sweep_report.md results
Ran compare main vs prototype sweep metrics and paired flips · Exited with code 1
Ran compare main vs prototype sweep reports and paired outcomes · Exited with code 1
Ran compare main vs prototype sweep reports and paired outcomes
Ran analyze nominations, player cases, and day-by-day hangings across sweeps · Exited with code 1
Ran extract detailed sweep breakdown for main vs prototype
Ran compare single-evidence impact tables between main and prototype

Both 80-game sweeps finished cleanly (`0` crashes, `0` stuck games, `0` engine errors on both runs; 10-NPC dynamic scripts, paired on seeds `100000–100039`).

### Headline takeaway
- **The mechanic behaved cleanly with zero stall or sheep behaviour**, and it cut standalone exclusion spillover roughly in half on every clearing/group gift (`Dowser`, `Surveyor`, `Gravedigger`, `Rumormonger`, `Confessor`) while leaving direct accusations (`Archivist`) intact.
- **Win rates were essentially flat within 40-game noise:** passive good wins nudged `22.5% -> 20.0%`, bot good wins `55.0% -> 52.5%`, keeping the paired bot-over-passive edge identical at **`+32.5%`** on both branches (`15–2` vs `16–3` on paired seeds).
- **Important context for why the bot's edge didn't widen:**
  1. On dynamic 10-NPC scripts, passive town is already only winning **22.5%** on `main` (so there isn't a huge runaway passive win rate to compress).
  2. The autoplay bot (`tools/analyst.gd`) rarely links unrelated clearing cards (`Dowser 0`, `Gravedigger`, `Martyr`) into an `"X is evil"` case — it filters by `_bears_on(target)` plus at most one cross-check partner — so the bot barely taps the restored spillover a human building an exclusion board would unlock.
  3. Because the prototype also restored exclusion for **NPC nominators** (general rule), evil nominations on good targets carried slightly more often (`9.7% -> 12.1%` bot, `22.1% -> 25.7%` passive).

---

### Side-by-side: `main` (`41e0535b`) vs `mock/narrowing-suppression` (`9fdb20ee`)

| Metric (n = 40 paired seeds / cell) | `main` Passive | `proto` Passive | `main` Bot (`1.0`) | `proto` Bot (`1.0`) |
|---|---:|---:|---:|---:|
| **Good wins (95% CI)** | **22.5%** (9/40) | **20.0%** (8/40) | **55.0%** (22/40) | **52.5%** (21/40) |
| **Avg days** | 5.08 | 4.90 | 4.45 | 4.60 |
| **Wrongful exec / game** | 1.45 | 1.60 | 1.10 | 1.18 |
| **Evil exec / game** | 1.07 | 1.02 | 1.70 | 1.70 |
| **Good walkers hanged / game** | 0.35 | **0.25** | 0.20 | **0.17** |
| **Nominations / game** | 11.75 | **10.22** | 9.80 | 9.62 |
| **No-exec meetings / game** | 2.55 | 2.27 | 1.65 | 1.73 |
| **Unanimous votes** (sheep check) | 9.6% | 9.3% | 11.9% | 13.1% |
| **Only-nominator votes** | 36.2% | **39.6%** | 23.8% | 24.6% |
| **Evil noms on good targets hanged** | 22.1% | 25.7% | 9.7% | 12.1% |
| **Player noms (hang evil / hang good)** | — | — | 2.95 (`1.25 / 0.53`) | 3.05 (`1.27 / 0.47`) |

- **Paired bot vs passive (within each run):**
  - `main`: bot won / passive lost **15** (37.5%), passive won / bot lost **2** (5.0%), both won **7**, both lost **16**.
  - `proto`: bot won / passive lost **16** (40.0%), passive won / bot lost **3** (7.5%), both won **5**, both lost **16**.
- **Paired `main` vs `proto` flips (same mode, same 40 seeds):**
  - Passive: `both_win=7`, `main_only=2`, `proto_only=1`, `both_lose=30` (very tight!).
  - Bot: `both_win=14`, `main_only=8`, `proto_only=7`, `both_lose=11`.

---

### Evidence impact (what actually moved inside NPC minds)

Positive log-odds pushes (`|lean| >= 0.05` across all 80 games per run) show the narrowing suppression hitting the exact roles intended without blunting direct readings:

| Evidence kind | `main` mean `+` on evil / good | `proto` mean `+` on evil / good | Change |
|---|---|---|---|
| **Dowser** | `+0.35` / `+0.29` (`n = 1903`) | **`+0.19` / `+0.17`** (`n = 1459`) | ~45% cut in spillover |
| **Surveyor** | `+0.35` / `+0.31` (`n = 6683`) | **`+0.22` / `+0.17`** (`n = 6264`) | ~40% cut in spillover |
| **Gravedigger** | `+0.21` / `+0.18` (`n = 955`) | **`+0.10` / `+0.10`** (`n = 974`) | ~50% cut in spillover |
| **Rumormonger** | `+0.17` / `+0.16` (`n = 7765`) | **`+0.10` / `+0.10`** (`n = 7142`) | ~40% cut in spillover |
| **Confessor** | `+0.18` / `+0.17` (`n = 1999`) | **`+0.10` / `+0.10`** (`n = 1630`) | ~45% cut in spillover |
| **Archivist** (direct pair) | `+0.68` / `+0.58` (`n = 9063`) | `+0.64` / `+0.59` (`n = 8998`) | Essentially untouched |

---

### What's preserved for Lantern & Michael
- **Prototype branch:** `mock/narrowing-suppression` (`9fdb20ee`, push-only throwaway, never to merge).
- **Results branches on origin:** `sweep-results/run-48426808454` (`main`) and `sweep-results/run-48426812647` (`proto`).
- **Key design question for Lantern when Claudes return:** If we want **player presentations** (and not evil NPC nominations) to feel noticeably stronger on public boards, the two levers to test next are (1) whether **only** `presenter == "player"` (or full `1.0` restore rather than `cs.weight` ~0.45) should restore exclusion, and (2) whether `L2` spillover should cut a bit harder (`0.75`–`0.85` flat) while keeping `test_connections`'s sub-additivity (`sum ~1.8–1.9` out of `2.0` evil) intentionally documented as "unaccounted evil until narrowed".