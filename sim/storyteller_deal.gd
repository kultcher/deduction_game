## The deal (Storyteller Phase 1, `docs/storyteller_gentle_deal_plan.md`): every case is dealt
## here (Michael, Dec 6: the only deal path; the pre-Storyteller dealer is gone).
##
## Soft-scores small batches of legal deals (`N = 8..10`) using pure role/tag/location
## metadata (zero solver calls, zero personality-to-role typing) and picks via softmax
## weighted sampling on a dedicated sub-RNG (`hash([seed_value, n_npcs, "storyteller_deal"])`).
##
## Pipeline (Challenge-First):
##   1. Set Challenge: Burden, Demon, Minions (`_pick_challenge`)
##   2. Curate Town bag around Challenge (`_curate_town_bag`)
##   3. Curate Evil bluff pool (`_curate_bluffs`)
##   4. Curate map seating, random legal Burden holder & Unrequited's beloved (`_curate_seating_and_place_burden`)
extends RefCounted

const Tuning = preload("res://sim/tuning.gd")
const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const ScriptedCase = preload("res://sim/scripted_case.gd")

## Re-picks of the challenge (Minions, Demon, burden) when no legal town can go with it.
const CHALLENGE_TRIES = 20


static func _shuffled(r: RandomNumberGenerator, arr: Array) -> Array:
	var a: Array = arr.duplicate()
	for i in range(a.size() - 1, 0, -1):
		var j: int = r.randi_range(0, i)
		var t = a[i]
		a[i] = a[j]
		a[j] = t
	return a


static func _softmax_index(r: RandomNumberGenerator, scores: Array) -> int:
	if scores.size() <= 1:
		return 0
	var temp: float = maxf(0.05, float(Tuning.Storyteller.SOFTMAX_TEMP))
	var max_s: float = -INF
	for s in scores:
		max_s = maxf(max_s, float(s))
	var weights: Array = []
	var total: float = 0.0
	for s in scores:
		var w: float = exp((float(s) - max_s) / temp)
		weights.append(w)
		total += w
	if total <= 0.0:
		return r.randi_range(0, scores.size() - 1)
	var draw: float = r.randf() * total
	var acc: float = 0.0
	for i in range(weights.size()):
		acc += float(weights[i])
		if draw <= acc:
			return i
	return scores.size() - 1


static func _clamp_score(s: float) -> float:
	return maxf(float(Tuning.Storyteller.SCORE_FLOOR), s)


## Ongoing info check for curation: Coroner is excluded (conditional one-shot).
static func is_curated_ongoing_info(role_id: String) -> bool:
	if role_id == "coroner":
		return false
	var rdef = C.role_def(role_id)
	return rdef != null and rdef.is_ongoing_info()


## Posthumous evil-ID: learns a dead person's role (Gravedigger) or side (Coroner).
static func is_posthumous_evil_id(role_id: String) -> bool:
	var t: Array = ScriptDef.tags_of(role_id)
	return "evil_id" in t and ("targeted_role_id" in t or role_id == "coroner")


## Live evil-ID: a reading that can identify evil among the living (incl. Demon-ID).
static func is_live_evil_id(role_id: String) -> bool:
	var t: Array = ScriptDef.tags_of(role_id)
	return ("evil_id" in t or "demon_id" in t) and not is_posthumous_evil_id(role_id)


static func curate_setup(w) -> void:
	var st_rng := RandomNumberGenerator.new()
	st_rng.seed = hash([w.seed_value, w.n_npcs, "storyteller_deal"])
	var sc = w.case_script
	var cfg: Dictionary = C.SETUPS.get(w.n_npcs, {"town": w.n_npcs - 2, "minions": 1})

	# The Minions are fixed before the town is drawn, so some challenges admit no legal
	# town (forced roles leaving the night-walker band short with a non-walking Minion).
	# Re-pick the unforced challenge until a legal town exists; after the last try the
	# final draw stands (as the pre-Storyteller dealer's did after 200).
	var challenge: Dictionary = {}
	var bag_res: Dictionary = {}
	for _try in range(CHALLENGE_TRIES):
		challenge = _pick_challenge(w, st_rng, cfg, sc)
		bag_res = _curate_town_bag(w, st_rng, cfg, sc, challenge)
		if bool(bag_res.legal):
			break
	var burden_kind: String = str(challenge.burden)
	var mins: Array = challenge.mins
	var demon_role: String = str(challenge.demon)

	var good: Array = bag_res.good
	var evil_count: int = 1 + mins.size()
	var bluff_res: Dictionary = _curate_bluffs(st_rng, sc, good, mins, demon_role, evil_count)

	var holder_role: String = _curate_seating_and_place_burden(w, st_rng, good, mins, demon_role, bluff_res.bluffs, burden_kind)
	w.dlog.add("storyteller_deal", "world", "", {
		"bag_score": bag_res.score,
		"burden": burden_kind,
		"burden_holder_role": holder_role,
		"bluff_score": bluff_res.score,
		"bluffs": w.bluffs,
		"bluff_slots_unfilled": BLUFF_SLOTS_REQUIRED.size() - bluff_slots_filled(bluff_res.bluffs, BLUFF_SLOTS_REQUIRED),
	}, "Storyteller curated deal (burden %s on %s, bag %.1f, bluffs %.1f)." % [
		burden_kind if burden_kind != "" else "none",
		holder_role if holder_role != "" else "-",
		bag_res.score, bluff_res.score])


# ---------------------------------------------------------------- Stage 1: Set Challenge (Burden + Evil)

static func _pick_challenge(w, r: RandomNumberGenerator, cfg: Dictionary, sc) -> Dictionary:
	var burden_kind: String = ""
	if not ScriptedCase.no_burdens(w) and sc != null and not sc.secrets.is_empty():
		var forced_secret: Array = sc.forced_in(sc.secrets)
		if not forced_secret.is_empty():
			burden_kind = str(forced_secret[0])
		else:
			var eligible: Array = sc.secrets.filter(func(k):
				return sc.town.filter(func(role): return ScriptDef.placement_allows(k, role)).size() >= 2
			)
			var kind_pool: Array = eligible if not eligible.is_empty() else sc.secrets
			burden_kind = str(kind_pool[r.randi_range(0, kind_pool.size() - 1)])

	var forced_demon: Array = sc.forced_in(sc.demons)
	var demon_role: String = str(forced_demon[0]) if not forced_demon.is_empty() else str(sc.demons[0] if sc.demons.size() == 1 else sc.demons[r.randi_range(0, sc.demons.size() - 1)])

	var forced_mins: Array = sc.forced_in(sc.minions)
	var minion_pool: Array = sc.minions.filter(func(role): return not role in forced_mins)
	var mins: Array = forced_mins + _shuffled(r, minion_pool).slice(0, cfg["minions"] - forced_mins.size())

	return {
		"burden": burden_kind,
		"mins": mins,
		"demon": demon_role,
	}


# ---------------------------------------------------------------- Stage 2: Town Bag (around Challenge)

static func _score_town_bag(w, good: Array, mins: Array, burden_kind: String) -> float:
	var T = Tuning.Storyteller
	var s: float = float(T.BASE_SCORE)
	var is_10: bool = w.n_npcs >= 9
	var ongoing_cnt: int = good.filter(func(r): return is_curated_ongoing_info(r)).size()
	var floor_need: int = 3 if is_10 else 2
	var crit_cap: int = 1 if is_10 else 0
	if ongoing_cnt <= crit_cap:
		s += float(T.ONGOING_INFO_CRITICAL)
	elif ongoing_cnt < floor_need:
		s += float(T.ONGOING_INFO_BELOW_FLOOR)

	# Live evil-identifiers (readings of the living) and posthumous ones (a dead person's
	# role: Coroner, Gravedigger) are separate pools; the posthumous play pattern is
	# different and rarely reaches the Demon, so its excess penalty is much softer.
	var evil_id_cnt: int = good.filter(func(r):
		return is_live_evil_id(r)
	).size()
	var evil_id_lim: int = 4 if is_10 else 3
	if evil_id_cnt >= evil_id_lim:
		s += float(T.EVIL_ID_EXCESS) * float(evil_id_cnt - evil_id_lim + 1)
	var posthumous_cnt: int = good.filter(func(r): return is_posthumous_evil_id(r)).size()
	if posthumous_cnt >= 2:
		s += float(T.POSTHUMOUS_EVIL_ID_EXCESS) * float(posthumous_cnt - 1)

	var passive_cnt: int = good.filter(func(r):
		var t: Array = ScriptDef.tags_of(r)
		return not ("first_night_info" in t) and not is_curated_ongoing_info(r)
	).size()
	var passive_lim: int = 4 if is_10 else 3
	if passive_cnt >= passive_lim:
		s += float(T.PASSIVE_EXCESS) * float(passive_cnt - passive_lim + 1)

	# The Minions the Sexton's bell stops, by their tag (Steward A20, Michael Dec 7: it stops the
	# Changeling's tour too, which the old hard-coded list missed).
	if "sexton" in good:
		if not mins.any(func(m): return "bell_stopped" in ScriptDef.tags_of(m)):
			s += float(T.SEXTON_NO_TARGET)

	if "medium" in good:
		var night_leads: int = good.filter(func(r):
			if r == "medium":
				return false
			return is_curated_ongoing_info(r) or ("night_walker" in ScriptDef.tags_of(r))
		).size()
		if night_leads < 2:
			s += float(T.MEDIUM_LOW_INFO)

	if burden_kind == "delusional" and ongoing_cnt < floor_need:
		s += float(T.DELUSIONAL_THIN_TOWN)
		if "poisoner" in mins:
			s += float(T.DELUSIONAL_POISONER_THIN)
	elif burden_kind == "marked":
		var readers: int = 0
		for role in good:
			var rdef = C.role_def(role)
			if rdef != null and bool(rdef.marked_registers):
				readers += 1
		if readers == 0:
			s += float(T.MARKED_ZERO_READERS)
		elif readers == 1:
			s += float(T.MARKED_ONE_READER)

	return _clamp_score(s)


static func _curate_town_bag(w, r: RandomNumberGenerator, cfg: Dictionary, sc, challenge: Dictionary) -> Dictionary:
	var forced_town: Array = sc.forced_in(sc.town)
	var town_pool: Array = sc.town.filter(func(role): return not role in forced_town and not role in sc.forced_bluffs)
	var mins: Array = challenge.mins
	var burden_kind: String = str(challenge.burden)

	var guaranteed := func(g: Array) -> bool:
		return g.filter(func(role): return role in C.START_ROLES).size() >= 2 and g.any(func(role): return role in C.IDENTIFIER_ROLES)

	var n_cands: int = maxi(1, int(Tuning.Storyteller.BAG_CANDIDATES))
	var cands: Array = []
	var scores: Array = []
	for _c in range(n_cands):
		var good: Array = []
		var last_good: Array = []
		var picked: bool = false
		for _attempt in range(200):
			good = forced_town + _shuffled(r, town_pool).slice(0, cfg["town"] - forced_town.size())
			last_good = good
			var holder_ok: bool = burden_kind == "" or good.filter(func(role): return ScriptDef.placement_allows(burden_kind, role)).size() >= 2
			if holder_ok and guaranteed.call(good) and ScriptDef.deal_ok(good + mins, w.n_npcs, burden_kind):
				picked = true
				break
		if not picked:
			continue  # an illegal bag is never scored or dealt
		var sc_val: float = _score_town_bag(w, good, mins, burden_kind)
		cands.append({"good": good, "score": sc_val, "legal": true})
		scores.append(sc_val)
	if cands.is_empty():
		var fallback: Array = forced_town + _shuffled(r, town_pool).slice(0, cfg["town"] - forced_town.size())
		return {"good": fallback, "score": _score_town_bag(w, fallback, mins, burden_kind), "legal": false}
	return cands[_softmax_index(r, scores)]


# ---------------------------------------------------------------- Stage 3: Evil Bluff Pool

## The kinds of bluff evil is given, each with a role of its own (Michael, Dec 24; docs/design/tailored_bluffs.md): one that walks
## at night and one with ongoing info in every set, and a lean towards one that knows something from the first night. Anything
## else in the set is a wildcard. The Coroner and Gravedigger aren't ongoing info here: they wait on a death or a hanging.
const BLUFF_SLOTS = ["night_walker", "ongoing_info", "first_night_info"]
const BLUFF_SLOTS_REQUIRED = ["night_walker", "ongoing_info"]
## Redraws of a set that lacks a required kind, before the nearest one stands.
const BLUFF_REDRAWS = 200

## A Night Watch that tells of one person a night rarely shows a count wrong, so evil no longer leans away from the Lamplighter beside one
## (Michael, Dec 28, in place of Dec 24 and 25).
static func _fits_bluff_slot(role: String, slot: String) -> bool:
	return is_curated_ongoing_info(role) if slot == "ongoing_info" else slot in ScriptDef.tags_of(role)

## How many of these kinds a set fills at most, with a role that fits two (Lamplighter, Registrar) filling only one.
static func bluff_slots_filled(pool: Array, slots: Array = BLUFF_SLOTS) -> int:
	if slots.is_empty():
		return 0
	var best: int = bluff_slots_filled(pool, slots.slice(1))
	for b in pool:
		if _fits_bluff_slot(b, slots[0]):
			best = maxi(best, 1 + bluff_slots_filled(pool.filter(func(o): return o != b), slots.slice(1)))
	return best


static func _score_bluffs(pool: Array, mins: Array, demon_role: String) -> float:
	var T = Tuning.Storyteller
	var s: float = float(T.BASE_SCORE)
	var info_cnt: int = pool.filter(func(b): return b in C.INFO_ROLES).size()
	var quiet_cnt: int = pool.filter(func(b): return not is_curated_ongoing_info(b)).size()
	if info_cnt >= 1:
		s += float(T.BLUFF_ACTIVE_INFO)
		if quiet_cnt >= 1:
			s += float(T.BLUFF_QUIET_PAIR)
	else:
		s += float(T.BLUFF_NO_INFO)

	# The ordinary Demon walks to kill, untagged (the deal rules count it by plus_demon): it needs
	# walker cover too (Steward A19, Michael Dec 7).
	var evil_walks: bool = demon_role in C.DEMON_ROLES or ("night_walker" in ScriptDef.tags_of(demon_role)) or mins.any(func(m): return "night_walker" in ScriptDef.tags_of(m))
	if evil_walks:
		if pool.any(func(b): return "night_walker" in ScriptDef.tags_of(b)):
			s += float(T.BLUFF_WALKER_COVER)
		else:
			s += float(T.BLUFF_NO_WALKER_COVER)

	var bricked_cnt: int = pool.filter(func(b): return b in ["sexton", "veteran", "warden"]).size()
	if bricked_cnt >= 2:
		s += float(T.BLUFF_BRICKED_EXCESS) * float(bricked_cnt - 1)
	# The same on every Storyteller setting (Michael, Dec 24).
	if bluff_slots_filled(pool, BLUFF_SLOTS) > bluff_slots_filled(pool, BLUFF_SLOTS_REQUIRED):
		s += float(T.BLUFF_FIRST_NIGHT)
	return _clamp_score(s)


static func _curate_bluffs(r: RandomNumberGenerator, sc, good: Array, mins: Array, demon_role: String, evil_count: int) -> Dictionary:
	var used: Dictionary = {}
	for g in good:
		used[g] = true
	for m in mins:
		used[m] = true
	used[demon_role] = true
	var fb: Array = sc.forced_bluffs.filter(func(role): return role in sc.town and not used.has(role))
	var pool_src: Array = sc.town.filter(func(role): return not used.has(role) and not role in fb)
	var need: int = maxi(0, maxi(3, evil_count + 1) - fb.size())

	var n_cands: int = maxi(1, int(Tuning.Storyteller.BLUFF_CANDIDATES))
	var cands: Array = []
	var scores: Array = []
	# Redraws come from a stream of their own, so the seating and Burden that follow stay as they'd have been.
	var again := RandomNumberGenerator.new()
	again.seed = hash([r.state, "bluff_redraws"])
	for _c in range(n_cands):
		var pool: Array = fb + _shuffled(r, pool_src).slice(0, need)
		# A set without its required kinds is drawn again (forced bluffs stay and count towards them). When the deal can't
		# fill them, with every walking gift in good hands, say, the nearest set stands.
		var filled: int = bluff_slots_filled(pool, BLUFF_SLOTS_REQUIRED)
		for _t in range(BLUFF_REDRAWS):
			if filled == BLUFF_SLOTS_REQUIRED.size():
				break
			var other: Array = fb + _shuffled(again, pool_src).slice(0, need)
			var other_filled: int = bluff_slots_filled(other, BLUFF_SLOTS_REQUIRED)
			if other_filled > filled:
				filled = other_filled
				pool = other
		var sc_val: float = _score_bluffs(pool, mins, demon_role)
		cands.append({"bluffs": pool, "score": sc_val})
		scores.append(sc_val)
	return cands[_softmax_index(r, scores)]


# ---------------------------------------------------------------- Stage 4: Map Seating, Random Burden Holder & Unrequited Beloved

## `order` seats the Demon, the Minions, then the gifts of `good` in turn.
static func _score_seating(order: Array, evil_count: int, good: Array = [], demon_role: String = "") -> float:
	var T = Tuning.Storyteller
	var s: float = float(T.BASE_SCORE)
	var blocks: Dictionary = {}
	for i in range(mini(evil_count, order.size())):
		blocks[order[i].home_block] = true
	if blocks.size() == 1 and evil_count >= 2:
		s += float(T.EVIL_CLUSTER_10) if evil_count >= 3 else float(T.EVIL_CLUSTER_7)
	# Leans heavily against a Demon that walks living on the Monitor's street, which could then read it leaving home. Never a rule, so living beside a
	# Monitor doesn't clear anyone; a Minion there is fine (Michael, Dec 28; docs/roles/monitor.md).
	var mon: int = good.find("monitor")
	if mon >= 0 and not C.is_day_demon(demon_role) and order[evil_count + mon].home_block == order[0].home_block:
		s += float(T.DEMON_BY_MONITOR)
	return _clamp_score(s)


## How well a good soul suits the Burden for evil (batch 5; Michael, Dec 7), for the evil lean:
## - Unrequited: a crowded block (more souls under its eye on its nightly walk);
## - Ill-Omened: a night walker most, then any gift with no readings to vouch for it (both draw
##   suspicion, or the noose, anyway);
## - Delusional: a gift whose readings matter, an ongoing one, a first-night one, the Martyr or
##   the Warden alike; never the Veteran.
## Every other Burden scores alike (no lean).
static func burden_holder_score(w, kind: String, m) -> float:
	var role: String = str(m.role)
	var tags: Array = ScriptDef.tags_of(role)
	match kind:
		"unrequited":
			return float(w.npcs.filter(func(o): return o.home_block == m.home_block).size())
		"ill_omened":
			if "night_walker" in tags:
				return 2.0
			return 1.0 if not (role in C.INFO_ROLES) else 0.0
		"delusional":
			if role == "veteran":
				return -1.0
			if "ongoing_info" in tags or C.ROLES.get(role, {}).get("first_night", false) or role in ["martyr", "warden"]:
				return 1.0
			return 0.0
	return 0.0


static func _curate_seating_and_place_burden(w, r: RandomNumberGenerator, good: Array, mins: Array, demon_role: String, bluffs_in: Array, burden_kind: String) -> String:
	var evil_count: int = 1 + mins.size()
	var n_cands: int = maxi(1, int(Tuning.Storyteller.SEATING_CANDIDATES))
	var cands: Array = []
	var scores: Array = []
	for _c in range(n_cands):
		var order: Array = _shuffled(r, w.npcs)
		var sc_val: float = _score_seating(order, evil_count, good, demon_role)
		cands.append({"order": order, "score": sc_val})
		scores.append(sc_val)
	var chosen_order: Array = cands[_softmax_index(r, scores)].order

	for n in w.npcs:
		n.alignment = "good"
		n.role = ""
		n.red_herring = ""
	chosen_order[0].role = demon_role
	chosen_order[0].alignment = "evil"
	w.demon_id = chosen_order[0].id
	w.first_demon_id = w.demon_id
	w.minion_ids = []
	for i in range(mins.size()):
		chosen_order[1 + i].role = mins[i]
		chosen_order[1 + i].alignment = "evil"
		w.minion_ids.append(chosen_order[1 + i].id)
	w.minion_id = w.minion_ids[0]
	var k_idx: int = 0
	for i in range(1 + mins.size(), chosen_order.size()):
		chosen_order[i].role = good[k_idx]
		k_idx += 1
	w.initial_good_roles = good.duplicate()
	w.initial_minion_ids = w.minion_ids.duplicate()
	w.initial_evil_ids = ([w.demon_id] + w.minion_ids).duplicate()
	w.bluffs = bluffs_in.duplicate()
	ScriptedCase.apply_roles(w)
	for n in w.npcs:
		var rdef = C.role_def(n.role)
		if rdef != null:
			rdef.setup_world(w, n)

	w._assign_relationships()

	w.initial_secret_holders = []
	if burden_kind == "":
		return ""
	var legal_goods: Array = w.npcs.filter(func(n): return not n.is_evil() and ScriptDef.placement_allows(burden_kind, n.role))
	if legal_goods.size() < 2:
		return ""
	var holder = legal_goods[r.randi_range(0, legal_goods.size() - 1)]
	# Leaning evil, the Storyteller places the Burden where it helps evil (batch 5; Michael, Dec 7).
	var st = w.storyteller
	if st != null:
		holder = st.evil_pick(w, "burden_holder", legal_goods, func(m): return burden_holder_score(w, burden_kind, m), holder,
			{"burden": burden_kind}, true)

	holder.secret_mod = burden_kind
	holder.burden_self_known = burden_kind not in ScriptDef.HIDDEN_SECRETS
	if burden_kind == "unrequited":
		var others: Array = w.npcs.filter(func(n): return n != holder)
		# An Archivist's first reading never names their beloved (Burdens.spared_first_reading), so they never love the town's only
		# Minion, whom it would have to name. That clears nobody the reading doesn't already.
		if holder.role == "archivist":
			var minions: Array = others.filter(func(m): return C.is_minion(str(m.role)))
			if minions.size() == 1:
				others.erase(minions[0])
		var b_scores: Array = []
		for m in others:
			var bs: float = float(Tuning.Storyteller.BASE_SCORE)
			bs += float(Tuning.Storyteller.UNREQUITED_CROSS_BLOCK) if m.home_block != holder.home_block else float(Tuning.Storyteller.UNREQUITED_SAME_BLOCK)
			b_scores.append(_clamp_score(bs))
		holder.beloved = others[_softmax_index(r, b_scores)].id
		# Leaning evil, an evil soul as the beloved: the holder's devotion shields them.
		if st != null:
			holder.beloved = st.evil_pick(w, "unrequited_beloved", others.map(func(m): return m.id),
				func(id): return 1.0 if w.by_id[id].is_evil() else 0.0, holder.beloved, {"for": holder.id}, true)
	w.burden_holder_id = holder.id
	w.initial_secret_holders = [holder.id]
	w.dlog.add("secret_mod", holder.id, holder.beloved, {"mod": burden_kind, "beloved": holder.beloved},
		"Secret: %s is %s%s." % [holder.name, C.secret_name(burden_kind), (", in love with %s" % w.by_id[holder.beloved].name) if holder.beloved != "" else ""])
	return holder.role
