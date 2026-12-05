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
Currently, `World._setup()` calls `_assign_roles()`, `_assign_relationships()`, and `_assign_secret_mod()`. When `Tuning.Setup.STORYTELLER_CURATE_DEAL` (default `false` on prototype) is enabled, `StorytellerDeal.curate_setup(self)` runs on a dedicated sub-RNG (`hash([seed_value, n_npcs, "storyteller_deal"])`) in a **Challenge-First** pipeline:

1. **Stage 1 (Set Challenge — Burden, Demon, Minions):** Draw the Burden uniformly from eligible script burdens (`>= 2` legal holder roles in `sc.town` via `ScriptDef.placement_allows`, or `forced`), draw the Demon uniformly (respecting `forced`), and draw the Minion(s) uniformly (respecting `forced`). Fixing the challenge up front keeps burden frequencies uniform (~25% each) and lets Stage 2 shape the town bag around it.
2. **Stage 2 (Town Bag conditioned on Challenge):** Sample `10` legal `good` town bags passing `ScriptDef.DRAW_RULES`, `ScriptDef.deal_ok(good + mins, n_npcs, burden)` (so Unrequited's walker-band cap is satisfied without post-bag redraws), and `>= 2` legal holder roles for the chosen burden. Exclude `executor` (conditional one-shot) from ongoing-info counts. Apply protective guards for thin Delusional towns and low-reader Marked towns.
3. **Stage 3 (Evil Bluff Pool):** Sample `8` legal bluff pools of size `maxi(3, evil_count + 1)` from out-of-play `sc.town` (respecting `sc.forced_bluffs`).
4. **Stage 4 (Map Seating, Random Burden Holder & Unrequited Beloved):** Sample `8` permutations of `npcs` for seating (scoring Evil `home_block` clustering; zero personality typing), run `ScriptedCase.apply_roles`, `setup_world`, and `_assign_relationships()`, place the Stage 1 burden on a **uniformly random legal holder** (holder curation is intentionally deferred to Storyteller Phase 2), and choose Unrequited's `beloved` via cross-block preference once `home_block`s are set.
5. **Companion Evil AI Hook (Separate Follow-Up):** Keep `Evil.make_plan()` untouched until Augur bluffing is tuned (`BACKLOG.md`).

## Scoring Specification (Challenge-First Stages)

All weights below live in `sim/tuning.gd` (`class Storyteller`) and are tuned via 100+ seed distribution sweeps. Scores are additive around a neutral baseline (`10.0`), clamped above a small positive floor (`0.5`) so even quirky deals remain legally possible.

### Stage 2: Town Bag (`_curate_town_bag`, conditioned on Challenge)
Generate `10` legal `good` town candidates passing `DRAW_RULES`, `ScriptDef.deal_ok(..., burden)`, and `>= 2` legal holder roles for the chosen burden.

| Signal | Check (using `ScriptDef.tags_of` & `RoleDef`) | Gentle Weight | Rationale |
|---|---|---:|---|
| **Ongoing info floor** | Count roles where `StorytellerDeal.is_curated_ongoing_info(r)` is true (excludes `executor`). Penalize `< 3` in 10-NPC towns (`< 2` in 7-NPC towns). | `-3.0` if below floor (`-5.0` if `<= 1` / `0`) | Prevents frontloaded cases that dry up after Day 1 kills/hangings. |
| **Heavy evil-ID stack** | Count live evil-identifiers: roles tagged `evil_id` or `demon_id`, except the posthumous ones below. Penalize `>= 4` in 10-NPC towns (`>= 3` in 7-NPC). | `-2.5` per excess | Prevents Day 2 town steamrolls. |
| **Posthumous evil-ID pair** | Roles tagged both `evil_id` and `targeted_role_id` (Executor, Gravedigger) learn a dead person's role: a different play pattern that rarely reaches the Demon, so they're a pool of their own (Michael, Dec 4). Penalize when both are dealt. | `-1.0` (`POSTHUMOUS_EVIL_ID_EXCESS`) | Keeps two posthumous readers from crowding one town, without holding either back much. |
| **Passive / protection stack** | Count roles with no `first_night_info` and no curated ongoing info. Penalize `>= 4` in 10-NPC (`>= 3` in 7-NPC). | `-2.0` per excess | Keeps enough active leads on the board. |
| **Dead-role synergy: Sexton** | If `"sexton"` is in `good`, check whether at least one dealt Minion strongly cares about suppression (`poisoner`, `scion`, `revenant`, `brute`). | `-2.0` if no active Minion target | Avoids dealing a Sexton whose bell has little leverage. |
| **Dead-role synergy: Medium** | If `"medium"` is in `good`, check count of ongoing/night-info roles that can die with unshared info. | `-1.5` if `< 2` | Ensures Medium has meaningful dead leads to recover. |
| **Delusional thin-town guard** | Protective only: if `burden == "delusional"` and `ongoing_cnt < floor_need`, penalize the thin town (`-3.5`); if `"poisoner"` is also in `mins`, penalize an additional `-1.0` (was `-2.0` until Dec 4: Michael asked to hold the Poisoner back less). Neutral (`0.0`) on normal/rich info bags. | `-3.5` (`-4.5` w/ Poisoner) | Protects thin-info towns from Delusional (and Poisoner + Delusional stacking) without inflating Delusional frequency. |
| **Marked reader guard** | If `burden == "marked"`, count dealt `good` roles with `marked_registers == true`. | `-6.0` if `0`; `-4.0` if `1` | Avoids invisible Marked deals without starving Marked's overall deal share. |

### Stage 3: Evil Bluff Pool (`_curate_bluffs`)
Generate `8` candidate bluff pools of size `maxi(3, evil_count + 1)` from out-of-play `sc.town` roles (respecting `sc.forced_bluffs`).

| Signal | Check | Gentle Weight | Rationale |
|---|---|---:|---|
| **Active info bluff** | At least 1 bluff in `C.INFO_ROLES` (preferring ongoing or high-impact roles). | `+2.5` (or `-3.0` if `0`) | Lets Evil project pressure and steer meetings. |
| **Quiet / safe bluff** | At least 1 non-ongoing or lower-profile bluff (e.g. start-info or utility) alongside an active one. | `+1.5` | Supports cautious Demon/Scion blending. |
| **Walker cover** | If Evil has any night-walking role (walking Demon, `poisoner`, `brute`), at least 1 bluff has `"night_walker"` tag. | `+2.5` (or `-2.5` if `0`) | Gives evil walkers a credible cover story if spotted out. |
| **Avoid bricked pools** | Count bluffs without `generate_bluff_reading` (`sexton`, `veteran`, `warden`). Penalize if `>= 2` of the pool are unbluffable/thin. | `-2.5` per excess | Prevents handing Evil a dead bluff kit (shrinks naturally as those bluffs are built). |

### Stage 4: Light-Touch Map Seating, Random Burden Holder & Beloved (`_curate_seating_and_place_burden`)
Sample `8` candidate permutations of `npcs` for assigning `(demon, minions, good)`. Place the Stage 1 burden on a uniformly random legal good holder (specific holder role selection is deferred to Storyteller Phase 2), and if `burden == "unrequited"`, softmax-score candidate `beloved` targets by `home_block`.

| Signal | Check | Gentle Weight | Rationale |
|---|---|---:|---|
| **Evil home-block clustering** | Check `home_block` of all Evil NPCs. Penalize if **all** Evil NPCs share the same block; mild penalty if 2 of 2 share on a 7-NPC town. | `-4.0` (10-NPC) / `-2.5` (7-NPC) | Prevents single-Surveyor or single-Monitor Day 1 blowouts. |
| **Unrequited beloved block** | Score candidate `beloved` (`!= holder`) by `home_block` vs `holder.home_block`. | `+2.5` cross-block / `-2.5` same-block | Ensures nightly visits cross blocks and generate sightings. |
| **No trait typing** | Explicitly excluded. | `0.0` | Preserves zero meta-readability from cast personalities. |

## Verification & Testing Plan

1. **Determinism & golden:** Because `curate_*` changes deals, Phase 1 is **golden-moving** once turned on by default. Keep a toggle (`Tuning.Setup.STORYTELLER_CURATE_DEAL`) so tests can verify both off (zero-drift against pre-curation baseline) and on (Linux `--tol 0` re-baseline via Bailiff).
2. **Distribution sanity probe (`tools/test_storyteller_deal.gd`):** Run 200 seeds (both 7-NPC and 10-NPC, Default script + custom scripts with forced roles/bluffs/burdens) and verify:
   - 100% pass `DRAW_RULES`, `DEAL_RULES`, `PLACEMENT_RULES`, and custom forced constraints.
   - Sharp drop in: `< 3` ongoing-info bags (10-NPC), Delusional on ongoing info in thin towns, Marked with `< 2` readers, all-Evil-on-same-block deals, and 0-walker bluff pools for walking Evil.
   - Variety check: confirm no role, burden, or cast member becomes deterministic/locked out (Shannon entropy / non-zero appearance of edge cases).
3. **Evil bluff assignment follow-up:** If paired with `Evil.make_plan()` smart assignment, verify `test_evil_*` suites pass and check bluff-switch/double-claim interactions.

## Notes for Later Phases (Turn-by-Turn Storyteller Roadmap)

Record these requirements in `docs/design/storyteller.md` for the full turn-by-turn Storyteller (Phase 2+):

1. **Lean signal (Nights 0 to 2):** the living good NPCs' combined suspicion, with the player's public cases feeding it (Michael, Nov 29 and Dec 4). **No solver veto:** the earlier idea of a nightly public-record solver check overriding the town's view isn't taken up (Michael, Dec 4).
2. **Player-Set Storyteller Difficulty / Lean Mode:**
   - Expose a case-setup / Settings option (defaulting to **Balanced / Dramatic**, the standard lean design in `storyteller.md`).
   - Allow players to opt into **Good-Friendly** (Storyteller leans good at every opportunity) or **Evil-Friendly / Ruthless** (Storyteller leans evil at every turn). This aligns cleanly with Michael's 3-way bot test harness (`no Storyteller` / `always evil` / `always good`).
3. **Drama tracker, for the reveal** (Michael, Dec 4; `docs/design/storyteller.md`):
   - The Storyteller keeps track of the choices it made and flags the ones that created interesting play, so those moments can go into the grim reveal (`docs/design/grim_reveal.md`).
   - This isn't the Storyteller explaining its decisions (rule 5 in `storyteller.md` stands); it's picking out the good moments.
