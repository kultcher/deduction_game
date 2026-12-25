## Shared by the ReasonAttribution chain: the preloads and tuning aliases, the subset-fits
## math (fits, the curse, per-person probabilities, strength from a shift) and the trust and
## mention helpers (split from `workshop/reason_attribution.gd`; part of its inheritance chain).
extends RefCounted
const CoronerList = preload("res://workshop/coroner_list.gd")
const WatchReports = preload("res://workshop/watch_reports.gd")

const Tuning = preload("res://sim/tuning.gd")
const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Solver = preload("res://workshop/solver.gd")
const Domain = preload("res://workshop/world_domain.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const TimeModel = preload("res://workshop/chronology.gd")
const LiveActivity = preload("res://workshop/live_activity.gd")
const History = preload("res://workshop/live_history.gd")
const Evidence = preload("res://workshop/live_evidence.gd")

const MIN_SUSPECT_REQUESTED: float = Tuning.Workshop.REASON_MIN_SUSPECT_REQUESTED
const MIN_ITEM_CONTRIB: float = Tuning.Workshop.REASON_MIN_ITEM_CONTRIB
const MAX_REASONS_PER_TARGET: int = Tuning.Workshop.REASON_MAX_PER_TARGET
## Skip the leave-one-out pass when single-card reasons already carry this share of the shift.
const LOO_COVERED_SHARE: float = Tuning.Workshop.REASON_LOO_COVERED_SHARE
## At most this many other people's cards are tested in the leave-one-out pass per suspect.
const LOO_MAX_OTHER_CARDS: int = Tuning.Workshop.REASON_LOO_MAX_OTHER_CARDS
const SPOKEN_KINDS: Array = ["report", "sighting", "alibi", "claim", "context", "testimony"]

static var _fits_cache: Dictionary = {}


static func _subset_fits(view: Dictionary, cc: Dictionary, cards: Array, knowledge: Dictionary) -> PackedFloat64Array:
	var nc: int = cc.team.size()
	if not view.get("world_options", {}).get("roles", false):
		var ones: PackedFloat64Array = PackedFloat64Array()
		ones.resize(nc)
		ones.fill(1.0)
		return ones
	var card_sig: Array = []
	for c in cards:
		card_sig.append([c.get("id", ""), c.get("kind", ""), c.get("source", ""), c.get("role", ""), c.get("hearing_weight", 1.0), c.has("relay_source"), c.get("quoted", false)])
	var live: bool = Domain.live(view)
	var neutral_ref: Array = [cc.key, cc.rep, "ra_neutral", live, card_sig]
	var neutral_key: String = SolverBackend.cache_key(neutral_ref)
	if not _fits_cache.has(neutral_key):
		if _fits_cache.size() >= 512:
			SolverBackend.evict_half(_fits_cache)
		_fits_cache[neutral_key] = CaseEval._fits_over(view, cc, cards, {}, range(nc))
	var neutral: PackedFloat64Array = _fits_cache[neutral_key]
	SolverBackend.lru_touch(_fits_cache, neutral_key, neutral)
	var personal: Dictionary = {
		"self": knowledge.get("self", ""),
		"own_role": knowledge.get("own_role", ""),
		"own_outings": knowledge.get("own_outings", {}),
	}
	if not knowledge.get("public_roles", {}).is_empty():
		personal["public_roles"] = knowledge.public_roles
	var fits: PackedFloat64Array = neutral
	if personal.own_role != "" or not personal.own_outings.is_empty() or not personal.get("public_roles", {}).is_empty():
		var p_ref: Array = [cc.key, cc.rep, "ra_personal", live, card_sig, personal]
		var p_key: String = SolverBackend.cache_key(p_ref)
		if not _fits_cache.has(p_key):
			if _fits_cache.size() >= 512:
				SolverBackend.evict_half(_fits_cache)
				if not _fits_cache.has(neutral_key):
					_fits_cache[neutral_key] = neutral
			var open: Array = []
			for c_idx in range(nc):
				if neutral[c_idx] > 0.0:
					open.append(c_idx)
			_fits_cache[p_key] = CaseEval._fits_over(view, cc, cards, personal, open)
		fits = _fits_cache[p_key]
		SolverBackend.lru_touch(_fits_cache, p_key, fits)
	return _apply_curse_good(view, cc, fits, knowledge)


static func _apply_curse_good(view: Dictionary, cc: Dictionary, fits: PackedFloat64Array, knowledge: Dictionary) -> PackedFloat64Array:
	if not view.get("chronology", {}).has("curse"):
		return fits
	var copy_f: PackedFloat64Array = fits.duplicate()
	var worlds: Array = Solver.universe(view)
	for c_idx in range(copy_f.size()):
		var world: Dictionary = worlds[cc.rep[c_idx]]
		for person in knowledge.get("good", []):
			if TimeModel.evil_at(view, world, person, knowledge.get("good_epoch", view.alignment_epoch)):
				copy_f[c_idx] = 0.0
		for fact in knowledge.get("timed_good", []):
			if TimeModel.evil_at(view, world, fact.person, fact.at):
				copy_f[c_idx] = 0.0
	return copy_f


static func _person_probs(view: Dictionary, reps: Array, weights: PackedFloat64Array, p_idx: int) -> Dictionary:
	var total: float = 0.0
	var evil_sum: float = 0.0
	var demon_sum: float = 0.0
	var has_curse: bool = view.get("chronology", {}).has("curse")
	var epoch: String = str(view.get("alignment_epoch", "Original alignment"))
	var bit: int = 1 << p_idx
	for c_idx in range(reps.size()):
		var w: float = weights[c_idx]
		if w <= 0.0:
			continue
		total += w
		var world: Dictionary = reps[c_idx]
		var is_evil: bool = TimeModel.evil_index(view, world, p_idx, epoch) if has_curse else ((int(world.evil) & bit) != 0)
		if is_evil:
			evil_sum += w
		if int(world.get("demon", -1)) == p_idx:
			demon_sum += w
	if total <= 1e-18:
		return {"evil": 0.0, "demon": 0.0, "total": 0.0}
	return {"evil": evil_sum / total, "demon": demon_sum / total, "total": total}


static func _strength_from_shift(s_evil: float, d_ratio: float, own_contradiction: bool, face_p: float = 0.0) -> float:
	var log2_d: float = log(maxf(d_ratio, 1.0)) / log(2.0)
	var val: float = maxf(
		1.15 * s_evil,
		0.30 * log2_d + 0.45 * s_evil + 0.80 * face_p
	)
	if own_contradiction:
		val = maxf(val, 0.55 + 0.45 * s_evil)
	return clampf(val, 0.15, 0.98)


static func _put_item(items_by_id: Dictionary, item: Dictionary) -> void:
	var cid: String = str(item.get("card_id", ""))
	if cid == "":
		return
	if not items_by_id.has(cid) or float(item.get("contrib", 0.0)) > float(items_by_id[cid].get("contrib", 0.0)):
		items_by_id[cid] = item


## A reading's share of naming `person` on its face: a Seer's "yes" names each of its pair by
## half, a Dowser's count of c in n by c/n. Feeds a cited reason's strength only.
static func _face_value(card: Dictionary, person: String) -> float:
	var data = card.get("data", {})
	if not (data is Dictionary):
		return 0.0
	match str(card.get("role", "")):
		"seer":
			var spair: Array = data.get("pair", [])
			if bool(data.get("yes", false)) and person in spair:
				return 1.0 / float(maxi(spair.size(), 1))
		"archivist":
			var apair: Array = data.get("pair", [])
			if person in apair:
				return 1.0 / float(maxi(apair.size(), 1))
		"dowser":
			var dgroup: Array = data.get("group", [])
			if person in dgroup and int(data.get("count", 0)) > 0:
				return float(data.count) / float(maxi(dgroup.size(), 1))
		"diviner":
			var vgroup: Array = data.get("group", [])
			if person in vgroup and bool(data.get("yes", false)):
				return 1.0 / float(maxi(vgroup.size(), 1))
		"chronicler":
			var ctrio: Array = data.get("trio", [])
			if person in ctrio:
				return 1.0 / float(maxi(ctrio.size(), 1))
		"magistrate":
			if not bool(data.get("same", true)) and person in [str(data.get("nominator", "")), str(data.get("nominee", ""))]:
				return 0.5
		"registrar":
			if bool(data.get("yes", false)) and str(data.get("target", "")) == person and data.get("roles", []).any(func(r): return C.is_minion(str(r))):
				return 0.5
	return 0.0


static func _card_trust(card: Dictionary, listener: Dictionary, player_tells: bool) -> float:
	var me: String = str(listener.get("id", ""))
	var source: String = str(card.get("source", ""))
	var t: float = _trust_in(source, listener)
	var provenance = card.get("provenance", {})
	var via: String = str(provenance.get("via", "")) if provenance is Dictionary else ""
	var teller: String = str(card.get("relay_source", card.get("via", via)))
	if teller != "" and teller != source:
		t = 0.5 * (t + _trust_in(teller, listener))
	elif player_tells and source != me and source != "player" and listener.get("npc_trust", {}).has(source):
		t = 0.5 * (t + _trust_in("player", listener))
	return t


static func _trust_in(who: String, listener: Dictionary) -> float:
	if who == "" or who == str(listener.get("id", "")) or who == "town" or who == "evidence":
		return 1.0
	if who == "player":
		return clampf(float(listener.get("player_credibility", listener.get("trust", 0.5))), 0.0, 1.0)
	var trusts: Dictionary = listener.get("npc_trust", {})
	return clampf(float(trusts.get(who, 0.5)), 0.0, 1.0) if trusts.has(who) else 1.0


static func _was_hanged(view: Dictionary, id: String) -> bool:
	for day_ids in view.get("timeline", {}).get("executions", {}).values():
		if id in day_ids:
			return true
	return false


static func _mentions(card: Dictionary) -> Array:
	var out: Array = []
	for key in ["subject", "subjects", "target", "who"]:
		var v = card.get(key)
		if v is Array:
			out.append_array(v)
		elif v is String and v != "":
			out.append(v)
	var data = card.get("data", {})
	if data is Dictionary:
		for key in ["pair", "group", "seen", "nbrs", "trio", "target", "executed", "guarded", "nominator", "nominee", "who", "person"]:
			var v = data.get(key)
			if v is Array:
				out.append_array(v)
			elif v is String and v != "":
				out.append(v)
	return out
