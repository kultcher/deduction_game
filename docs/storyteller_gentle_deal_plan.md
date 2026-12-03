# Storyteller Phase 1: Gentle Deal Curation Plan

**Status:** Implementation plan for review (Michael -> Vicar / Beadle / Bailiff)  
**Baseline commit:** `6ef6d2444a6b8ff1ee2af30b39aa99f00f3f7836`  
**Related docs:** `docs/design/storyteller.md`, `sim/world.gd`, `sim/script_def.gd`, `sim/evil.gd`, `sim/role_def.gd`

## Design Philosophy & Guardrails

The Gentle Deal Curator is **Phase 1** of the Storyteller. Its goal is to quietly weed out lopsided, frontloaded, or dead-end deals while preserving natural variety and preventing players from meta-reading setup rules.

- **Gentle, soft-scored sampling (no new hard bans):** Generate a small batch of legal candidate deals (default `N = 10`) that already satisfy existing `ScriptDef.DRAW_RULES`, `ScriptDef.DEAL_RULES`, `ScriptDef.PLACEMENT_RULES`, and any custom forced roles/bluffs/burdens. Score each candidate using lightweight game-logic heuristics and pick via **weighted randomness** (temperature-scaled softmax or top-K weighted draw) using the world's seeded RNG stream.
- **Zero solver calls at setup:** All scoring reads `ScriptDef.tags_of()`, `RoleDef` flags (`is_ongoing_info()`, `marked_registers`, `night_walk`), and NPC `home_block` metadata. Setup overhead stays under 1 ms.
- **No personality-to-role typing:** Never score role placement against NPC personality traits (`confidence`, `insight`, etc.), so players cannot meta-read roles from cast archetypes.
- **Respect custom games & scripted cases:** Custom forced roles, forced bluffs, forced burdens (`ScriptDef.forced_in()`), and `ScriptedCase.apply_roles()` always take precedence; the Curator only scores the remaining flexible slots.
- **Feature-flag & clean RNG isolation:** Gate behind a `Tuning.Setup` toggle (or Storyteller mode) and run candidate sampling on a dedicated sub-RNG seeded from `w.seed_value` so turning curation on/off or adjusting candidate count is deterministic and easy to A/B test.

## Architecture & Integration Points

Create a new pure-simulation module `sim/storyteller_deal.gd` (plus its `.uid` file) called from `sim/world.gd` during `setup()`.

### Proposed Call Flow in `sim/world.gd`
Currently, `World._setup()` calls `_assign_roles()`, `_assign_relationships()`, and `_assign_secret_mod()`. When `Tuning.Setup.STORYTELLER_CURATE_DEAL` (default `false` on prototype) is enabled, `StorytellerDeal.curate_setup(self)` runs on a dedicated sub-RNG (`hash([seed_value, n_npcs, "storyteller_deal"])`):

1. **Stage 1 (Town & Minion Bag):** Sample `10` legal `(good, mins, demon)` bags passing `ScriptDef.DRAW_RULES` and `ScriptDef.deal_ok()`. Exclude `executor` (conditional one-shot) from ongoing-info counts.
2. **Stage 2 (Burden & Holder Role):** Immediately after bag curation, pick legal `(burden_kind, holder_role)` respecting `ScriptDef.PLACEMENT_RULES` and `ScriptDef.deal_ok(..., burden_kind)` (so Unrequited is ineligible on max-walker bags unless forced, avoiding post-bag redraws). Score each burden by the mean score of its legal holder roles.
3. **Stage 3 (Evil Bluff Pool):** Sample `8` legal bluff pools of size `maxi(3, evil_count + 1)` from out-of-play `sc.town` (respecting `sc.forced_bluffs`).
4. **Stage 4 (Map Seating & Unrequited Beloved):** Sample `8` permutations of `npcs` for seating (scoring Evil `home_block` clustering; zero personality typing), run `ScriptedCase.apply_roles`, `setup_world`, and `_assign_relationships()`, then place the Stage 2 burden (choosing Unrequited's `beloved` via cross-block preference once `home_block`s are set).
5. **Companion Evil AI Hook (Separate Follow-Up):** Keep `Evil.make_plan()` untouched until Augur bluffing is tuned (`BACKLOG.md`).

## Scoring Specification (4 Stages)

All weights below are initial starting points to live in `sim/tuning.gd` (`Tuning.Storyteller` or `Tuning.Setup`) and be tuned via 100+ seed distribution sweeps. Keep scores additive around a neutral baseline (`10.0`), clamped above a small positive floor (e.g. `0.5`) so even quirky deals remain legally possible.

### Stage 1: Town & Minion Bag (`curate_bag`)
Generate `10` legal `(good, mins, demon)` candidates passing `DRAW_RULES` and `ScriptDef.deal_ok()`.

| Signal | Check (using `ScriptDef.tags_of` & `RoleDef`) | Gentle Weight | Rationale |
|---|---|---:|---|
| **Ongoing info floor** | Count roles where `C.role_def(r).is_ongoing_info()` is true. Penalize `< 3` in 10-NPC towns (`< 2` in 7-NPC towns). | `-3.0` if below floor (`-5.0` if `<= 1`) | Prevents frontloaded cases that dry up after Day 1 kills/hangings. |
| **Heavy evil-ID stack** | Count roles tagged `evil_id` or `demon_id`. Penalize `>= 4` in 10-NPC towns (`>= 3` in 7-NPC). | `-2.5` per excess | Prevents Day 2 town steamrolls. |
| **Passive / protection stack** | Count roles with no `first_night_info` and no `ongoing_info`. Penalize `>= 4` in 10-NPC (`>= 3` in 7-NPC). | `-2.0` per excess | Keeps enough active leads on the board. |
| **Dead-role synergy: Sexton** | If `"sexton"` is in `good`, check whether at least one dealt Minion strongly cares about suppression (`poisoner`, `scion`, `revenant`, `brute`). | `-2.0` if no active Minion target | Avoids dealing a Sexton whose bell has little leverage. |
| **Dead-role synergy: Medium** | If `"medium"` is in `good`, check count of ongoing/night-info roles that can die with unshared info. | `-1.5` if `< 2` | Ensures Medium has meaningful dead leads to recover. |
| **Misinformation baseline** | Mild bonus when at least one misinformation source (e.g. `poisoner` in `mins`, or `delusional`/`marked` eligible on script) is available. | `+1.0` | Keeps puzzles from becoming purely mechanical solves. |

### Stage 2: Evil Bluff Pool (`curate_bluffs`)
Generate `8` candidate bluff pools of size `maxi(3, evil_count + 1)` from out-of-play `sc.town` roles (respecting `sc.forced_bluffs`).

| Signal | Check | Gentle Weight | Rationale |
|---|---|---:|---|
| **Active info bluff** | At least 1 bluff in `C.INFO_ROLES` (preferring ongoing or high-impact roles). | `+2.5` (or `-3.0` if `0`) | Lets Evil project pressure and steer meetings. |
| **Quiet / safe bluff** | At least 1 non-ongoing or lower-profile bluff (e.g. start-info or utility) alongside an active one. | `+1.5` | Supports cautious Demon/Scion blending. |
| **Walker cover** | If Evil has any night-walking role (walking Demon, `poisoner`, `brute`), at least 1 bluff has `"night_walker"` tag. | `+2.5` (or `-2.5` if `0`) | Gives evil walkers a credible cover story if spotted out. |
| **Avoid bricked pools** | Count bluffs without `generate_bluff_reading` (`sexton`, `veteran`, `warden`). Penalize if `>= 2` of the pool are unbluffable/thin. | `-2.5` per excess | Prevents handing Evil a dead bluff kit (shrinks naturally as those bluffs are built). |

### Stage 3: Light-Touch Map & Seating (`curate_seating`)
Sample `8` candidate permutations of `npcs` for assigning `(demon, minions, good)`.

| Signal | Check | Gentle Weight | Rationale |
|---|---|---:|---|
| **Evil home-block clustering** | Check `home_block` of all Evil NPCs. Penalize if **all** Evil NPCs share the same block; mild penalty if 2 of 2 share on a 7-NPC town. | `-4.0` if all Evil on 1 block | Prevents single-Surveyor or single-Monitor Day 1 blowouts. |
| **No trait typing** | Explicitly excluded. | `0.0` | Preserves zero meta-readability from cast personalities. |

### Stage 2: Burden & Holder Role (`_curate_burden_and_role`)
Runs immediately after Stage 1, evaluating legal `(burden_kind, holder_role)` tuples that pass `ScriptDef.PLACEMENT_RULES`, `ScriptDef.deal_ok(..., burden_kind)`, and `sc.forced_in(sc.secrets)`. Unrequited's cross-block `beloved` pick runs in Stage 4 after seating assigns `home_block`s.

| Burden | Signal | Gentle Weight | Rationale |
|---|---|---:|---|
| **Delusional** | Protective only: neutral (`0.0`) on info roles when `>= 3` ongoing info or limited info when `<= 2`. **If `<= 2` (info-light town), penalize placing Delusional on an ongoing info role (`-3.5`)**. Penalize non-info roles (`-2.5`). | Conditional (see left) | Michael's guardrail: protect thin-info towns from Delusional without artificially boosting Delusional frequency in rich towns. |
| **Marked** | Count dealt town roles with `marked_registers == true` (excluding the candidate holder themselves). If `< 2` readers exist on the script/deal, strongly down-weight selecting Marked (`-4.0`); if `0` readers can read the candidate, disallow/penalize (`-6.0`). Prefer high-value roles (Warden, Gravedigger, Seer, Confessor: `+1.5`) and slight bump for night-walkers (`+0.5`). | Conditional (see left) | Matches `docs/design/storyteller.md` Marked guidance; avoids invisible Marked deals. |
| **Ill-Omened** | Prefer night-walkers or secretive/high-value roles that naturally attract nomination pressure. | `+1.5` | Makes the forced nomination claim and execution dilemma actually fire. |
| **Unrequited** | Prefer picking a `beloved` whose `home_block != holder.home_block`. | `+2.5` (`-2.5` if same block) | Ensures nightly visits actually cross blocks and generate sightings. |
| **Misinformation cap** | If `poisoner` is in `mins` AND town ongoing info is `<= 2`, mildly down-weight `delusional` in favor of `marked` / `unrequited` / `ill_omened`. | `-2.0` | Prevents Poisoner + Delusional stacking on thin-info bags. |

## Verification & Testing Plan

1. **Determinism & golden:** Because `curate_*` changes deals, Phase 1 is **golden-moving** once turned on by default. Keep a toggle (`Tuning.Setup.STORYTELLER_CURATE_DEAL`) so tests can verify both off (zero-drift against pre-curation baseline) and on (Linux `--tol 0` re-baseline via Bailiff).
2. **Distribution sanity probe (`tools/test_storyteller_deal.gd`):** Run 200 seeds (both 7-NPC and 10-NPC, Default script + custom scripts with forced roles/bluffs/burdens) and verify:
   - 100% pass `DRAW_RULES`, `DEAL_RULES`, `PLACEMENT_RULES`, and custom forced constraints.
   - Sharp drop in: `< 3` ongoing-info bags (10-NPC), Delusional on ongoing info in thin towns, Marked with `< 2` readers, all-Evil-on-same-block deals, and 0-walker bluff pools for walking Evil.
   - Variety check: confirm no role, burden, or cast member becomes deterministic/locked out (Shannon entropy / non-zero appearance of edge cases).
3. **Evil bluff assignment follow-up:** If paired with `Evil.make_plan()` smart assignment, verify `test_evil_*` suites pass and check bluff-switch/double-claim interactions.

## Notes for Later Phases (Turn-by-Turn Storyteller Roadmap)

Record these requirements in `docs/design/storyteller.md` for the full turn-by-turn Storyteller (Phase 2+):

1. **Hybrid "Who Is Winning" Lean Signal (Nights 1 and 2):**
   - Primary signal remains living good NPCs' combined suspicion (as settled Nov 29; never reads player guesses or private notes).
   - Add a **single neutral `CaseEval` / `Connections` check on the public record** once at the start of Nights 1 and 2 as a guardrail: if NPC suspicion looks safe for Evil, but the public-record solver already pins the Demon in the top 1 to 2 spots ("sleeping town" scenario), veto the "lean good" nudge and stay neutral.
2. **Player-Set Storyteller Difficulty / Lean Mode:**
   - Expose a case-setup / Settings option (defaulting to **Balanced / Dramatic**, the standard lean design in `storyteller.md`).
   - Allow players to opt into **Good-Friendly** (Storyteller leans good at every opportunity) or **Evil-Friendly / Ruthless** (Storyteller leans evil at every turn). This aligns cleanly with Michael's 3-way bot test harness (`no Storyteller` / `always evil` / `always good`).
3. **Drama Tracker for the End-of-Game Reveal:**
   - Have the Storyteller record a lightweight structured log of **turning points and big shifts** throughout the case (e.g., a major suspicion swing on the Demon, a key revelation or counter-claim, a pivotal Marked/Delusional misdirect that steered a hanging, a clutch Warden/Veteran/Martyr save, or a dramatic late-game flip).
   - Surface the top 3 to 5 beats in the **end-of-game Grim Reveal** (`docs/design/grim_reveal.md`) as a short narrative recap of how the case unfolded, without spoiling or lecturing about Storyteller mechanics mid-game.
