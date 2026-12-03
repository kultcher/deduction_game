## Storyteller Phase 1: Gentle Deal Curation (`docs/storyteller_gentle_deal_plan.md`).
##
## Soft-scores small batches of legal deals (`N = 8..10`) using pure role/tag/location
## metadata (zero solver calls, zero personality-to-role typing) and picks via softmax
## weighted sampling on a dedicated sub-RNG (`hash([seed_value, n_npcs, "storyteller_deal"])`).
##
## Pipeline:
##   1. Curate Town & Minion bag (`_curate_bag`)
##   2. Curate Burden & holder role (`_curate_burden_and_role`) — before bluffs & seating so
##      Unrequited's walker-band rule never invalidates later stages
##   3. Curate Evil bluff pool (`_curate_bluffs`)
##   4. Curate map seating & Unrequited's beloved (`_curate_seating_and_beloved`)
extends RefCounted

const Tuning = preload("res://sim/tuning.gd")
const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const ScriptedCase = preload("res://sim/scripted_case.gd")

## Test / CLI override: -1 uses Tuning.Setup.STORYTELLER_CURATE_DEAL, 0 forces off, 1 forces on.
static var enabled_override: int = -1


static func is_enabled() -> bool:
	if enabled_override == 0:
		return false
	if enabled_override == 1:
		return true
	return bool(Tuning.Setup.STORYTELLER_CURATE_DEAL)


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


## Ongoing info check for curation: Executor is excluded (conditional one-shot).
static func is_curated_ongoing_info(role_id: String) -> bool:
	if role_id == "executor":
		return false
	var rdef = C.role_def(role_id)
	return rdef != null and rdef.is_ongoing_info()


static func curate_setup(w) -> void:
	var st_rng := RandomNumberGenerator.new()
	st_rng.seed = hash([w.seed_value, w.n_npcs, "storyteller_deal"])
	var sc = w.case_script
	var cfg: Dictionary = C.SETUPS.get(w.n_npcs, {"town": w.n_npcs - 2, "minions": 1})

	var bag_res: Dictionary = _curate_bag(w, st_rng, cfg, sc)
	var good: Array = bag_res.good
	var mins: Array = bag_res.mins
	var demon_role: String = bag_res.demon

	var burden_res: Dictionary = _curate_burden_and_role(w, st_rng, sc, good, mins)
	var evil_count: int = 1 + mins.size()
	var bluff_res: Dictionary = _curate_bluffs(st_rng, sc, good, mins, demon_role, evil_count)

	_curate_seating_and_beloved(w, st_rng, good, mins, demon_role, bluff_res.bluffs, burden_res)
	w.dlog.add("storyteller_deal", "world", "", {
		"bag_score": bag_res.score,
		"burden": burden_res.kind,
		"burden_role": burden_res.role,
		"burden_score": burden_res.score,
		"bluff_score": bluff_res.score,
		"bluffs": w.bluffs,
	}, "Storyteller curated deal (bag %.1f, burden %s on %s %.1f, bluffs %.1f)." % [
		bag_res.score, burden_res.kind if burden_res.kind != "" else "none",
		burden_res.role if burden_res.role != "" else "-", burden_res.score, bluff_res.score])


# ---------------------------------------------------------------- Stage 1: Town & Minion Bag

static func _score_bag(w, sc, good: Array, mins: Array) -> float:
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

	var evil_id_cnt: int = good.filter(func(r):
		var t: Array = ScriptDef.tags_of(r)
		return "evil_id" in t or "demon_id" in t
	).size()
	var evil_id_lim: int = 4 if is_10 else 3
	if evil_id_cnt >= evil_id_lim:
		s += float(T.EVIL_ID_EXCESS) * float(evil_id_cnt - evil_id_lim + 1)

	var passive_cnt: int = good.filter(func(r):
		var t: Array = ScriptDef.tags_of(r)
		return not ("first_night_info" in t) and not is_curated_ongoing_info(r)
	).size()
	var passive_lim: int = 4 if is_10 else 3
	if passive_cnt >= passive_lim:
		s += float(T.PASSIVE_EXCESS) * float(passive_cnt - passive_lim + 1)

	if "sexton" in good:
		if not mins.any(func(m): return m in ["poisoner", "scion", "revenant", "brute"]):
			s += float(T.SEXTON_NO_TARGET)

	if "medium" in good:
		var night_leads: int = good.filter(func(r):
			if r == "medium":
				return false
			return is_curated_ongoing_info(r) or ("night_walker" in ScriptDef.tags_of(r))
		).size()
		if night_leads < 2:
			s += float(T.MEDIUM_LOW_INFO)

	var has_misinfo: bool = "poisoner" in mins
	if not has_misinfo and not ScriptedCase.no_burdens(w) and sc != null:
		has_misinfo = "delusional" in sc.secrets or "marked" in sc.secrets
	if has_misinfo:
		s += float(T.MISINFO_BASELINE)

	return _clamp_score(s)


static func _curate_bag(w, r: RandomNumberGenerator, cfg: Dictionary, sc) -> Dictionary:
	var forced_town: Array = sc.forced_in(sc.town)
	var town_pool: Array = sc.town.filter(func(role): return not role in forced_town and not role in sc.forced_bluffs)
	var forced_mins: Array = sc.forced_in(sc.minions)
	var minion_pool: Array = sc.minions.filter(func(role): return not role in forced_mins)
	var forced_demon: Array = sc.forced_in(sc.demons)
	var forced_secret_arr: Array = [] if (ScriptedCase.no_burdens(w) or sc.secrets.is_empty()) else sc.forced_in(sc.secrets)
	var forced_secret: String = str(forced_secret_arr[0]) if not forced_secret_arr.is_empty() else ""

	var guaranteed := func(g: Array) -> bool:
		return g.filter(func(role): return role in C.START_ROLES).size() >= 2 and g.any(func(role): return role in C.IDENTIFIER_ROLES)

	var n_cands: int = maxi(1, int(Tuning.Storyteller.BAG_CANDIDATES))
	var cands: Array = []
	var scores: Array = []
	for _c in range(n_cands):
		var good: Array = []
		var mins: Array = []
		var last_good: Array = []
		var last_mins: Array = []
		var picked: bool = false
		for _attempt in range(200):
			good = forced_town + _shuffled(r, town_pool).slice(0, cfg["town"] - forced_town.size())
			mins = forced_mins + _shuffled(r, minion_pool).slice(0, cfg["minions"] - forced_mins.size())
			last_good = good
			last_mins = mins
			if guaranteed.call(good) and ScriptDef.deal_ok(good + mins, w.n_npcs, forced_secret):
				picked = true
				break
		if not picked:
			good = last_good
			mins = last_mins
		var demon_role: String = forced_demon[0] if not forced_demon.is_empty() else (sc.demons[0] if sc.demons.size() == 1 else sc.demons[r.randi_range(0, sc.demons.size() - 1)])
		var sc_val: float = _score_bag(w, sc, good, mins)
		cands.append({"good": good, "mins": mins, "demon": demon_role, "score": sc_val})
		scores.append(sc_val)
	return cands[_softmax_index(r, scores)]


# ---------------------------------------------------------------- Stage 2: Burden & Holder Role

static func _score_burden_pair(good: Array, mins: Array, burden_kind: String, holder_role: String) -> float:
	var T = Tuning.Storyteller
	var s: float = float(T.BASE_SCORE)
	var tags: Array = ScriptDef.tags_of(holder_role)
	var rdef = C.role_def(holder_role)
	var n_ongoing: int = good.filter(func(r): return is_curated_ongoing_info(r)).size()

	match burden_kind:
		"delusional":
			if rdef != null and rdef.kind != "info":
				s += float(T.DELUSIONAL_NON_INFO)
			elif n_ongoing <= 2 and is_curated_ongoing_info(holder_role):
				s += float(T.DELUSIONAL_THIN_ONGOING)
			if "poisoner" in mins and n_ongoing <= 2:
				s += float(T.DELUSIONAL_POISONER_THIN)
		"marked":
			var readers: int = 0
			for other in good:
				if other == holder_role:
					continue
				var odef = C.role_def(other)
				if odef != null and bool(odef.marked_registers):
					readers += 1
			if readers == 0:
				s += float(T.MARKED_ZERO_READERS)
			elif readers == 1:
				s += float(T.MARKED_ONE_READER)
			if holder_role in ["warden", "gravedigger", "seer", "confessor"]:
				s += float(T.MARKED_HIGH_VALUE)
			if "night_walker" in tags:
				s += float(T.MARKED_WALKER)
		"ill_omened":
			if "night_walker" in tags or holder_role in ["warden", "seer", "gravedigger", "confessor"]:
				s += float(T.ILL_OMENED_PRESSURE)
		"unrequited":
			pass
	return _clamp_score(s)


static func _curate_burden_and_role(w, r: RandomNumberGenerator, sc, good: Array, mins: Array) -> Dictionary:
	if ScriptedCase.no_burdens(w) or sc == null or sc.secrets.is_empty() or good.size() < 2:
		return {"kind": "", "role": "", "score": 0.0}
	var forced_secret: Array = sc.forced_in(sc.secrets)
	var kind_pool: Array = forced_secret.duplicate() if not forced_secret.is_empty() else sc.secrets.duplicate()
	if forced_secret.is_empty():
		var band_ok: Array = kind_pool.filter(func(k): return ScriptDef.deal_ok(good + mins, w.n_npcs, k))
		if not band_ok.is_empty():
			kind_pool = band_ok

	var legal_by_kind: Array = []
	var kind_scores: Array = []
	for k in kind_pool:
		var legal_roles: Array = good.filter(func(role): return ScriptDef.placement_allows(k, role))
		if legal_roles.size() < 2:
			continue
		var r_scores: Array = []
		var total_s: float = 0.0
		for role in legal_roles:
			var sc_val: float = _score_burden_pair(good, mins, k, role)
			r_scores.append(sc_val)
			total_s += sc_val
		legal_by_kind.append({"kind": k, "roles": legal_roles, "role_scores": r_scores, "mean": total_s / float(legal_roles.size())})
		kind_scores.append(total_s / float(legal_roles.size()))

	if legal_by_kind.is_empty():
		return {"kind": "", "role": "", "score": 0.0}

	var chosen_bucket: Dictionary = legal_by_kind[_softmax_index(r, kind_scores)]
	var role_idx: int = _softmax_index(r, chosen_bucket.role_scores)
	return {
		"kind": chosen_bucket.kind,
		"role": chosen_bucket.roles[role_idx],
		"score": float(chosen_bucket.role_scores[role_idx]),
	}


# ---------------------------------------------------------------- Stage 3: Evil Bluff Pool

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

	var evil_walks: bool = ("night_walker" in ScriptDef.tags_of(demon_role)) or mins.any(func(m): return "night_walker" in ScriptDef.tags_of(m))
	if evil_walks:
		if pool.any(func(b): return "night_walker" in ScriptDef.tags_of(b)):
			s += float(T.BLUFF_WALKER_COVER)
		else:
			s += float(T.BLUFF_NO_WALKER_COVER)

	var bricked_cnt: int = pool.filter(func(b): return b in ["sexton", "veteran", "warden"]).size()
	if bricked_cnt >= 2:
		s += float(T.BLUFF_BRICKED_EXCESS) * float(bricked_cnt - 1)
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
	for _c in range(n_cands):
		var pool: Array = fb + _shuffled(r, pool_src).slice(0, need)
		var sc_val: float = _score_bluffs(pool, mins, demon_role)
		cands.append({"bluffs": pool, "score": sc_val})
		scores.append(sc_val)
	return cands[_softmax_index(r, scores)]


# ---------------------------------------------------------------- Stage 4: Map Seating & Unrequited Beloved

static func _score_seating(order: Array, evil_count: int) -> float:
	var T = Tuning.Storyteller
	var s: float = float(T.BASE_SCORE)
	var blocks: Dictionary = {}
	for i in range(mini(evil_count, order.size())):
		blocks[order[i].home_block] = true
	if blocks.size() == 1 and evil_count >= 2:
		s += float(T.EVIL_CLUSTER_10) if evil_count >= 3 else float(T.EVIL_CLUSTER_7)
	return _clamp_score(s)


static func _curate_seating_and_beloved(w, r: RandomNumberGenerator, good: Array, mins: Array, demon_role: String, bluffs_in: Array, burden_res: Dictionary) -> void:
	var evil_count: int = 1 + mins.size()
	var n_cands: int = maxi(1, int(Tuning.Storyteller.SEATING_CANDIDATES))
	var cands: Array = []
	var scores: Array = []
	for _c in range(n_cands):
		var order: Array = _shuffled(r, w.npcs)
		var sc_val: float = _score_seating(order, evil_count)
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
	var b_kind: String = str(burden_res.get("kind", ""))
	if b_kind == "":
		return
	var legal_goods: Array = w.npcs.filter(func(n): return not n.is_evil() and ScriptDef.placement_allows(b_kind, n.role))
	if legal_goods.size() < 2:
		return
	var b_role: String = str(burden_res.get("role", ""))
	var holder = null
	for n in legal_goods:
		if n.role == b_role:
			holder = n
			break
	if holder == null:
		holder = legal_goods[r.randi_range(0, legal_goods.size() - 1)]

	holder.secret_mod = b_kind
	holder.burden_self_known = b_kind not in ScriptDef.HIDDEN_SECRETS
	if b_kind == "unrequited":
		var others: Array = w.npcs.filter(func(n): return n != holder)
		var b_scores: Array = []
		for m in others:
			var bs: float = float(Tuning.Storyteller.BASE_SCORE)
			bs += float(Tuning.Storyteller.UNREQUITED_CROSS_BLOCK) if m.home_block != holder.home_block else float(Tuning.Storyteller.UNREQUITED_SAME_BLOCK)
			b_scores.append(_clamp_score(bs))
		holder.beloved = others[_softmax_index(r, b_scores)].id
	w.burden_holder_id = holder.id
	w.initial_secret_holders = [holder.id]
	w.dlog.add("secret_mod", holder.id, holder.beloved, {"mod": b_kind, "beloved": holder.beloved},
		"Secret: %s is %s%s." % [holder.name, C.secret_name(b_kind), (", in love with %s" % w.by_id[holder.beloved].name) if holder.beloved != "" else ""])
