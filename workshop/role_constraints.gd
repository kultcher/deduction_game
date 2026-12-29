## Joint role completions and a persistent Red Herring, without full permutations.
extends RefCounted
const Tuning = preload("res://sim/tuning.gd")
const C = preload("res://sim/content.gd")
const Activity = preload("res://workshop/live_activity.gd")
const History = preload("res://workshop/live_history.gd")
const Maniac = preload("res://workshop/maniac.gd")
const CoronerList = preload("res://workshop/coroner_list.gd")
const Chronology = preload("res://workshop/chronology.gd")
const Domain = preload("res://workshop/world_domain.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const SextonRole = preload("res://sim/roles/sexton.gd")
static var cache: Dictionary = {}
static var _bluff_weights_cache: Dictionary = {}
static var cache_epoch: int = -1
static var reuse = true

const SOFT_EVENTS: Array = ["nomination", "meeting", "vote", "vote_yes", "accusation", "reading", "clear"]

static func _hard_timeline(view: Dictionary) -> Dictionary:
	var tl: Dictionary = view.get("timeline", {})
	if not tl.has("events"):
		return tl
	var copy: Dictionary = tl.duplicate(false)
	copy["events"] = tl.events.filter(func(e): return str(e.get("kind", "")) not in SOFT_EVENTS)
	return copy

## Bitmask of people who were executed without triggering a Revenant curse.
## Empty when a curse already fired (Revenant is pinned to curse.executed) or when
## Revenant is known not to be on the script.
static func _non_curse_executed_mask(view: Dictionary, ids: Array) -> int:
	if view.get("chronology", {}).has("curse"):
		return 0
	var s_minions: Array = view.get("script_minions", [])
	if not s_minions.is_empty() and "revenant" not in s_minions:
		return 0
	var execs: Dictionary = view.get("timeline", {}).get("executions", {})
	if execs.is_empty():
		return 0
	var mask: int = 0
	for day_key in execs:
		for person in execs[day_key]:
			var idx: int = ids.find(str(person))
			if idx >= 0:
				mask |= 1 << idx
	return mask

const _LISTENER_ONLY_CARD_KEYS: Array = [
	"hearing_weight", "base_hearing_weight", "route_trust", "guard_share", "save_share", "save_best", "save_credit",
	"broken_chance", "count_mix", "count_rest", "accuracy_origin", "route_origin",
	"self_doubt", "report_error", "out_rate", "answer_weight",
]

## Compact, allocation-light card tuples for RoleConstraints._get_cache_entry so listeners
## share memos without c.duplicate() or repeating ~25 dict key strings per card in var_to_bytes.
static func _role_cache_card_tuples(cards: Array) -> Array:
	var out: Array = []
	out.resize(cards.size())
	for i in range(cards.size()):
		var c: Dictionary = cards[i]
		var kind_s: String = str(c.get("kind", ""))
		var has_rel: bool = c.has("relay_source")
		var flags: int = (1 if bool(c.get("quoted", false)) else 0) \
			| (2 if bool(c.get("inferred", false)) else 0) \
			| (4 if bool(c.get("content_only", false)) else 0) \
			| (8 if bool(c.get("testimony_only", false)) else 0) \
			| (16 if bool(c.get("complete", false)) else 0) \
			| (32 if bool(c.get("duty_only", false)) else 0) \
			| (64 if bool(c.get("known_self", false)) else 0) \
			| (128 if bool(c.get("admitted", false)) else 0) \
			| (256 if c.has("guard_claim") else 0) \
			| (512 if c.has("watch_claim") else 0) \
			| (1024 if has_rel else 0) \
			| (2048 if bool(c.get("places_teller", true)) else 0)
		var hw_bin: int = (0 if float(c.get("hearing_weight", 1.0)) < 1.0 else 1) if kind_s in ["sighting", "coverage"] else 1
		out[i] = [
			c.get("id", ""), kind_s, c.get("role", ""), c.get("source", ""),
			c.get("subject", ""), c.get("subjects", []), c.get("excluded", []),
			c.get("block", ""), c.get("night", -1), c.get("event", ""), flags,
			c.get("relay_source", ""), int(c.relay_observed_at.day) if has_rel else -1,
			c.get("observed_at", {}), c.get("reported_at", null), c.get("data", {}),
			c.get("roles", []), c.get("omen_claimants", []), c.get("applies", {}), hw_bin, c.get("passed_by", {}),
		]
	return out

## The script's Minion roles, sorted, for the cache key: which roles are on it, not only how many,
## since a Scion on the script decides whether a Seer reading can predate a succession
## (_seer_later_hangings). Two scripts with one Minion role each shared entries before (Dec 20).
static func _sorted_minions(view: Dictionary) -> Array:
	var m: Array = Array(view.get("script_minions", [])).duplicate()
	m.sort()
	return m


static func _get_cache_entry(view: Dictionary, ids: Array, cards: Array, knowledge: Dictionary, answers: Dictionary, bluffs: bool) -> Dictionary:
	var bridge = SolverBackend._bridge()
	var ep: int = int(bridge.GetContextEpoch())
	if cache_epoch != ep:
		cache.clear()
		_bluff_weights_cache.clear()
		cache_epoch = ep
	var key_cards: Array = _role_cache_card_tuples(cards)
	var input = [view.people, _hard_timeline(view), view.get("chronology", {}), view.get("live_activity", false), key_cards, knowledge.get("self"), knowledge.get("own_role"), knowledge.get("own_outings", {}), answers, knowledge.get("public_roles", {}), bluffs, _sorted_minions(view), Activity.changeling_share(view) > 0.0]
	# A missed forced trigger reads nominations, which the hard timeline leaves out.
	input.append(missed_triggers(view, cards))
	input.append(_non_curse_executed_mask(view, ids))
	input.append(Activity.summon_reach(view))  # the routes it's built on (Codex on #914)
	var key: String = SolverBackend.cache_key(input)
	if not cache.has(key):
		if cache.size() >= 2048:
			cache.clear()
			bridge.RoleClearMemos()
		var slot: int = int(bridge.RoleCreateMemo())
		cache[key] = {
			"slot": slot,
			"populated": false,
			"marked_mask": marked_mask(ids, cards),
			"mediums": relay_mediums(ids, cards),
		}
	return cache[key]

## The people whose hanged Ill-Omened claim may have poisoned this reading (LiveAssessment
## tags it with "omen_claimants"), as a bit mask over ids.
static func omen_mask(ids: Array, card: Dictionary) -> int:
	var m: int = 0
	for c in card.get("omen_claimants", []):
		var i: int = ids.find(str(c))
		if i >= 0:
			m |= 1 << i
	return m

## The burdens a secret_claim card can name, as RoleConstraints.cs reads them (slot 19: the
## world modifier code plus one). A good claimant's claim holds in the world (they know their
## own burden); an evil one's may be a bluff. Two claims to the one burden dealt can't both be
## honest.
const BURDEN_CODES: Dictionary = {"delusional": 1, "marked": 2, "ill_omened": 3, "unrequited": 4}
## A world where the claimant is evil is weighed by how likely evil is to make that claim
## against a real holder, by whether it answers an evil reading (burden_claim_factors; Michael,
## Nov 21). The switch is for measuring it against claims as context.
static var burden_claims_bind: bool = true

# Fixed role slots matching workshop/cs/RoleConstraints.cs:
const _FIXED_ROLES = {
	"medium": 0,
	"lamplighter": 1,
	"revenant": 2,
	"martyr": 3,
	"sexton": 4,
	"veteran": 5,
	"seer": 6,
	"gravedigger": 7,
	"nightwatch": 8,
	"demon": 9,
	"scion": 10,
	"coroner": 11,
	"registrar": 12,
}
const _CARD_STRIDE = 26

static func fits(view: Dictionary, world: Dictionary, cards: Array, knowledge: Dictionary, answers: Dictionary = {}) -> bool:
	return fit_weight(view, world, cards, knowledge, answers) > 0.0

static func fit_weight(view: Dictionary, world: Dictionary, cards: Array, knowledge: Dictionary, answers: Dictionary = {}, bluffs: bool = false) -> float:
	if not SolverBackend.profiling_enabled:
		return _fit_weight_dispatch(view, world, cards, knowledge, answers, bluffs)
	var st: int = SolverBackend.begin_stage("world_domain")
	var w: float = _fit_weight_dispatch(view, world, cards, knowledge, answers, bluffs)
	SolverBackend.end_stage(st)
	return w

static func _fit_weight_dispatch(view: Dictionary, world: Dictionary, cards: Array, knowledge: Dictionary, answers: Dictionary, bluffs: bool) -> float:
	if not view.get("world_options", {}).get("roles", false):
		return 1.0
	var ids: Array = view.people.map(func(p): return p.id)
	if reuse:
		var entry: Dictionary = _get_cache_entry(view, ids, cards, knowledge, answers, bluffs)
		var bridge = SolverBackend._bridge()
		if bool(entry.populated):
			var packed_w: int = SolverBackend.pack_world(world)
			var hit: PackedFloat64Array = bridge.RoleTryLookupMemoByHandle(int(entry.slot), ids.size(), -1, PackedInt32Array(), PackedInt64Array([packed_w]), int(entry.marked_mask), int(entry.mediums))
			if not hit.is_empty():
				return hit[0]
		var res: PackedFloat64Array = _eval_cs_weights(view, ids, [world], -1, PackedInt32Array(), cards, knowledge, answers, bluffs, true, int(entry.slot))
		entry["populated"] = true
		return res[0]
	return _eval_cs_weights(view, ids, [world], -1, PackedInt32Array(), cards, knowledge, answers, bluffs, false, -1)[0]

const BLUFF_WEIGHT = Tuning.Workshop.BLUFF_WEIGHT
## Tuning.Workshop.LISTED_GIFT_BLUFF_ODDS; a probe may set another (clear the caches with it).
static var listed_bluff_odds: float = Tuning.Workshop.LISTED_GIFT_BLUFF_ODDS

static func fits_table(view: Dictionary, universe: Array, cards: Array, knowledge: Dictionary, answers: Dictionary = {}, bluffs: bool = false, u_handle: int = -1, sub_indices: PackedInt32Array = PackedInt32Array()) -> PackedByteArray:
	var weights: PackedFloat64Array = fits_weights(view, universe, cards, knowledge, answers, bluffs, u_handle, sub_indices)
	var out = PackedByteArray()
	out.resize(weights.size())
	for i in range(weights.size()):
		out[i] = 1 if weights[i] > 0.0 else 0
	return out

static func fits_weights(view: Dictionary, universe: Array, cards: Array, knowledge: Dictionary, answers: Dictionary = {}, bluffs: bool = false, u_handle: int = -1, sub_indices: PackedInt32Array = PackedInt32Array()) -> PackedFloat64Array:
	if not SolverBackend.profiling_enabled:
		return _fits_weights_dispatch(view, universe, cards, knowledge, answers, bluffs, u_handle, sub_indices)
	var st: int = SolverBackend.begin_stage("world_domain")
	var out: PackedFloat64Array = _fits_weights_dispatch(view, universe, cards, knowledge, answers, bluffs, u_handle, sub_indices)
	SolverBackend.end_stage(st)
	return out

static func _fits_weights_dispatch(view: Dictionary, universe: Array, cards: Array, knowledge: Dictionary, answers: Dictionary, bluffs: bool, u_handle: int, sub_indices: PackedInt32Array) -> PackedFloat64Array:
	var bridge = SolverBackend._bridge()
	var n_worlds: int = sub_indices.size() if not sub_indices.is_empty() else (universe.size() if u_handle < 0 or not universe.is_empty() else int(bridge.GetUniverseSize(u_handle)))
	var out = PackedFloat64Array()
	if not view.get("world_options", {}).get("roles", false):
		out.resize(n_worlds)
		out.fill(1.0)
		return out
	if n_worlds == 0:
		return out
	var ids: Array = view.people.map(func(p): return p.id)
	if not reuse:
		return _eval_cs_weights(view, ids, universe, u_handle, sub_indices, cards, knowledge, answers, bluffs, false, -1)
	var entry: Dictionary = _get_cache_entry(view, ids, cards, knowledge, answers, bluffs)
	if bool(entry.populated):
		var fallback_all: PackedInt64Array = _pack_worlds_if_needed("RoleConstraints.coarse_masks", universe, u_handle)
		if u_handle >= 0:
			SolverBackend.record_boundary_call("RoleConstraints.coarse_masks", 0)
		var hit: PackedFloat64Array = bridge.RoleTryLookupMemoByHandle(int(entry.slot), ids.size(), u_handle, sub_indices, fallback_all, int(entry.marked_mask), int(entry.mediums))
		if not hit.is_empty():
			return hit
	var res: PackedFloat64Array = _eval_cs_weights(view, ids, universe, u_handle, sub_indices, cards, knowledge, answers, bluffs, true, int(entry.slot), int(entry.marked_mask), int(entry.mediums))
	entry["populated"] = true
	return res

static func _intern_role(role_map: Dictionary, role: String) -> int:
	if role_map.has(role):
		return int(role_map[role])
	var next_id: int = role_map.size()
	role_map[role] = next_id
	return next_id

static func _intern_token(tok_map: Dictionary, s: String) -> int:
	if tok_map.has(s):
		return int(tok_map[s])
	var next_id: int = tok_map.size() + 1
	tok_map[s] = next_id
	return next_id

static func _pack_worlds_if_needed(fn_name: String, universe: Array, u_handle: int) -> PackedInt64Array:
	if u_handle >= 0:
		return PackedInt64Array()
	var t0: int = Time.get_ticks_usec() if SolverBackend.profiling_enabled else 0
	var packed: PackedInt64Array = SolverBackend.pack_worlds(universe)
	var pack_u: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
	SolverBackend.record_boundary_call(fn_name, pack_u)
	return packed

static func _pack_eval_inputs(view: Dictionary, ids: Array, cards: Array, knowledge: Dictionary, answers: Dictionary, bluffs: bool, use_coarse_memo: bool, pre_marked_m: int = -1, pre_mediums_mask: int = -1) -> Dictionary:
	var live_cards: Array = _live_cards(cards)
	var routes_avail: bool = Activity.available(view)
	var routes_okay: bool = true
	var id_idx: Dictionary = {}
	for ii in range(ids.size()):
		id_idx[ids[ii]] = ii
	var forced_lamp := PackedInt32Array()
	if routes_avail:
		var r_dict: Dictionary = Activity.routes(view, _routing_cards(live_cards), answers, knowledge, not bluffs)
		routes_okay = bool(r_dict.get("okay", false))
		if routes_okay:
			var fl: Array = r_dict.get("forced_lamp", [])
			forced_lamp.resize(fl.size())
			for idx_f in range(fl.size()):
				forced_lamp[idx_f] = int(id_idx.get(fl[idx_f], -1))

	var t0: int = Time.get_ticks_usec() if SolverBackend.profiling_enabled else 0
	var role_map: Dictionary = _FIXED_ROLES.duplicate()
	var src_tokens: Dictionary = {}
	var martyr_tokens: Dictionary = {}
	var coroner_tokens: Dictionary = {}

	var view_empty: bool = view.is_empty()
	var chrono: Dictionary = view.get("chronology", {})
	var has_curse: bool = chrono.has("curse")
	var curse_exec_idx: int = -1
	var curse_from: int = 0
	var curse_until: int = 0
	if has_curse:
		var curse: Dictionary = chrono.curse
		curse_exec_idx = int(id_idx.get(str(curse.get("executed", "")), -1))
		curse_from = int(curse.get("from", 0))
		curse_until = int(curse.get("until", 0))

	var own_idx: int = int(id_idx.get(knowledge.get("self", ""), -1))
	var own_role_str: String = str(knowledge.get("own_role", ""))
	var own_role_id: int = -1
	if own_idx >= 0 and own_role_str in C.ROLES:
		own_role_id = _intern_role(role_map, own_role_str)
	else:
		own_idx = -1

	var pub_roles_dict: Dictionary = knowledge.get("public_roles", {})
	var pub_roles := PackedInt32Array()
	pub_roles.resize(pub_roles_dict.size() * 2)
	var pr_pos: int = 0
	for person in pub_roles_dict:
		pub_roles[pr_pos] = int(id_idx.get(person, -1))
		pub_roles[pr_pos + 1] = _intern_role(role_map, str(pub_roles_dict[person]))
		pr_pos += 2

	var marked_m: int = pre_marked_m if pre_marked_m >= 0 else marked_mask(ids, cards)
	var mediums_mask: int = pre_mediums_mask if pre_mediums_mask >= 0 else relay_mediums(ids, cards)
	var omen_all: int = 0
	for oc in cards:
		if oc.has("omen_claimants"):
			for ocl in oc.omen_claimants:
				var oi: int = int(id_idx.get(str(ocl), -1))
				if oi >= 0:
					omen_all |= 1 << oi

	var non_curse_exec: int = _non_curse_executed_mask(view, ids)
	var non_curse_rev_milli: int = int(round(Tuning.Workshop.REVENANT_NON_CURSE_WEIGHT * 1000.0))

	var header := PackedInt32Array([
		ids.size(),
		1 if bluffs else 0,
		1 if view_empty else 0,
		1 if has_curse else 0,
		curse_exec_idx,
		curse_from,
		curse_until,
		own_idx,
		own_role_id,
		1 if routes_avail else 0,
		1 if routes_okay else 0,
		1 if use_coarse_memo else 0,
		marked_m,
		mediums_mask,
		omen_all,  # the hanged Ill-Omened claimants whose windows cover these cards
		view.get("script_minions", []).size(),  # the Seer's Scion odds (0: unknown script)
		non_curse_exec,
		non_curse_rev_milli,
		# A Marked soul's chance of registering evil to the Archivist (the judge's Marked check
		# chance; the Gravedigger and Coroner read it in C#), and the Archivist's chance of then
		# naming a real Minion's role (sim/roles/archivist.gd), in thousandths.
		int(round(Tuning.Setup.MARKED_CHECK_CHANCE * 1000.0)),
		int(round(float(Tuning.Roles.ARCHIVIST.marked_real_role_chance) * 1000.0)),
		Maniac.kinds(view),  # who else may have attacked a Veteran (0: no Maniac on the script)
		# Whether a Coroner has told a whole list, which a reading may be missing from (slot 25).
		1 if live_cards.any(func(c): return not c.get("quoted", false) and CoronerList.told(c) and CoronerList.whole(c.data)) else 0,
		# How much less likely evil is to claim a gift that's really in play, for the gifts on a Coroner's list; 1000 (no matter) without one.
		int(round(listed_bluff_odds * 1000.0)) if live_cards.any(func(c): return not c.get("quoted", false) and CoronerList.told(c) and c.data.has("roles")) else 1000,
	])
	# Whom today's Demon may have risen after, and who was alive then: the pasts the kernel weighs (RoleConstraints.FitsViewSingle).
	for lh in _seer_later_hangings(view, ids, 0):
		header.append(int(lh[0]))
		header.append(int(lh[1]))

	var events: Array = view.get("timeline", {}).get("events", [])
	var has_timeline: bool = view.has("timeline")
	var c_count: int = live_cards.size()
	var card_ints := PackedInt32Array()
	card_ints.resize(c_count * _CARD_STRIDE)

	for c_idx in range(c_count):
		var card: Dictionary = live_cards[c_idx]
		var off: int = c_idx * _CARD_STRIDE
		var k_str: String = str(card.get("kind", ""))
		var kind_code: int = 0
		if k_str == "report":
			kind_code = 1
		elif k_str == "claim":
			kind_code = 2
		elif k_str == "secret_claim":
			kind_code = 3
		elif k_str == "totem":
			kind_code = 4
		elif k_str == "event" and card.get("event") == "martyr":
			kind_code = 5
		elif k_str == "town_hall":
			kind_code = 6
		elif k_str == "own_face":
			kind_code = 7
		card_ints[off] = kind_code

		var quoted: bool = bool(card.get("quoted", false))
		var inferred: bool = bool(card.get("inferred", false))
		var has_relay: bool = card.has("relay_source")
		var flags: int = 0
		if quoted:
			flags |= (1 << 0)
		if inferred:
			flags |= (1 << 1)
		if has_relay:
			flags |= (1 << 2)
		if bool(card.get("content_only", false)):
			flags |= (1 << 16) # RoleConstraints.FlagContentOnly
		if card.has("omen_claimants"):
			var c_omen: int = 0
			for ocl in card.omen_claimants:
				var oi: int = int(id_idx.get(str(ocl), -1))
				if oi >= 0:
					c_omen |= 1 << oi
			if c_omen != 0:
				flags |= (1 << 18) # RoleConstraints.FlagOmenWindow

		var passed: PackedInt32Array = passed_masks(view, card)
		card_ints[off + 24] = passed[0] | (passed[1] << 16)  # who passed it on (RoleConstraints.PassersEvil)

		var src_str: String = str(card.get("source", ""))
		var src_idx: int = int(id_idx.get(src_str, -1))
		var src_tok: int = _intern_token(src_tokens, src_str)
		card_ints[off + 2] = src_idx
		card_ints[off + 3] = src_tok

		var subj_val = card.get("subject", "")
		card_ints[off + 4] = int(id_idx.get(subj_val, -1)) if subj_val is String else -1

		var role_str: String = str(card.get("role", ""))
		if kind_code == 7:
			role_str = "changeling"  # what it says is in play (RoleConstraints.KindOwnFace)
		var role_id: int = _intern_role(role_map, role_str) if role_str != "" else -1
		card_ints[off + 5] = role_id

		if has_relay:
			var rel_str: String = str(card.relay_source)
			card_ints[off + 6] = int(id_idx.get(rel_str, -1))
			card_ints[off + 7] = _intern_token(src_tokens, rel_str)
			if not quoted:
				var rel_day: int = int(card.relay_observed_at.day)
				card_ints[off + 8] = rel_day
				if History.alive_at_night(view, rel_str, rel_day):
					flags |= (1 << 3)
			else:
				card_ints[off + 8] = -1
		else:
			card_ints[off + 6] = -1
			card_ints[off + 7] = -1
			card_ints[off + 8] = -1

		var c_night: int = int(card.get("night", -1))
		card_ints[off + 9] = c_night
		var data: Dictionary = card.get("data", {}) if card.get("data") is Dictionary else {}
		card_ints[off + 10] = int(data.get("night", -1))

		if kind_code == 1 and not quoted:
			if role_str == "martyr":
				if bool(data.get("evil", false)):
					flags |= (1 << 4)
					if History.executed(view, str(data.get("target", "")), int(card.get("observed_at", {}).get("day", -1))):
						flags |= (1 << 5)
			elif role_str == "sexton":
				var sx_night: int = int(data.get("night", -1))
				if sx_night >= 1:
					flags |= (1 << 12)
			elif role_str == "nightwatch":
				# The same face named twice on one block (Michael, Dec 12: read it literally): a
				# living Changeling was out there that night. Who may hold it, in slot 11: anyone
				# alive that night, if the script can deal one; nobody, so the list can't hold as
				# told, if it can't (RoleConstraints, FlagSameFace).
				var nw_seen: Array = data.get("seen", []) if data.get("seen") is Array else []
				var nw_unique: Dictionary = {}
				for nw_p in nw_seen:
					nw_unique[str(nw_p)] = true
				if nw_unique.size() < nw_seen.size():
					flags |= (1 << 17)
					var cl_mask: int = 0
					var script_minions: Array = view.get("script_minions", [])
					if script_minions.is_empty() or "changeling" in script_minions:
						for nw_i in range(ids.size()):
							if History.alive_at_night(view, str(ids[nw_i]), c_night):
								cl_mask |= (1 << nw_i)
					card_ints[off + 11] = cl_mask
					card_ints[off + 15] = _intern_role(role_map, "changeling")
			elif role_str == "veteran":
				var vet_mask: int = 0
				var demon_ev_v: bool = events.any(func(e): return e.kind in ["demon_death", "demon_attack"] and e.at.day == c_night)
				if not demon_ev_v and not view.people.is_empty():
					var blk: String = str(data.get("block", ""))
					# The Veteran learns the block the attacker came from: the Demon's home (Michael, Dec 8).
					for d_i in range(ids.size()):
						if view.people[d_i].home == blk:
							vet_mask |= (1 << d_i)
				card_ints[off + 11] = vet_mask
				# The attacker was the Demon of that night: who has been hanged since, whom today's may have risen after (Michael, Dec 28; maintenance A1).
				card_ints[off + 22] = hanged_since(view, ids, c_night)
				if Maniac.possible(view):
					card_ints[off + 20] = Maniac.can_hunt(view, ids, c_night)
					card_ints[off + 21] = Maniac.barred(view, ids)

		if kind_code == 1 or kind_code == 2 or kind_code == 3:
			card_ints[off + 12] = Chronology.tick(Chronology.statement_time(card))
		if kind_code == 3:
			# A claimed burden (docs/design/burdens.md): which world field the claim names.
			card_ints[off + 19] = burden_code(card)
			card_ints[off + 13] = forbidding_claim_tick(card, live_cards)
			if missed_forced_trigger(view, card, live_cards):
				flags |= (1 << 19) # RoleConstraints.FlagMissedTrigger
		if kind_code == 2:
			# Impossible pairs for unclaimed holders (Michael, Nov 21): the burdens the deal never
			# puts on this claimed role, as modifier-code bits; a good claimant can't hold one.
			card_ints[off + 13] = forbidden_burdens(card)

		if kind_code == 4: # totem
			var t_cands: int = 0
			for tid in data.get("candidates", []):
				var t_i: int = int(id_idx.get(tid, -1))
				if t_i >= 0:
					t_cands |= (1 << t_i)
			card_ints[off + 13] = t_cands
		elif kind_code == 5: # martyr event
			card_ints[off + 13] = int(id_idx.get(data.get("martyr", ""), -1))
			card_ints[off + 14] = int(id_idx.get(data.get("saved", ""), -1))
		elif kind_code == 6: # town_hall
			var th_roles: Array = data.get("roles", card.get("roles", []))
			if th_roles is Array and th_roles.size() == 2 and str(th_roles[0]) != "" and str(th_roles[1]) != "" and str(th_roles[0]) != str(th_roles[1]):
				card_ints[off + 13] = _intern_role(role_map, str(th_roles[0]))
				card_ints[off + 14] = _intern_role(role_map, str(th_roles[1]))
				var th_ans: Dictionary = answers.get(card.get("id", ""), {})
				var th_pick: String = str(th_ans.get("in_play_role", ""))
				card_ints[off + 15] = 0 if th_pick == "" else (1 if th_pick == str(th_roles[0]) else (2 if th_pick == str(th_roles[1]) else 3))
			else:
				card_ints[off + 13] = -1
				card_ints[off + 14] = -1
				card_ints[off + 15] = 3
		elif kind_code == 1: # report
			if role_str == "gravedigger":
				if not has_timeline:
					flags |= (1 << 6)
				else:
					var gd_night: int = c_night if c_night >= 0 else int(card.get("observed_at", {}).get("day", -1))
					if History.executed(view, str(data.get("executed", "")), gd_night):
						flags |= (1 << 6)
			else:
				flags |= (1 << 6)

			var pair_mask: int = 0
			for person in data.get("pair", []):
				var p_i: int = int(id_idx.get(person, -1))
				if p_i < 0:
					pair_mask = -1
					break
				pair_mask |= (1 << p_i)
			card_ints[off + 13] = pair_mask

			var ans: Dictionary = answers.get(card.get("id", ""), {})
			var sel_mask: int = 0
			for person in ans.get("positive", []):
				var s_i: int = int(id_idx.get(person, -1))
				if s_i < 0:
					sel_mask = -1
					break
				sel_mask |= (1 << s_i)
			card_ints[off + 14] = sel_mask

			var rdef = C.role_def(role_str)
			if rdef != null and rdef.shape == "ROLE_IN_GROUP":
				flags |= (1 << 7)
				if rdef.marked_registers:
					flags |= (1 << 8)
				if rdef.role_group_key == "pair":
					card_ints[off + 15] = 0
					card_ints[off + 16] = -1
				else:
					card_ints[off + 15] = 1
					card_ints[off + 16] = int(id_idx.get(data.get(rdef.role_group_key, ""), -1))
				match rdef.role_target_pool:
					"minion":
						card_ints[off + 17] = 1
					"demon":
						card_ints[off + 17] = 2
					"any":
						card_ints[off + 17] = 3
					_:
						card_ints[off + 17] = 0
				var read_role: String = str(data.get("role", ""))
				if C.ROLES.get(read_role, {}).get("align") == "evil":
					flags |= (1 << 9)
				# Any kind of Demon is the Demon here: one place, whichever kind a Gravedigger found (Codex on #1571).
				card_ints[off + 18] = _intern_role(role_map, "demon" if C.is_demon(read_role) else read_role)
				if rdef.role_group_key == "pair" and rdef.role_target_pool == "minion":
					# Who was hanged since: one of them may have been the Demon then, and today's Demon the Scion (Michael, Dec 25 and 27).
					card_ints[off + 11] = hanged_since(view, ids, c_night if c_night >= 0 else int(card.get("observed_at", {}).get("day", -1)))
			elif role_str == "chronicler":
				# Its three hold a Minion of the case's beginning, so it says who the first Demon can't have been.
				for tp in data.get("trio", []):
					if id_idx.has(tp):
						card_ints[off + 20] |= 1 << int(id_idx[tp])
				flags |= (1 << 22) # FlagStartTrio
			elif role_str == "gainsayer":
				if C.is_minion(str(data.get("minion", ""))):
					flags |= (1 << 20) # FlagExcludesRole
					card_ints[off + 18] = _intern_role(role_map, str(data.minion))
			elif role_str == "coroner":
				var e_tgt: String = str(data.get("target", ""))
				card_ints[off + 16] = int(id_idx.get(e_tgt, -1))
				card_ints[off + 17] = _intern_token(coroner_tokens, e_tgt) if e_tgt != "" else 0
				card_ints[off + 18] = int(data.get("chosen", 0))  # it chooses once: a second day is a clash
				if CoronerList.reads(data):
					flags |= (1 << 14)
					if data.has("align"):
						flags |= (1 << 8)
						if str(data.align) == "evil":
							flags |= (1 << 9)
					if CoronerList.whole(data):
						flags |= (1 << 21) # FlagCoronerWhole
					var ex_obs_day: int = int(card.get("observed_at", {}).get("day", -1))
					if not has_timeline or History.died_before_morning(view, e_tgt, ex_obs_day):
						flags |= (1 << 13)
					card_ints[off + 19] = int(view.get("timeline", {}).get("death_ticks", {}).get(e_tgt, -1))
					# The roles on it, 30 to a slot: all in 20-21, the Minions' again in 22-23. A Demon is always in play,
					# whoever holds it now, so it asks nothing of the town.
					for lr in data.get("roles", []):
						if C.is_demon(str(lr)):
							continue
						var lr_id: int = _intern_role(role_map, str(lr))
						if lr_id >= 60:
							continue
						card_ints[off + 20 + lr_id / 30] |= 1 << (lr_id % 30)
						if C.is_minion(str(lr)):
							card_ints[off + 22 + lr_id / 30] |= 1 << (lr_id % 30)
				elif bool(data.get("assigned", false)):
					flags |= (1 << 15)
			elif role_str == "registrar":
				var reg_meta: int = _pack_registrar_card(data, ids, role_map, card_ints, off)
				card_ints[off + 23] = reg_meta
			elif role_str == "martyr":
				var m_tgt: String = str(data.get("target", ""))
				card_ints[off + 16] = int(id_idx.get(m_tgt, -1))
				card_ints[off + 17] = _intern_token(martyr_tokens, m_tgt) if m_tgt != "" else 0
				# The condemned's hanging time: one the Revenant turned evil registers evil at a
				# hanging inside the curse, so the declaration fails (Codex, #183). Slots 20-22
				# are the Registrar's.
				card_ints[off + 20] = History.hanged_while_alive_tick(view, m_tgt, str(card.get("source", ""))) if (flags & (1 << 4)) != 0 else -1
			elif role_str == "seer":
				if bool(data.get("yes", false)):
					flags |= (1 << 10)
				var reg: String = str(ans.get("registration", ""))
				var reg_code: int = 0
				if reg == "demon":
					reg_code = 1
				elif reg == "red_herring":
					reg_code = 2
				elif reg == "marked":
					reg_code = 3
				card_ints[off + 19] = reg_code
				# A reading from before a Scion rose reads the Demon of its night (reading-note gap 1, Nov 21): who was hanged since.
				card_ints[off + 11] = hanged_since(view, ids, c_night)

		# Whom its gift chose while they lived, for a Coroner's list to bear out (RoleConstraints.SlotChose).
		if header[21] != 0 and kind_code == 1 and not quoted:
			var chose_m: int = 0
			for cp in CoronerList.chose(view, card):
				var cp_i: int = int(id_idx.get(cp, -1))
				if cp_i >= 0:
					chose_m |= 1 << cp_i
			card_ints[off + 25] = chose_m

		card_ints[off + 1] = flags

	var pack_u: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
	SolverBackend.record_boundary_call("RoleConstraints.fits_weights", pack_u)
	return {"header": header, "pub_roles": pub_roles, "forced_lamp": forced_lamp, "card_ints": card_ints, "live_cards": live_cards, "role_map": role_map, "id_idx": id_idx}

static func _eval_cs_weights(view: Dictionary, ids: Array, universe: Array, u_handle: int, sub_indices: PackedInt32Array, cards: Array, knowledge: Dictionary, answers: Dictionary, bluffs: bool, use_coarse_memo: bool, memo_slot: int = -1, pre_marked_m: int = -1, pre_mediums_mask: int = -1) -> PackedFloat64Array:
	var packed: Dictionary = _pack_eval_inputs(view, ids, cards, knowledge, answers, bluffs, use_coarse_memo, pre_marked_m, pre_mediums_mask)
	var fallback_worlds: PackedInt64Array = _pack_worlds_if_needed("RoleConstraints.fits_weights", universe, u_handle)
	if memo_slot >= 0:
		return SolverBackend._bridge().RoleFitsWeightsMemoByHandle(memo_slot, u_handle, sub_indices, fallback_worlds, packed.header, packed.pub_roles, packed.forced_lamp, packed.card_ints)
	return SolverBackend._bridge().RoleFitsWeightsByHandle(u_handle, sub_indices, fallback_worlds, packed.header, packed.pub_roles, packed.forced_lamp, packed.card_ints)

## Which of `swap_card_ids` fits_weights_batch can take exactly (Lantern, Dec 20, on #1175).
## The batch reads one set of routes (okay and forced_lamp, from the unswapped cards) for every
## swap and for its declaration-only tables, where _fits_over routes each card set afresh: the
## swapped cards, neutral and personal, and their all-claims declaration set. Turning a route
## report (a Night Watch, Sexton, Medium...) into a claim can change those routes, so a swap
## joins the batch only when every route it would read in _fits_over matches the one the batch
## uses. Returns 1 per swap that matches, 0 per swap that must take the old path (all 0 when
## the declaration routes differ, since every swap reads those).
static func batch_routes_match(view: Dictionary, cards: Array, personal: Dictionary, swap_card_ids: Array) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(swap_card_ids.size())
	out.fill(1)
	if swap_card_ids.is_empty() or not Activity.available(view):
		return out
	var has_personal: bool = not personal.is_empty()
	# What the batch uses: the neutral routes of the unswapped cards (as _pack_eval_inputs with
	# no knowledge and bluffs on), and the personal okay with the neutral forced_lamp.
	var base_n: Dictionary = Activity.routes(view, _routing_cards(_live_cards(cards)), {}, {}, false)
	var base_ok: bool = bool(base_n.get("okay", false))
	var base_fl: Array = base_n.get("forced_lamp", []) if base_ok else []
	var pers_ok: bool = base_ok
	if has_personal:
		pers_ok = bool(Activity.routes(view, _routing_cards(_live_cards(cards)), {}, personal, false).get("okay", false))
	var used_n: Array = [base_ok, base_fl]
	var used_p: Array = [pers_ok, base_fl if pers_ok else []]
	var same := func(r: Dictionary, used: Array) -> bool:
		var ok: bool = bool(r.get("okay", false))
		return [ok, r.get("forced_lamp", []) if ok else []] == used
	# The declaration-only set (_fits_over): every report a claim with no content. It is the
	# same for every swap, since the swapped card is already a claim there.
	var decl: Array = []
	for c in cards:
		var cl: Dictionary = c
		if c.get("kind", "") == "report":
			cl = c.duplicate()
			cl.kind = "claim"
			cl.data = {}
		decl.append(cl)
	var decl_routing: Array = _routing_cards(_live_cards(decl))
	if not same.call(Activity.routes(view, decl_routing, {}, {}, false), used_n) \
		or (has_personal and not same.call(Activity.routes(view, decl_routing, {}, personal, false), used_p)):
		out.fill(0)
		return out
	for s in range(swap_card_ids.size()):
		var sid: String = str(swap_card_ids[s])
		var swapped: Array = []
		for c in cards:
			if str(c.get("id", "")) != sid:
				swapped.append(c)
				continue
			var cl: Dictionary = c.duplicate()
			cl.kind = "claim"
			cl.data = {}
			swapped.append(cl)
		var s_routing: Array = _routing_cards(_live_cards(swapped))
		if not same.call(Activity.routes(view, s_routing, {}, {}, false), used_n) \
			or (has_personal and not same.call(Activity.routes(view, s_routing, {}, personal, false), used_p)):
			out[s] = 0
	return out

## Evaluates N single-report-to-claim swaps over `u_handle` in one C# call (case 58715 part 2).
static func fits_weights_batch(view: Dictionary, u_handle: int, cards: Array, personal: Dictionary, swap_card_ids: Array, default_err: float, w_all: PackedFloat64Array, rs_weights: PackedFloat64Array = PackedFloat64Array(), mc_pack: Dictionary = {}, cf_weights: PackedFloat64Array = PackedFloat64Array()) -> PackedFloat64Array:
	var ids: Array = view.people.map(func(p): return p.id)
	var packed: Dictionary = _pack_eval_inputs(view, ids, cards, {}, {}, true, true)
	var live_cards: Array = packed.live_cards
	var role_map: Dictionary = packed.role_map
	var id_idx: Dictionary = packed.id_idx
	var base_header: PackedInt32Array = packed.header
	var has_personal: int = 0 if personal.is_empty() else 1
	var pers_header := PackedInt32Array()
	var pers_pub_roles := PackedInt32Array()
	var mc_self_idx: int = -1
	if has_personal != 0:
		pers_header = base_header.duplicate()
		mc_self_idx = int(id_idx.get(str(personal.get("self", "")), -1))
		var own_idx: int = int(id_idx.get(personal.get("self", ""), -1))
		var own_role_str: String = str(personal.get("own_role", ""))
		var own_role_id: int = -1
		if own_idx >= 0 and own_role_str in C.ROLES:
			own_role_id = _intern_role(role_map, own_role_str)
		else:
			own_idx = -1
		pers_header[7] = own_idx
		pers_header[8] = own_role_id
		if Activity.available(view):
			var pers_r: Dictionary = Activity.routes(view, _routing_cards(live_cards), {}, personal, false)
			var p_ok: bool = bool(pers_r.get("okay", false))
			pers_header[10] = 1 if p_ok else 0
			if p_ok:
				var p_fl: Array = pers_r.get("forced_lamp", [])
				var b_fl: PackedInt32Array = packed.forced_lamp
				if p_fl.size() != b_fl.size():
					return PackedFloat64Array()
				for fi in range(p_fl.size()):
					if int(id_idx.get(p_fl[fi], -1)) != b_fl[fi]:
						return PackedFloat64Array()
		var pr_dict: Dictionary = personal.get("public_roles", {})
		pers_pub_roles.resize(pr_dict.size() * 2)
		var pr_pos: int = 0
		for person in pr_dict:
			pers_pub_roles[pr_pos] = int(id_idx.get(person, -1))
			pers_pub_roles[pr_pos + 1] = _intern_role(role_map, str(pr_dict[person]))
			pr_pos += 2
	var report_indices := PackedInt32Array()
	var report_forbidden := PackedInt32Array()
	var card_idx_by_id: Dictionary = {}
	var card_forb_by_id: Dictionary = {}
	for i in range(live_cards.size()):
		var c: Dictionary = live_cards[i]
		if c.get("kind", "") == "report":
			var cl: Dictionary = c.duplicate()
			cl.kind = "claim"
			var fb: int = forbidden_burdens(cl)
			report_indices.append(i)
			report_forbidden.append(fb)
			var cid: String = str(c.get("id", ""))
			card_idx_by_id[cid] = i
			card_forb_by_id[cid] = fb
	var swap_indices := PackedInt32Array()
	var swap_forbidden := PackedInt32Array()
	for sid in swap_card_ids:
		var s_key: String = str(sid)
		swap_indices.append(int(card_idx_by_id[s_key]))
		swap_forbidden.append(int(card_forb_by_id[s_key]))
	var mc_card_specs: PackedInt32Array = mc_pack.get("card_specs", PackedInt32Array())
	var mc_block_masks: PackedInt32Array = mc_pack.get("block_masks", PackedInt32Array())
	var mc_card_indices := PackedInt32Array()
	if not mc_card_specs.is_empty():
		var mc_ids: Array = mc_pack.get("card_ids", [])
		mc_card_indices.resize(mc_ids.size())
		for mi in range(mc_ids.size()):
			mc_card_indices[mi] = int(card_idx_by_id.get(str(mc_ids[mi]), -1))
	return SolverBackend._bridge().RoleFitsWeightsBatch(
		u_handle, PackedInt32Array(), PackedInt64Array(),
		base_header, packed.pub_roles, packed.forced_lamp, packed.card_ints,
		has_personal, pers_header, pers_pub_roles,
		report_indices, report_forbidden, swap_indices, swap_forbidden,
		default_err, w_all, rs_weights, mc_card_specs, mc_card_indices, mc_block_masks, float(Tuning.Setup.MARKED_CHECK_CHANCE), mc_self_idx, cf_weights
	)

static func coarse_mask(people: int, world: Dictionary, marked_m: int, mediums: int) -> int:
	var t0: int = Time.get_ticks_usec() if SolverBackend.profiling_enabled else 0
	var packed: int = SolverBackend.pack_world(world)
	var pack_u: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
	SolverBackend.record_boundary_call("RoleConstraints.coarse_mask", pack_u)
	var cs_val: int = int(SolverBackend._bridge().RoleCoarseMask(people, packed, marked_m, mediums))
	return cs_val

static func coarse_masks(people: int, universe: Array, marked_m: int, mediums: int, u_handle: int = -1, sub_indices: PackedInt32Array = PackedInt32Array()) -> PackedInt64Array:
	if not SolverBackend.profiling_enabled:
		return _coarse_masks_dispatch(people, universe, marked_m, mediums, u_handle, sub_indices)
	var st: int = SolverBackend.begin_stage("world_domain")
	var out: PackedInt64Array = _coarse_masks_dispatch(people, universe, marked_m, mediums, u_handle, sub_indices)
	SolverBackend.end_stage(st)
	return out

static func _coarse_masks_dispatch(people: int, universe: Array, marked_m: int, mediums: int, u_handle: int, sub_indices: PackedInt32Array) -> PackedInt64Array:
	var fallback: PackedInt64Array = _pack_worlds_if_needed("RoleConstraints.coarse_masks", universe, u_handle)
	if u_handle >= 0:
		SolverBackend.record_boundary_call("RoleConstraints.coarse_masks", 0)
	var cs_out: PackedInt64Array = SolverBackend._bridge().RoleCoarseMasksByHandle(people, u_handle, sub_indices, fallback, marked_m, mediums)
	return cs_out

static func _coarse_mask_gd(people: int, world: Dictionary, marked_m: int, mediums: int) -> int:
	var n: int = people + 1
	var mk: int = int(world.marked)
	var m_val: int = (mk + 1) if (marked_m != 0 and mk >= 0 and (marked_m & (1 << mk)) != 0) else 0
	var mask: int = (int(world.evil) * n + int(world.get("demon", -1)) + 1) * n + m_val
	if mediums != 0:
		var mod: int = SolverBackend.modifier_code(world) if world.has("modifier") else 1
		var tellers: int = mediums & 0xFFFF
		var claimants: int = (mediums >> 16) & 0xFFFF
		var held: int = int(world.get("holders", 0)) & ((tellers | claimants) if mod == 0 else (0 if mod == 1 else claimants))
		mask = (mask * (1 << people) + held) * 5 + ((mod + 1) if held != 0 else 0)
	if world.has("converted"):
		mask = mask * n + int(world.converted) + 1
	return mask

## The people whose holding a burden changes the role check, so the coarse memo key
## (coarse_mask) must tell them apart. Low 16 bits: Medium relayers and the teller of every
## reading, who matter only as the Delusional (in play a Delusional teller's reading content
## isn't checked; Codex, #183). High 16 bits: whoever claims a burden other than Marked (their
## claim is checked in good worlds) and the hanged Ill-Omened claimants (the omen window),
## who matter for any burden but Marked (Argon, Nov 21).
## Impossible pairs (forbidden_burdens) are handled as a 1-bit kill state rather than here.
static func relay_mediums(ids: Array, cards: Array) -> int:
	assert(ids.size() <= 15, "relay_mediums packs two masks into a signed 32-bit int")
	var bits: int = 0
	var claim_bits: int = 0
	for card in cards:
		if card.get("quoted", false):
			continue
		if card.has("relay_source"):
			var medium: int = ids.find(card.relay_source)
			if medium >= 0:
				bits |= 1 << medium
		# Independent of the relay: a relayed reading needs its teller in the key too, and so
		# does whoever claims to be the Delusional (their claim is checked in good worlds).
		for c in card.get("omen_claimants", []):
			var oi: int = ids.find(str(c))
			if oi >= 0:
				claim_bits |= 1 << oi
		var teller: int = ids.find(str(card.get("source", "")))
		if teller < 0:
			continue
		if card.get("kind", "") == "report":
			bits |= 1 << teller
		elif burden_code(card) > 0 and str(card.data.secret_kind) != "marked":
			claim_bits |= 1 << teller
	return bits | (claim_bits << 16)

## Who passed on a reading heard only second-hand (`passed_by`, SharedLedger.passers), as bits of the
## people, and which of them said it while a Revenant's curse was on: [passers, under the curse].
static func passed_masks(view: Dictionary, card: Dictionary) -> PackedInt32Array:
	var out := PackedInt32Array([0, 0])
	if not card.has("passed_by") or card.get("quoted", false) or card.get("content_only", false):
		return out
	var curse: Dictionary = view.get("chronology", {}).get("curse", {})
	for via in card.passed_by:
		var i: int = -1
		for j in range(view.people.size()):
			if str(view.people[j].id) == str(via):
				i = j
		if i < 0:
			return PackedInt32Array([0, 0])  # passed on by someone who isn't a suspect: not made up
		out[0] |= 1 << i
		# Under the curse only if every telling was: the first and the last tell, as there's one curse.
		var told: Dictionary = card.passed_by[via]
		var ticks: Array = [Chronology.tick(told), Chronology.tick(told.get("last", told))]
		if not curse.is_empty() and ticks.all(func(t): return t >= int(curse.from) and t < int(curse.until)):
			out[1] |= 1 << i
	return out

## The Medium who told what a dead person had read, packed as passed_masks: where that Medium is evil the account is made up, and says nothing
## of the town (Michael, Dec 28: "Fix the Medium"). [0, 0] for any other card. In puzzles a relay stays hard, as in the role check.
static func relay_masks(view: Dictionary, card: Dictionary) -> PackedInt32Array:
	var out := PackedInt32Array([0, 0])
	# A claim too: a doubted reading is swapped for the bare claim it leaves, which came through that Medium as well (Lantern, Dec 29; #1666).
	if not card.has("relay_source") or str(card.get("kind", "")) not in ["report", "claim"] or card.get("quoted", false) or card.get("content_only", false) \
			or card.get("testimony_only", false) or not Domain.live(view):
		return out
	for j in range(view.people.size()):
		if str(view.people[j].id) == str(card.relay_source):
			out[0] = 1 << j
			var curse: Dictionary = view.get("chronology", {}).get("curse", {})
			var t: int = Chronology.tick(card.get("relay_observed_at", {"day": 0}))
			if not curse.is_empty() and t >= int(curse.from) and t < int(curse.until):
				out[1] = 1 << j
	return out

## Who must all be evil for `card` to be made up, for what can hold only one such group: who passed it on, or else its Medium.
static func inventors(view: Dictionary, card: Dictionary) -> PackedInt32Array:
	var passed: PackedInt32Array = passed_masks(view, card)
	return passed if passed[0] != 0 else relay_masks(view, card)

## Keeps `card`, a gift declared only second-hand, with the others for the same reader and gift: the most it's
## heard at, and everyone who passed any of them on. A passer counts as under the curse only if each telling was.
static func _add_passed_on(into: Dictionary, dkey: String, card: Dictionary, by: PackedInt32Array) -> void:
	var weight: float = float(card.get("hearing_weight", 1.0))
	if not into.has(dkey):
		into[dkey] = {"card": card, "weight": weight, "by": by}
		return
	var had: Dictionary = into[dkey]
	var before: PackedInt32Array = had.by
	had.by = PackedInt32Array([before[0] | by[0], (before[1] | by[1]) & ~((before[0] & ~before[1]) | (by[0] & ~by[1]))])
	if weight > float(had.weight):
		had.weight = weight
		had.card = card

## Whether everyone who passed the reading on was evil when they said it, in this world.
static func passers_evil(world: Dictionary, passed: PackedInt32Array) -> bool:
	var bad: int = int(world.get("evil", 0))
	var turned: int = int(world.get("converted", -1))
	if turned >= 0:
		bad |= passed[1] & (1 << turned)
	return passed[0] != 0 and (passed[0] & ~bad) == 0

static func _live_cards(cards: Array) -> Array:
	return cards.filter(func(card): return not card.get("testimony_only", false))

static func _routing_cards(cards: Array) -> Array:
	var out: Array = cards.duplicate()
	for card in cards:
		if card.has("relay_source") and not card.get("quoted", false):
			out.append({"kind": "claim", "source": card.relay_source, "role": "medium", "inferred": true})
	return out

## Per-person bitmask of people whose Marked status is read by RoleConstraints on `cards`.
## Replaces the global seer_flag boolean so CoarseMask only splits on people actually named
## by an evil-detecting reading or Marked claim (shrinking the x8 Marked multiplier to x(k+1)).
static func marked_mask(ids: Array, cards: Array) -> int:
	var mask: int = 0
	for c in cards:
		if c.get("quoted", false) or c.get("testimony_only", false):
			continue
		var kind: String = str(c.get("kind", ""))
		var data: Dictionary = c.get("data", {}) if c.get("data") is Dictionary else {}
		if kind == "secret_claim":
			if burden_claims_bind and not c.get("content_only", false) and str(data.get("secret_kind", "")) == "marked":
				var si: int = ids.find(str(c.get("source", "")))
				if si >= 0:
					mask |= 1 << si
			continue
		if kind != "report":
			continue
		var role: String = str(c.get("role", ""))
		if role == "seer":
			for person in data.get("pair", []):
				var pi: int = ids.find(str(person))
				if pi >= 0:
					mask |= 1 << pi
		elif role == "martyr" or role == "coroner" or role == "registrar":
			var ti: int = ids.find(str(data.get("target", "")))
			if ti >= 0:
				mask |= 1 << ti
		else:
			var rdef = C.role_def(role)
			if rdef != null and rdef.shape == "ROLE_IN_GROUP" and rdef.marked_registers:
				if rdef.role_group_key == "pair":
					for person in data.get("pair", []):
						var pi: int = ids.find(str(person))
						if pi >= 0:
							mask |= 1 << pi
				else:
					var gi: int = ids.find(str(data.get(rdef.role_group_key, "")))
					if gi >= 0:
						mask |= 1 << gi
	return mask

static func seer_flag(cards: Array) -> bool:
	# Counting readings a Marked person sways read world.marked too (Solver.marked_counts).
	return cards.any(func(c): return not c.get("quoted", false) and (c.get("role") in ["seer", "archivist", "gravedigger", "martyr", "augur", "coroner", "registrar", "dowser", "hearthwitch", "surveyor", "magistrate"]
		or (burden_claims_bind and c.get("kind", "") == "secret_claim" and str(c.get("data", {}).get("secret_kind", "")) == "marked")))

const FORBIDDEN_STRIDE = 5  # RoleConstraints.ForbiddenStride

## Packs [source, relayer, stmt_tick, forbidden_bits, passers] (FORBIDDEN_STRIDE) for every claim card with
## forbidden_burdens != 0 so CaseEvalKernel can key impossible pairs as a single bit.
static func forbidden_specs(view: Dictionary, ids: Array, cards: Array) -> PackedInt32Array:
	var out := PackedInt32Array()
	for card in cards:
		var fb: int = forbidden_burdens(card)
		if fb == 0:
			continue
		var src: int = ids.find(str(card.get("source", "")))
		var rel: int = ids.find(str(card.relay_source)) if card.has("relay_source") else -1
		var tick: int = Chronology.tick(Chronology.statement_time(card))
		out.append(src)
		out.append(rel)
		out.append(tick)
		out.append(fb)
		var passed: PackedInt32Array = passed_masks(view, card)
		out.append(passed[0] | (passed[1] << 16))  # who passed the gift on, if heard only second-hand
	return out

## Impossible pairs for unclaimed holders (Michael, Nov 21): the burdens the deal's placement
## table never puts on this card's claimed role (ScriptDef.placement_allows), as bits of the
## world's modifier code (1 << burden_code - 1), for an unquoted own role claim; 0 otherwise.
## The role check makes a world impossible where its claimant, good when they claimed the
## role, holds one of them. Read from the table, not a list of roles.
static func forbidden_burdens(card: Dictionary) -> int:
	if not burden_claims_bind or str(card.get("kind", "")) != "claim" or card.get("quoted", false) or card.get("content_only", false) \
			or card.get("inferred", false) or card.get("testimony_only", false):
		return 0
	var role: String = str(card.get("role", ""))
	if role == "":
		return 0
	var bits: int = 0
	for kind in BURDEN_CODES:
		if not ScriptDef.placement_allows(kind, role):
			bits |= 1 << (int(BURDEN_CODES[kind]) - 1)
	return bits

## A claimed burden this card's claimant must hold if good (0 for none, or the switch off).
## Only a person's own claim binds: someone retelling another's burden is not claiming it.
static func burden_code(card: Dictionary) -> int:
	if not burden_claims_bind or card.get("kind", "") != "secret_claim" or card.get("quoted", false) or card.get("content_only", false):
		return 0
	var subject = card.get("subject", "")
	if str(subject[0] if subject is Array and not subject.is_empty() else subject) != str(card.get("source", "")):
		return 0
	return int(BURDEN_CODES.get(str(card.get("data", {}).get("secret_kind", "")), 0))

## A burden claim after a missed forced trigger (Michael, Nov 22; ScriptDef.FORCED_CLAIM_TRIGGERS):
## the claimant was nominated earlier, unsilenced, and didn't claim the burden then, so they
## can't be its real holder. Read only from the public record (nominations, silencings) and
## the claimant's tellings. Sets FlagMissedTrigger on the claim card.
## Impossible pairs (Michael, Nov 21): the deal never puts some burdens on some gifts
## (ScriptDef.PLACEMENT_RULES: Unrequited never on a night-walking gift, the Rumormonger never
## a burden's lone holder), so a good person can't truly claim both. The statement time of the
## claimant's earliest own role claim that the placement table rules out alongside this burden
## claim, or -1. Read from the table, not a list of roles.
## The ids of the burden claims among `cards` that missed a forced trigger, for cache keys:
## the flag reads nominations, a soft event the keys' timelines leave out.
static func missed_triggers(view: Dictionary, cards: Array) -> Array:
	var out: Array = []
	for c in cards:
		if missed_forced_trigger(view, c, cards):
			out.append(str(c.get("id", "")))
	return out

static func missed_forced_trigger(view: Dictionary, card: Dictionary, cards: Array) -> bool:
	if burden_code(card) == 0:
		return false
	var kind: String = str(card.data.secret_kind)
	if str(ScriptDef.FORCED_CLAIM_TRIGGERS.get(kind, "")) != "nominated":
		return false
	var who: String = str(card.get("source", ""))
	# The claimant's first telling of this burden, among every card the listener holds.
	var first: int = _first_told_tick(card)
	for c in view.get("cards", []) + cards:
		if burden_code(c) == burden_code(card) and str(c.get("source", "")) == who:
			first = mini(first, _first_told_tick(c))
	# The public record only: nominations, and who was silenced that day (a silenced nominee
	# can't speak, so its silence says nothing).
	var events: Array = view.get("timeline", {}).get("events", [])
	var silenced: Dictionary = {}
	for e in events:
		if str(e.get("kind", "")) == "silenced" and who in e.get("subjects", []):
			silenced[int(e.get("at", {}).get("day", -1))] = true
	for e in events:
		if str(e.get("kind", "")) != "nomination" or not who in e.get("subjects", []):
			continue
		var day: int = int(e.get("at", {}).get("day", -1))
		if day < 0 or silenced.has(day):
			continue
		if day * 4 + 2 < first:  # nominated (the evening meeting) before ever claiming it
			return true
	return false

static func forbidding_claim_tick(card: Dictionary, cards: Array) -> int:
	if burden_code(card) == 0:
		return -1
	var kind: String = str(card.data.secret_kind)
	var src: String = str(card.get("source", ""))
	var out: int = -1
	for c in cards:
		if str(c.get("kind", "")) != "claim" or c.get("quoted", false) or c.get("content_only", false) or c.get("inferred", false) \
				or c.get("testimony_only", false) or c.has("passed_by") or str(c.get("source", "")) != src:
			continue  # a gift heard only second-hand isn't surely its reader's word (its own card says when it binds)
		var role: String = str(c.get("role", ""))
		if role == "" or ScriptDef.placement_allows(kind, role):
			continue
		var t: int = Chronology.tick(Chronology.statement_time(c))
		out = t if out < 0 else mini(out, t)
	return out

## Measurement switch: when >= 0, every claimed burden takes this factor instead.
static var burden_factor_override: float = -1.0
static var _names_evil_cache: Dictionary = {}

## Whether an unquoted reading card points at `who` being evil: over the deal's worlds, its
## content holds more often where `who` is evil than where they're good and hold no burden
## (a Seer's yes in a pair with them, a Dowser count over a group with them). General: read
## off the judge, no list of gifts.
static func names_evil(view: Dictionary, card: Dictionary, who: int) -> bool:
	if card.get("kind", "") != "report" or card.get("quoted", false) or ids_of(view).find(str(card.get("source", ""))) == who:
		return false
	var Solver = load("res://workshop/solver.gd")
	# Keyed on the card's content as well as its id: a later case can reuse an id for a
	# different reading (audit Nov 27, Part 4 item 5).
	var key: String = str([Solver._universe_key(view), str(card.get("id", "")), str(card.get("source", "")), str(card.get("role", "")), hash(card.get("data", {})), who])
	if _names_evil_cache.has(key):
		return bool(_names_evil_cache[key])
	var worlds: Array = Solver.universe(view)
	var table: PackedByteArray = Solver.reading_holds_table(view, card)
	var e_n := 0
	var e_h := 0
	var g_n := 0
	var g_h := 0
	for i in range(mini(worlds.size(), table.size())):
		var w: Dictionary = worlds[i]
		if int(w.evil) & (1 << who):
			e_n += 1
			e_h += int(table[i])
		elif int(w.get("marked", -1)) != who and not (int(w.get("holders", 0)) & (1 << who)):
			g_n += 1
			g_h += int(table[i])
		if _names_evil_cache.size() > 4096:
			_names_evil_cache.clear()
	var evil_rate: float = float(e_h) / float(e_n) if e_n > 0 else 0.0
	var good_rate: float = float(g_h) / float(g_n) if g_n > 0 else 0.0
	var out: bool = evil_rate > good_rate * 1.05 + 1e-9
	_names_evil_cache[key] = out
	return out

static var _burden_share_cache: Dictionary = {}

## The share of the deal's worlds with `who` good in which they hold burden `kind`.
static func _deal_share(view: Dictionary, who: int, kind: String) -> float:
	# Over the worlds the listener can't rule out: what it knows of its own burden narrows who
	# else can hold one (CaseEval._own_burden_ok), and a neutral claim must stay neutral there.
	var ob: Dictionary = view.get("own_burden", {})
	var me: int = ids_of(view).find(str(ob.get("self", ""))) if not ob.is_empty() else -1
	# Domain.worlds is symmetric across players, so the share only depends on whether the
	# listener knows its own burden, whether it is the claimant, and its known burden kind.
	# Its own Delusional worlds carry their prior's weight (shared Delusion doubt, Nov 22), as
	# in the judge's sums, so a neutral claim stays neutral against them too.
	var classes = preload("res://workshop/case_eval_classes.gd")
	var dw: float = classes.own_delusion_weight(view, classes.own_delusion_prior(view, {})) if me >= 0 else 1.0
	var ckey: String = str([ids_of(view), view.get("evil_count", 0), view.get("world_options", {}).get("modifiers", []), kind, me >= 0, me == who, str(ob.get("kind", "")) if me >= 0 else "", dw])
	if not _burden_share_cache.has(ckey):
		var good: float = 0.0
		var held: float = 0.0
		for w in Domain.worlds(view):
			if int(w.evil) & (1 << who):
				continue
			# Only a good listener knows its own burden, so these are worlds where it's good.
			if me >= 0 and ((int(w.evil) & (1 << me)) or not classes._own_burden_ok(ob, me, w)):
				continue
			var wt: float = dw if me >= 0 and classes._listener_deluded(w, me) else 1.0
			good += wt
			if (int(w.get("marked", -1)) == who) if kind == "marked" else (str(w.get("modifier", "")) == kind and int(w.get("holders", 0)) & (1 << who)):
				held += wt
		_burden_share_cache[ckey] = held / good if good > 0.0 else 1.0
	return float(_burden_share_cache[ckey])

static func ids_of(view: Dictionary) -> Array:
	return view.people.map(func(p): return p.id)

## When `card` was first said: the time it was observed (a relay or a later retelling keeps
## the first telling's time), else when it was reported.
static func _first_told_tick(card: Dictionary) -> int:
	return Chronology.tick(card.observed_at) if card.get("observed_at") is Dictionary else Chronology.tick(Chronology.statement_time(card))

## When a reading could first have been told: the morning after a night reading, else when it
## was observed. Not when this listener learned it, which can be later than the claim it
## prompted (a reading heard second-hand on day 3 still answered a day-2 claim).
static func _reading_known_tick(card: Dictionary) -> int:
	var obs = card.get("observed_at")
	if not obs is Dictionary:
		return Chronology.tick(Chronology.statement_time(card))
	if str(obs.get("phase", "")) == "night":
		return Chronology.tick({"day": int(obs.get("day", 0)) + 1, "phase": "morning"})
	return Chronology.tick(obs)

## Whether `r` is evidence already against the claimant that the claimed burden explains
## (Michael, Nov 21: "a burden claim that explains evidence already against the claimant takes
## the reactive weight"): a reading that names them evil, for any burden; and, for a burden
## whose claim explains its claimant's night walks (LiveActivity.claim_walks: Unrequited), a
## sighting of them out at night told by someone else. Dated as a reading is
## (_reading_known_tick: the morning after a night).
static func explains_against(view: Dictionary, claim: Dictionary, r: Dictionary, who: int) -> bool:
	if names_evil(view, r, who):
		return true
	if not Activity.claim_walks(claim) or str(r.get("kind", "")) != "sighting" or r.get("quoted", false) or int(r.get("night", -1)) < 0:
		return false
	var me: String = str(view.people[who].id) if who >= 0 and who < view.people.size() else ""
	return me != "" and str(r.get("source", "")) != me and me in r.get("subjects", [r.get("subject", "")])

## For each claimed burden, [who, factor, statement tick]: the factor weighs a world where the
## claimant was evil when they spoke. It's how much likelier an evil player is to make the
## claim than a real holder, measured (Tuning.Workshop.BURDEN_BLUFF_*), by whether the claim
## answers an evil reading: one the listener holds that names the claimant evil and could have
## been told no later than the claimant first told of the burden (_reading_known_tick). An earlier telling (to a friend, to
## the player) dates the claim, so a later public claim with it isn't counted as reactive
## (Michael, Nov 21). The judge can't tell a faked earlier telling from a real one.
static func burden_claim_factors(view: Dictionary, cards: Array) -> Array:
	var out: Array = []
	var ids: Array = ids_of(view)
	var held: Array = view.get("cards", [])
	var seen: Dictionary = {}
	for card in cards:
		var code: int = burden_code(card)
		var who: int = ids.find(str(card.get("source", "")))
		if code == 0 or who < 0 or seen.has("%d:%d" % [who, code]):
			continue
		seen["%d:%d" % [who, code]] = true
		var kind: String = str(card.data.secret_kind)
		var first: int = _first_told_tick(card)
		for c in held + cards:
			if burden_code(c) == code and str(c.get("source", "")) == ids[who]:
				first = mini(first, _first_told_tick(c))
		# Giving up an Unrequited love always counts as unprompted (Michael, Dec 28): evil never gives one up (Burdens.spell_breaks), so it's no
		# excuse, whatever came before it. An earlier telling of the same love is then no bluff either.
		var given_up: bool = (held + cards).any(func(c): return bool(c.get("data", {}).get("spell_broken", false)) and burden_code(c) == code and str(c.get("source", "")) == ids[who])
		var reactive: bool = false
		var by_reading: bool = false
		for r in held + cards:
			if given_up:
				break
			if _reading_known_tick(r) <= first and explains_against(view, card, r, who):
				reactive = true
				if names_evil(view, r, who):
					by_reading = true
					break
		# A claim that answers only a sighting (Unrequited explaining a walk) has its own
		# weight, set so it lands about where the sighting left the claimant (Michael, Nov 21:
		# provisional, until a sweep can measure how often evil bluffs it).
		var factor: float = Tuning.Workshop.BURDEN_BLUFF_UNREQUITED_SIGHTED if reactive and not by_reading \
			else (Tuning.Workshop.BURDEN_BLUFF_REACTIVE * Tuning.Workshop.BURDEN_REACTIVE_SOFTEN if reactive else Tuning.Workshop.BURDEN_BLUFF_UNPROMPTED)
		if not reactive and factor < 0.0:
			factor = _deal_share(view, who, kind)
		out.append([who, factor if burden_factor_override < 0.0 else burden_factor_override, Chronology.tick(Chronology.statement_time(card)), reactive])
	# A claimed Sexton who never told of a toll, in the same channel (a factor on the worlds
	# where the claimant is evil), so the role check and its cache keys read it.
	out.append_array(sexton_silence_factors(view, cards))
	return out

## The town grows doubtful of a Sexton that never tolls (Michael, Nov 30, BACKLOG "Sexton
## bluffs"; option (a), Dec 4). A real Sexton tolls once, deciding each night from what anyone
## can see (Sexton.toll_parts_for: the living, the dead, a hanging that day), and tells the town
## at a meeting once the bell has worn off (from the second morning after). So a listener
## expects a claimed Sexton who lived to tell (to the meeting two days after each night) through
## nights 1 .. day - 3 to have told of a
## toll by now with chance 1 - P, P the product over those nights of (1 - that night's chance).
## A claimant who hasn't told of one is weighed by it: the worlds where they're evil take 1 / P
## (an evil bluffer may say anything), which is P on the worlds where they're the real Sexton.
## No new constant: the chances are the sim's own toll weighing, read from the public record.
## [who, factor, statement tick, false] per claimant, as burden_claim_factors.
static func sexton_silence_factors(view: Dictionary, cards: Array) -> Array:
	var out: Array = []
	var day: int = int(view.get("day", 0))
	if day < 4 or not view.get("live_activity", false):
		return out
	var town: Array = view.get("script_town", [])
	if not town.is_empty() and not "sexton" in town:
		return out
	var ids: Array = ids_of(view)
	var told: Dictionary = {}
	for c in view.get("cards", []) + cards:
		if str(c.get("role", "")) == "sexton" and str(c.get("kind", "")) == "report" and not c.get("quoted", false):
			told[str(c.get("source", ""))] = true
	var first_tick: Dictionary = {}
	for c in cards:
		if str(c.get("role", "")) != "sexton" or str(c.get("kind", "")) not in ["claim", "report"] \
				or c.get("quoted", false) or c.get("inferred", false) or c.get("testimony_only", false):
			continue
		var src: String = str(c.get("source", ""))
		if ids.find(src) < 0 or told.has(src):
			continue
		var t: int = Chronology.tick(Chronology.statement_time(c))
		first_tick[src] = t if not first_tick.has(src) else mini(int(first_tick[src]), t)
	if first_tick.is_empty():
		return out
	var tl: Dictionary = view.get("timeline", {})
	var deaths: Dictionary = tl.get("deaths", {})
	var executions: Dictionary = tl.get("executions", {})
	var n_people: int = ids.size()
	var slope: float = Tuning.Mind.SIGMOID_SLOPE
	var srcs: Array = first_tick.keys()
	srcs.sort()
	for src in srcs:
		var silenced: Dictionary = {}
		for e in tl.get("events", []):
			if str(e.get("kind", "")) == "silenced" and src in e.get("subjects", []):
				silenced[int(e.get("at", {}).get("day", -1))] = true
		var p_none: float = 1.0
		for night in range(1, day - 2):
			# A toll on this night is told at a meeting from day night + 2 on. The night counts
			# only once such a meeting has passed with the claimant alive and free to speak: dead
			# by then, or silenced at every one so far, they had no chance to tell (Codex on #755).
			var spoke: bool = false
			for m in range(night + 2, day):
				if int(deaths.get(src, 2147483647)) <= m:
					break
				if not silenced.has(m):
					spoke = true
					break
			if not spoke:
				if int(deaths.get(src, 2147483647)) <= night + 2:
					break
				continue
			var living: int = 0
			for pid in ids:
				if int(deaths.get(pid, 2147483647)) > night:
					living += 1
			var parts: Dictionary = SextonRole.toll_parts_for(living, n_people - living, not executions.get(str(night), []).is_empty())
			var total: float = 0.0
			for k in parts:
				total += float(parts[k])
			p_none *= 1.0 - 1.0 / (1.0 + exp(-total * slope))
		if p_none < 1.0 - 1e-9 and p_none > 0.0:
			out.append([ids.find(src), 1.0 / p_none, int(first_tick[src]), false])
	return out

## The hangings after a Seer reading's night that a Scion's rise could follow: [hanged index,
## alive-before mask], latest first.
static func _seer_later_hangings(view: Dictionary, ids: Array, night: int) -> Array:
	var out: Array = []
	var minions: Array = view.get("script_minions", [])
	if night < 0 or not view.has("timeline") or not (minions.is_empty() or "scion" in minions):
		return out  # no Scion on the script: no succession (Solver.hanged_context)
	var execs: Dictionary = view.get("timeline", {}).get("executions", {})
	var days: Array = execs.keys().map(func(d): return int(d))
	days.sort()
	days.reverse()
	for day in days:
		if day <= night:
			continue
		for target in execs[str(day)]:
			var idx: int = ids.find(str(target))
			var mask: int = _scion_exec_alive_demon_mask(view, ids, str(target))
			if idx >= 0 and mask != 0:
				out.append([idx, mask])
	return out

## Who has been hanged since `night` with a Scion there to rise after them, as a mask.
static func hanged_since(view: Dictionary, ids: Array, night: int) -> int:
	var hanged: int = 0
	for lh in _seer_later_hangings(view, ids, night):
		hanged |= 1 << int(lh[0])
	return hanged

## What lets today's Demon have been the Scion a reading found on `night`: those hanged since in bits 0 to 14, and in bits 15 up
## who could have risen, everyone still alive at the last of those hangings. Someone dead by then never took over (Codex on #1558).
static func risen_since(view: Dictionary, ids: Array, night: int) -> int:
	var hanged: int = 0
	var could: int = 0
	for lh in _seer_later_hangings(view, ids, night):
		if int(lh[0]) >= 0:
			hanged |= 1 << int(lh[0])
			if could == 0:
				could = int(lh[1])  # latest first
	return hanged | (could << 15)

static func _scion_exec_alive_demon_mask(view: Dictionary, ids: Array, target_id: String) -> int:
	if target_id == "" or not view.has("timeline"):
		return 0
	var execs: Dictionary = view.get("timeline", {}).get("executions", {})
	var death_ticks: Dictionary = view.get("timeline", {}).get("death_ticks", {})
	for day_str in execs:
		if target_id in execs[day_str]:
			var exec_day: int = int(day_str)
			var alive_before: int = 0
			for p in view.people:
				if int(death_ticks.get(p.id, 2147483647)) >= exec_day * 4 + 2:
					alive_before += 1
			if alive_before >= 5:
				var mask: int = 0
				for d_i in range(ids.size()):
					if ids[d_i] != target_id and History.alive_at_night(view, ids[d_i], exec_day):
						mask |= (1 << d_i)
				return mask
	return 0

static func _registrar_roles_ok(roles_val) -> bool:
	if not (roles_val is Array) or roles_val.size() != 3:
		return false
	var seen: Dictionary = {}
	var min_cnt: int = 0
	for r in roles_val:
		var rs: String = str(r)
		if rs == "" or seen.has(rs) or rs == "registrar" or C.is_demon(rs):
			return false
		if C.is_minion(rs):
			min_cnt += 1
		elif rs not in C.GOOD_ROLES:
			return false
		seen[rs] = true
	return min_cnt <= 1

static func _pack_registrar_card(data: Dictionary, ids: Array, role_map: Dictionary, card_ints: PackedInt32Array, off: int) -> int:
	var r_arr = data.get("roles", [])
	if not _registrar_roles_ok(r_arr):
		return -1
	var meta: int = 0
	for k in range(3):
		var rs: String = str(r_arr[k])
		card_ints[off + 20 + k] = _intern_role(role_map, rs)
		if C.is_minion(rs):
			meta |= (1 << k)
	if data.has("target") or data.has("yes"):
		if not (data.has("target") and data.get("yes") is bool):
			return -1
		meta |= (1 << 3)
		if bool(data.get("yes", false)):
			meta |= (1 << 4)
		card_ints[off + 16] = ids.find(str(data.get("target", "")))
	return meta

static func _seer_rh_weight(candidates_mask: int, demon: int, marked: int, readings: Array) -> float:
	var t0: int = Time.get_ticks_usec() if SolverBackend.profiling_enabled else 0
	var r_ints := PackedInt32Array()
	r_ints.resize(readings.size() * 4)
	for idx in range(readings.size()):
		var rd: Dictionary = readings[idx]
		var b: int = idx * 4
		r_ints[b] = 1 if bool(rd.get("yes", false)) else 0
		r_ints[b + 1] = int(rd.get("pair", 0))
		r_ints[b + 2] = int(rd.get("ping", 0))
		var r_str: String = str(rd.get("reason", ""))
		r_ints[b + 3] = 1 if r_str == "demon" else (2 if r_str == "red_herring" else (3 if r_str == "marked" else 0))
	var pack_u: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
	SolverBackend.record_boundary_call("RoleConstraints._seer_rh_weight", pack_u)
	var cs_val: float = float(SolverBackend._bridge().RoleSeerRhWeight(candidates_mask, demon, marked, r_ints))
	return cs_val

static func bluff_weights(view: Dictionary, universe: Array, cards: Array, u_handle: int = -1, sub_indices: PackedInt32Array = PackedInt32Array()) -> PackedFloat64Array:
	if not SolverBackend.profiling_enabled:
		return _bluff_weights_dispatch(view, universe, cards, u_handle, sub_indices)
	var st: int = SolverBackend.begin_stage("world_domain")
	var out: PackedFloat64Array = _bluff_weights_dispatch(view, universe, cards, u_handle, sub_indices)
	SolverBackend.end_stage(st)
	return out

static func _bluff_weights_dispatch(view: Dictionary, universe: Array, cards: Array, u_handle: int, sub_indices: PackedInt32Array) -> PackedFloat64Array:
	return _bluff_weights_cs(view, universe, cards, u_handle, sub_indices)

static func _bluff_weights_cs(view: Dictionary, universe: Array, cards: Array, u_handle: int, sub_indices: PackedInt32Array) -> PackedFloat64Array:
	var use_bw_cache: bool = reuse and u_handle >= 0
	if use_bw_cache:
		var bridge = SolverBackend._bridge()
		var ep: int = int(bridge.GetContextEpoch())
		if cache_epoch != ep:
			cache.clear()
			_bluff_weights_cache.clear()
			cache_epoch = ep
	var t0: int = Time.get_ticks_usec() if SolverBackend.profiling_enabled else 0
	var fallback_worlds: PackedInt64Array = SolverBackend.pack_worlds(universe) if u_handle < 0 else PackedInt64Array()
	var ids: Array = view.people.map(func(p): return p.id)
	var has_curse: bool = view.get("chronology", {}).has("curse")
	var has_hw: bool = cards.any(func(c): return c.has("hearing_weight") and c.kind in ["claim", "report"])
	var burdens: Array = burden_claim_factors(view, cards)
	var second_hand: bool = cards.any(func(c): return c.has("passed_by") or c.has("relay_source"))
	if not has_curse and not has_hw and burdens.is_empty() and not second_hand:
		var declared := PackedInt32Array()
		var seen: Dictionary = {}
		for card in cards:
			if card.kind not in ["report", "claim"] or card.get("quoted", false) or card.get("inferred", false) or card.get("testimony_only", false):
				continue
			var i: int = ids.find(card.source)
			var key: String = card.source + "|" + str(card.get("role", ""))
			if i < 0 or seen.has(key):
				continue
			seen[key] = true
			declared.append(1 << i)
		if use_bw_cache:
			var bw_ref: Array = ["simple", u_handle, sub_indices, declared]
			var bw_key: String = SolverBackend.cache_key(bw_ref)
			if _bluff_weights_cache.has(bw_key):
				var bw_hit: PackedFloat64Array = _bluff_weights_cache[bw_key]
				SolverBackend.lru_touch(_bluff_weights_cache, bw_key, bw_hit)
				return bw_hit
			var pack_u: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
			SolverBackend.record_boundary_call("RoleConstraints.bluff_weights", pack_u)
			var bw_res: PackedFloat64Array = SolverBackend._bridge().RoleBluffWeightsSimpleByHandle(u_handle, sub_indices, fallback_worlds, declared, BLUFF_WEIGHT)
			if _bluff_weights_cache.size() >= 1024:
				SolverBackend.evict_half(_bluff_weights_cache)
			_bluff_weights_cache[bw_key] = bw_res
			return bw_res
		var pack_u: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
		SolverBackend.record_boundary_call("RoleConstraints.bluff_weights", pack_u)
		return SolverBackend._bridge().RoleBluffWeightsSimpleByHandle(u_handle, sub_indices, fallback_worlds, declared, BLUFF_WEIGHT)

	# A gift declared only by a reading heard second-hand is no word of its reader's where everyone who passed
	# it on is evil (Codex on #1376): those are kept apart, with who passed them on.
	var declarations: Dictionary = {}
	var passed_on: Dictionary = {}
	for card in cards:
		if card.kind in ["report", "claim"] and not card.get("quoted", false) and not card.get("inferred", false) and not card.get("testimony_only", false):
			var dkey: String = Chronology.source_key(view, card) + ":" + card.role
			var by: PackedInt32Array = inventors(view, card)
			if by[0] != 0:
				_add_passed_on(passed_on, dkey, card, by)
			elif not declarations.has(dkey) or float(card.get("hearing_weight", 1.0)) > float(declarations[dkey].get("hearing_weight", 1.0)):
				declarations[dkey] = card
	var decl_cards: Array = declarations.values()
	var d_count: int = decl_cards.size()
	var who := PackedInt32Array()
	var h_weights := PackedFloat64Array()
	var stmt_ticks := PackedInt32Array()
	who.resize(d_count)
	h_weights.resize(d_count)
	stmt_ticks.resize(d_count)
	for d in range(d_count):
		var c: Dictionary = decl_cards[d]
		who[d] = ids.find(c.source)
		h_weights[d] = float(c.get("hearing_weight", 1.0))
		stmt_ticks[d] = Chronology.tick(Chronology.statement_time(c))
	# [who, factor, tick, passers]: the second-hand ones, over what the reader's own word already weighs.
	var extra: Array = []
	for dkey in passed_on:
		var po: Dictionary = passed_on[dkey]
		var direct: float = float(declarations[dkey].get("hearing_weight", 1.0)) if declarations.has(dkey) else 0.0
		if float(po.weight) > direct:
			extra.append([ids.find(po.card.source), lerpf(1.0, BLUFF_WEIGHT, float(po.weight)) / lerpf(1.0, BLUFF_WEIGHT, direct),
				Chronology.tick(Chronology.statement_time(po.card)), int(po.by[0]) | (int(po.by[1]) << 16)])
	for b in burdens:
		extra.append([int(b[0]), float(b[1]), int(b[2]), 0])
	var curse_from: int = 0
	var curse_until: int = 0
	if has_curse:
		var curse: Dictionary = view.chronology.curse
		curse_from = int(curse.get("from", 0))
		curse_until = int(curse.get("until", 0))
	if use_bw_cache:
		var temp_ref: Array = ["temp", u_handle, sub_indices, who, h_weights, stmt_ticks, has_curse, curse_from, curse_until, extra]
		var temp_key: String = SolverBackend.cache_key(temp_ref)
		if _bluff_weights_cache.has(temp_key):
			var t_hit: PackedFloat64Array = _bluff_weights_cache[temp_key]
			SolverBackend.lru_touch(_bluff_weights_cache, temp_key, t_hit)
			return t_hit
		var pack_u2: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
		SolverBackend.record_boundary_call("RoleConstraints.bluff_weights_temporal", pack_u2)
		var t_res: PackedFloat64Array
		if not extra.is_empty():
			var factors := PackedFloat64Array()
			for d in range(d_count):
				factors.append(lerpf(1.0, BLUFF_WEIGHT, h_weights[d]))
			var passers := PackedInt32Array()
			passers.resize(d_count)
			for b in extra:
				who.append(int(b[0]))
				factors.append(float(b[1]))
				stmt_ticks.append(int(b[2]))
				passers.append(int(b[3]))
			t_res = SolverBackend._bridge().RoleBluffWeightsFactorsByHandle(
				u_handle, sub_indices, fallback_worlds, who, factors, stmt_ticks, passers, has_curse, curse_from, curse_until)
		else:
			t_res = SolverBackend._bridge().RoleBluffWeightsTemporalByHandle(
				u_handle, sub_indices, fallback_worlds, who, h_weights, stmt_ticks, has_curse, curse_from, curse_until, BLUFF_WEIGHT
			)
		if _bluff_weights_cache.size() >= 1024:
			SolverBackend.evict_half(_bluff_weights_cache)
		_bluff_weights_cache[temp_key] = t_res
		return t_res
	var pack_u2: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
	SolverBackend.record_boundary_call("RoleConstraints.bluff_weights_temporal", pack_u2)
	if not extra.is_empty():
		var factors := PackedFloat64Array()
		for d in range(d_count):
			factors.append(lerpf(1.0, BLUFF_WEIGHT, h_weights[d]))
		var passers := PackedInt32Array()
		passers.resize(d_count)
		for b in extra:
			who.append(int(b[0]))
			factors.append(float(b[1]))
			stmt_ticks.append(int(b[2]))
			passers.append(int(b[3]))
		return SolverBackend._bridge().RoleBluffWeightsFactorsByHandle(
			u_handle, sub_indices, fallback_worlds, who, factors, stmt_ticks, passers, has_curse, curse_from, curse_until)
	return SolverBackend._bridge().RoleBluffWeightsTemporalByHandle(
		u_handle, sub_indices, fallback_worlds, who, h_weights, stmt_ticks, has_curse, curse_from, curse_until, BLUFF_WEIGHT
	)
