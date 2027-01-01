## The C# packing helpers (matching workshop/cs/LiveActivity.cs) and the bounded live
## routes (split from `workshop/live_activity.gd`; part of LiveActivity's inheritance chain).
extends "res://workshop/live_activity_profiles.gd"
static var route_cache = {}
static var _route_night_cache: Dictionary = {}
static var _env_cache: Dictionary = {}
static var _per_night_stats: Dictionary = {"route_hits": 0, "route_misses": 0, "mon_hits": 0, "mon_misses": 0, "scene_hits": 0, "scene_misses": 0}

const _CARD_STRIDE = 20

# --- C# Packing Helpers (Matches workshop/cs/LiveActivity.cs) ---

static func _block_code(blk: String) -> int:
	if blk == "":
		return -1
	match blk:
		"square":
			return 0
		"market":
			return 1
		"docks":
			return 2
		"hill":
			return 3
		_:
			return -2

static func _move_role_code(role: String) -> int:
	if role == "":
		return 0
	match role:
		"nightwatch":  # it speaks of one person (slot 16)
			return 1
		"warden":
			return 2
		"lamplighter":
			return 3
		"veteran":
			return 4
		"medium":
			return 5
		"monitor":
			return 7
		"sexton":
			return 8
		"confessor":
			return 9
		_:
			return 6

static func _align_code(alignment: String) -> int:
	match alignment:
		"minion":
			return 1
		"demon":
			return 2
		"converted":
			return 3
		_:
			return 0

static func _intern_tok(map: Dictionary, s: String) -> int:
	if s == "":
		return 0
	if map.has(s):
		return int(map[s])
	var nxt: int = map.size() + 1
	map[s] = nxt
	return nxt

static func _pack_view_env(view: Dictionary, ids: Array) -> Dictionary:
	var delayed_share: float = delayed_demon_share(view)
	var tl: Dictionary = view.get("timeline", {})
	# With a delayed Demon possible its visits are read from silencings too (demon_visits), so
	# they join the key; otherwise only the deaths and Demon events matter (Argon's narrower key).
	# The face switch (#805's face_off view) is keyed too.
	var demon_kinds: Array = ["demon_death", "demon_attack", "silenced"] if delayed_share > 0.0 else ["demon_death", "demon_attack"]
	var demon_evs: Array = tl.get("events", []).filter(func(ev): return str(ev.get("kind", "")) in demon_kinds)
	var env_in: Array = [ids, view.people, tl.get("deaths", {}), demon_evs, view.get("chronology", {}), float(view.get("confessor_share", 0.0)), view.get("regular_haunts", {}), view.get("script_minions", []), view.get("evil_count", 2), delayed_share, bool(view.get("face_off", false)), view.get("confessor_open"), view.get("confessor_told")]
	if view.has("faces_end"):
		env_in.append(["faces_end", view.faces_end, view.get("faces_after", 0.0)])
	if "maniac" in view.get("script_minions", []):
		env_in.append(["demons", view.get("script_demons", [])])  # whether a Maniac is weighed by itself sets the other Minions' rate
	var innocents: Array = face_innocents(view)
	if not innocents.is_empty():
		env_in.append(innocents)  # whose glimpse uses up a night's one stolen face (face_used)
	var env_k: int = hash(env_in)
	if _env_cache.has(env_k) and _env_cache[env_k].input == env_in:
		return _env_cache[env_k].env
	var n: int = ids.size()
	var homes := PackedInt32Array()
	var deaths := PackedInt32Array()
	homes.resize(n)
	deaths.resize(n)
	var d_map: Dictionary = view.get("timeline", {}).get("deaths", {})
	for i in range(n):
		var p: Dictionary = view.people[i]
		homes[i] = _block_code(str(p.get("home", "")))
		deaths[i] = int(d_map.get(ids[i], 2147483647))
	# Leading pairs LiveActivityKernel reads; every reader of the pairs keys on a death night
	# (>= 0) or a visit (<= -10) and skips them: (-3, the minion night-walk rate in thousandths),
	# then, with a delayed Demon possible, (-2, its share in thousandths) and each visit night n as
	# (-(n + 10), victim), from demon_visits.
	var demon_events := PackedInt32Array([-3, int(round(minion_walk_rate(view) * 1000.0))])
	# (-4, the minion rate out in its own face, in thousandths), only where a Changeling makes it lower.
	var itself_rate: int = int(round(minion_walk_rate_as_itself(view) * 1000.0))
	if itself_rate != demon_events[1]:
		demon_events.append(-4)
		demon_events.append(itself_rate)
	if delayed_share > 0.0:
		demon_events.append(-2)
		demon_events.append(int(round(delayed_share * 1000.0)))
		for v in demon_visits(view):
			demon_events.append(-(int(v[0]) + 10))
			demon_events.append(ids.find(str(v[1])))
	for ev in view.get("timeline", {}).get("events", []):
		if ev.get("kind", "") in ["demon_death", "demon_attack"]:
			var ev_day: int = int(ev.get("at", {}).get("day", -1))
			var subs: Array = ev.get("subjects", [])
			var v_idx: int = ids.find(subs[0]) if not subs.is_empty() else -1
			demon_events.append(ev_day)
			demon_events.append(v_idx)
	var chrono: Dictionary = view.get("chronology", {})
	var has_curse: bool = chrono.has("curse")
	var curse_from: int = 0
	var curse_until: int = 0
	if has_curse:
		var curse: Dictionary = chrono.curse
		curse_from = int(curse.get("from", 0))
		curse_until = int(curse.get("until", 0))
	# The Confessor's summons, by person (LiveActivityBase.summon_share / summon_blocks): the
	# workplace's block and the known haunts' blocks (-1: unknown haunt; -2: no haunt in slot).
	var summon: Array = []
	var c_share: float = float(view.get("confessor_share", 0.0))
	if c_share > 0.0:
		# Who could still be the Confessor, as masks (LiveActivityBase.mark_confessor_open); -1 with no stamp.
		var open_mask: int = -1
		var told_mask: int = 0
		if view.has("confessor_open"):
			open_mask = 0
			for i in range(n):
				open_mask |= (1 << i) if ids[i] in view.confessor_open else 0
				told_mask |= (1 << i) if ids[i] in view.confessor_told else 0
		var known: Dictionary = view.get("regular_haunts", {})
		for i in range(n):
			var sp: Dictionary = view.people[i]
			var work: String = str(sp.get("work", ""))
			var hs: Array = known.get(ids[i], []) if known.get(ids[i]) is Array else []
			var h_cnt: int = int(sp.get("haunt_count", 2))
			summon.append({"person": i, "work": _block_code(C.loc_block(work)) if C.LOCATIONS.has(work) else -1,
				"h0": -2 if 0 >= h_cnt else (_block_code(C.loc_block(str(hs[0]))) if hs.size() > 0 and C.LOCATIONS.has(str(hs[0])) else -1),
				"h1": -2 if 1 >= h_cnt else (_block_code(C.loc_block(str(hs[1]))) if hs.size() > 1 and C.LOCATIONS.has(str(hs[1])) else -1),
				"share": c_share, "open": open_mask, "told": told_mask, "p_work": Tuning.Roles.CONFESSOR_SUMMON_WORKPLACE})
	var env_out: Dictionary = {
		"summon": summon,
		"face": {"share": changeling_share(view), "deaths": deaths, "innocents": innocents, "idle": gift_idle_through(view), "ends": int(view.get("faces_end", 2147483647)), "after_end": float(view.get("faces_after", 0.0))},
		"homes": homes,
		"deaths": deaths,
		"demon_events": demon_events,
		"has_curse": has_curse,
		"curse_from": curse_from,
		"curse_until": curse_until,
	}
	if _env_cache.size() >= 128:
		_env_cache.clear()
	_env_cache[env_k] = {"input": env_in.duplicate(true), "env": env_out}
	return env_out

## How often a good person out that night still says "I was home" (or refuses to say), by what they
## have claimed among these cards (Michael, Dec 21): GOOD_OWN_ALIBI_OUT for a claimed walker, who
## hides a gift, and for the unclaimed; STAY_HOME_ALIBI_OUT for a gift that stays home. Three keep
## the older rate, having a reason: a lie since excused (its own `out_rate`), a claimed Unrequited,
## and a Sexton on a night it says it tolled. A real Unrequited's own worlds keep it too (card slot 19).
static func _own_home_out_rate(card: Dictionary, cards: Array) -> float:
	if card.has("out_rate"):
		return float(card.out_rate)
	var who: String = str(card.get("subject", card.get("source", "")))
	var role: String = role_of(cards, who)
	if role == "" or bool(C.ROLES.get(role, {}).get("night_walk", false)):
		return GOOD_OWN_ALIBI_OUT
	var night: int = int(card.get("night", -1))
	for c in cards:
		if bool(c.get("quoted", false)):
			continue
		if str(c.get("kind", "")) == "secret_claim" and claim_walks(c) and str(c.get("subject", c.get("source", ""))) == who:
			return GOOD_OWN_ALIBI_OUT
		if str(c.get("kind", "")) == "report" and str(c.get("role", "")) == "sexton" and str(c.get("source", "")) == who \
				and int(c.get("data", {}).get("night", c.get("night", -1))) == night:
			return GOOD_OWN_ALIBI_OUT
	return STAY_HOME_ALIBI_OUT

static func _pack_activity_cards(ids: Array, homes: PackedInt32Array, cards: Array, answers: Dictionary, role_tok_map: Dictionary, curse: Dictionary = {}, summon: Array = [], face: Dictionary = {}, compact: bool = true) -> Dictionary:
	var c_count: int = cards.size()
	# A night someone says the Sexton's bell tolled: the bell stops the minions, and the
	# Changeling walks in its own face (Michael, Dec 6), so no glimpse that night is a stolen
	# face. A toll claimed by an evil Sexton is a bluff, but a per-person row can't weigh the
	# Sexton's alignment, so any toll claim counts (a real toll is far likelier than a bluff).
	var tolled_nights: Dictionary = {}
	if float(face.get("share", 0.0)) > 0.0:
		for tc in cards:
			if str(tc.get("kind", "")) == "report" and str(tc.get("role", "")) == "sexton" and not bool(tc.get("quoted", false)):
				tolled_nights[int(tc.get("night", tc.get("data", {}).get("night", -1)))] = true
		# Nor on any night after the Changeling is known for certain to be dead (mark_faces_end).
		for ec in cards:
			if float(face.get("after_end", 0.0)) <= 0.0 and int(ec.get("night", -1)) >= int(face.get("ends", 2147483647)):
				tolled_nights[int(ec.night)] = true
	# "I saw my own face": how far it's believed, a Changeling is in play and that night's face is spoken for.
	var own: Dictionary = own_faces(cards, tolled_nights) if float(face.get("share", 0.0)) > 0.0 else {"any": 0.0, "nights": {}}
	# One face a night: what glimpses of people proven innocent leave for everyone else's.
	var innocents: Array = face.get("innocents", [])
	var glimpsed: Dictionary = {}
	var used: Dictionary = face_used(cards, ids, innocents, face.get("idle", {}), glimpsed) if not innocents.is_empty() else {}
	# Per night, the innocents whose glimpse used up its face (Argon on #911: only those keep the whole chance).
	var glimpsed_mask: Dictionary = {}
	for gn in glimpsed:
		var m: int = 0
		for p in glimpsed[gn]:
			m |= 1 << ids.find(p)
		glimpsed_mask[gn] = m
	var card_ints := PackedInt32Array()
	var card_doubles := PackedFloat64Array()
	card_ints.resize((c_count + summon.size()) * _CARD_STRIDE)
	card_doubles.resize((c_count + summon.size()) * 2)
	var inc_map: Dictionary = {}
	var nw_err: float = Tuning.Workshop.NIGHTWATCH_REPORT_ERROR
	var id_idx: Dictionary = {}
	for ii in range(ids.size()):
		id_idx[ids[ii]] = ii
	# Compact away cards LiveActivity.cs never reads (kind 0 without relay, duplicate/extra
	# MoveRoleOther claims/reports) while preserving RoleOf, RoleHearing, and hasSourceHw parity.
	var first_role_by_src: Dictionary = {}
	var other_slot_by_src: Dictionary = {}
	var src_emitted_hw: Dictionary = {}
	var out_i: int = 0

	for c_i in range(c_count):
		var card: Dictionary = cards[c_i]
		var k_str: String = str(card.get("kind", ""))
		var kind_code: int = 0
		match k_str:
			"sighting":
				kind_code = 1
			"trace":
				kind_code = 3
			"coverage":
				kind_code = 4
			"alibi":
				kind_code = 5
			"refusal":
				kind_code = 11 if is_night_refusal(card) else 0  # KindRefusal (REFUSAL_ANSWER_WEIGHT)
			"own_face":
				kind_code = 12 if not compact else 0  # KindOwnFace (RecomputeFaceFields only)
			"report":
				kind_code = 7
			"claim":
				kind_code = 8
			"secret_claim":
				kind_code = 9
		var has_relay: bool = card.has("relay_source")
		var quoted: bool = bool(card.get("quoted", false))
		var testimony_only: bool = bool(card.get("testimony_only", false))
		var has_hw: bool = card.has("hearing_weight")
		var src_idx: int = int(id_idx.get(str(card.get("source", "")), -1))
		if kind_code == 0 and not has_relay:
			if not compact or (src_idx >= 0 and has_hw and not src_emitted_hw.has(src_idx)):
				var m_off: int = out_i * _CARD_STRIDE
				card_ints[m_off + 1] = (1 << 3) if has_hw else 0
				card_ints[m_off + 2] = src_idx
				card_ints[m_off + 3] = -1
				card_ints[m_off + 9] = -1
				card_ints[m_off + 10] = -1
				card_ints[m_off + 12] = -1
				card_ints[m_off + 13] = -1
				card_ints[m_off + 14] = -2
				if compact:
					src_emitted_hw[src_idx] = true
				out_i += 1
			continue
		if has_relay and not quoted:
			var r_src: int = int(id_idx.get(str(card.relay_source), -1))
			if r_src >= 0 and not first_role_by_src.has(r_src):
				first_role_by_src[r_src] = "medium"
		var role_str: String = str(card.get("role", ""))
		var move_rc: int = _move_role_code(role_str)
		if compact and (kind_code == 7 or kind_code == 8) and not has_relay and move_rc == 6:
			if quoted or testimony_only or src_idx < 0:
				if src_idx >= 0 and has_hw and not src_emitted_hw.has(src_idx):
					var m_off: int = out_i * _CARD_STRIDE
					card_ints[m_off + 1] = (1 << 3)
					card_ints[m_off + 2] = src_idx
					card_ints[m_off + 3] = -1
					card_ints[m_off + 9] = -1
					card_ints[m_off + 10] = -1
					card_ints[m_off + 12] = -1
					card_ints[m_off + 13] = -1
					card_ints[m_off + 14] = -2
					src_emitted_hw[src_idx] = true
					out_i += 1
				continue
			if first_role_by_src.has(src_idx):
				if str(first_role_by_src[src_idx]) == role_str and other_slot_by_src.has(src_idx):
					var prev_i: int = int(other_slot_by_src[src_idx])
					if has_hw:
						card_ints[prev_i * _CARD_STRIDE + 1] |= (1 << 3)
						src_emitted_hw[src_idx] = true
					card_doubles[prev_i * 2] = maxf(card_doubles[prev_i * 2], float(card.get("hearing_weight", 1.0)))
				elif has_hw and not src_emitted_hw.has(src_idx):
					var m_off: int = out_i * _CARD_STRIDE
					card_ints[m_off + 1] = (1 << 3)
					card_ints[m_off + 2] = src_idx
					card_ints[m_off + 3] = -1
					card_ints[m_off + 9] = -1
					card_ints[m_off + 10] = -1
					card_ints[m_off + 12] = -1
					card_ints[m_off + 13] = -1
					card_ints[m_off + 14] = -2
					src_emitted_hw[src_idx] = true
					out_i += 1
				continue
			first_role_by_src[src_idx] = role_str
			other_slot_by_src[src_idx] = out_i
			var o_off: int = out_i * _CARD_STRIDE
			card_ints[o_off] = 8
			# Preserve FlagRoleIsNightWalk (bit 9) on the compacted card (Lantern on #1264).
			card_ints[o_off + 1] = ((1 << 3) if has_hw else 0) | ((1 << 9) if bool(C.ROLES.get(role_str, {}).get("night_walk", false)) else 0)
			card_ints[o_off + 2] = src_idx
			card_ints[o_off + 3] = -1
			card_ints[o_off + 7] = 6
			card_ints[o_off + 8] = _intern_tok(role_tok_map, "_other")
			card_ints[o_off + 9] = -1
			card_ints[o_off + 10] = -1
			card_ints[o_off + 12] = -1
			card_ints[o_off + 13] = -1
			card_ints[o_off + 14] = -2
			card_doubles[out_i * 2] = float(card.get("hearing_weight", 1.0))
			card_doubles[out_i * 2 + 1] = nw_err
			if has_hw:
				src_emitted_hw[src_idx] = true
			out_i += 1
			continue
		if (kind_code == 7 or kind_code == 8) and not quoted and not testimony_only and src_idx >= 0 and not first_role_by_src.has(src_idx):
			first_role_by_src[src_idx] = role_str
			# Keep slot tracking when a relayed MoveRoleOther card comes first so later compacted
			# claims of the same role merge into it (Codex on #1264).
			if move_rc == 6:
				other_slot_by_src[src_idx] = out_i

		var off: int = out_i * _CARD_STRIDE
		card_ints[off] = kind_code

		var data: Dictionary = card.get("data", {}) if card.get("data") is Dictionary else {}
		var flags: int = 0
		if quoted:
			flags |= (1 << 0)
		if testimony_only:
			flags |= (1 << 1)
		if has_relay:
			flags |= (1 << 2)
		if has_hw:
			flags |= (1 << 3)
			if src_idx >= 0:
				src_emitted_hw[src_idx] = true
		if bool(card.get("complete", false)):
			flags |= (1 << 4)
		if card.has("guard_claim"):
			flags |= (1 << 5)
		if bool(card.get("duty_only", false)):
			flags |= (1 << 6)
		if data.has("family"):
			flags |= (1 << 8)
		if bool(C.ROLES.get(role_str, {}).get("night_walk", false)):
			flags |= (1 << 9)
		if bool(card.get("known_self", false)):
			flags |= (1 << 10)  # FlagKnownSelf: the listener's own home night
		if bool(card.get("admitted", false)):
			flags |= (1 << 11)  # FlagAdmitted: a person's own "I was out"
		if kind_code == 1 and teller_place_eligible(card, ids):
			flags |= (1 << 12)  # FlagTellerAt
			if homes[int(id_idx.get(str(card.source), -1))] == _block_code(str(card.block)):
				flags |= (1 << 13)  # FlagTellerAtHome: from their window
			if teller_told_cursed(curse, card):
				flags |= (1 << 14)  # FlagTellerToldCursed
		if kind_code == 9 and claim_walks(card):
			flags |= (1 << 15)  # FlagClaimWalks: an Unrequited claim
		if kind_code == 5 and bool(card.get("known_self", false)) and card.has("route"):
			flags |= (1 << 16)  # FlagKnownRoute: the listener's own walk that night
			var r_mask: int = 0
			for b in card.route:
				r_mask |= 1 << _block_code(str(b))
			card_ints[off + 17] = r_mask
		if bool(card.get("demon_hidden", false)):
			flags |= (1 << 18)  # FlagDemonHidden: the Demon couldn't be seen that night (DarkNights)
		card_ints[off + 1] = flags

		card_ints[off + 2] = src_idx
		var subj_raw = card.get("subject", "")
		card_ints[off + 3] = int(id_idx.get(subj_raw, -1)) if subj_raw is String else -1

		var subjs_mask: int = 0
		if card.has("subjects") and card.subjects is Array:
			for s_id in card.subjects:
				var s_i: int = int(id_idx.get(s_id, -1))
				if s_i >= 0:
					subjs_mask |= (1 << s_i)
		elif subj_raw is String and card_ints[off + 3] >= 0:
			subjs_mask = 1 << card_ints[off + 3]
		card_ints[off + 4] = subjs_mask

		var excl_mask: int = 0
		for ex_id in card.get("excluded", []):
			var ex_i: int = int(id_idx.get(ex_id, -1))
			if ex_i >= 0:
				excl_mask |= (1 << ex_i)
		card_ints[off + 5] = excl_mask

		card_ints[off + 7] = move_rc
		# Preserve role-token parity between compacted and relayed MoveRoleOther cards so
		# LiveActivityKernel.RoleHearing takes the max across both (Codex on #1264).
		var tok_role: String = "_other" if compact and (kind_code == 7 or kind_code == 8) and not quoted and not testimony_only and move_rc == 6 and src_idx >= 0 and str(first_role_by_src.get(src_idx, "")) == role_str else role_str
		card_ints[off + 8] = _intern_tok(role_tok_map, tok_role)
		card_ints[off + 9] = int(card.get("night", -1))
		card_ints[off + 10] = _block_code(str(card.get("block", "")))

		if kind_code == 7 and move_rc == 1: # nightwatch
			var seen_m: int = 0
			for sn_id in WatchReports.seen(card):
				var sn_i: int = int(id_idx.get(sn_id, -1))
				if sn_i >= 0:
					seen_m |= (1 << sn_i)
			card_ints[off + 6] = seen_m
			card_ints[off + 11] = _block_code(str(data.get("block", "")))
			# The one person it speaks of, as a mask (an unknown name is nobody here); 0 where it names nobody.
			var about: String = WatchReports.only_about(card)
			card_ints[off + 16] = 0 if about == "" else 1 << int(id_idx.get(about, 30))
			card_ints[off + 18] = 0  # who has an error of their own ([19]): set with the stolen face, below
		elif kind_code == 7 and move_rc == 9: # confessor: the meeting place's block in [11], the named good in [16]
			var cf_loc: String = str(data.get("loc", ""))
			card_ints[off + 11] = _block_code(C.loc_block(cf_loc)) if C.LOCATIONS.has(cf_loc) else -1
			card_ints[off + 16] = int(id_idx.get(str(data.get("target", "")), -1)) if bool(data.get("good", false)) else -1
		elif kind_code == 7 and move_rc == 7: # monitor: home block; walked flag in [17]
			card_ints[off + 11] = _block_code(str(data.get("block", "")))
			card_ints[off + 17] = 1 if bool(data.get("walked", false)) else 0
		elif kind_code == 7 and move_rc == 2: # warden: guarded target's home block in [11] for says_there
			var w_tgt: int = int(id_idx.get(str(data.get("target", "")), -1))
			card_ints[off + 11] = homes[w_tgt] if w_tgt >= 0 else -1
		elif kind_code == 7 and move_rc == 5: # medium
			card_ints[off + 11] = _block_code(str(data.get("block", card.get("block", ""))))
		elif kind_code == 7 and move_rc == 3: # lamplighter
			var pos_m: int = 0
			if not answers.is_empty():
				for pos_id in answers.get(card.get("id", ""), {}).get("positive", []):
					var pos_i: int = int(id_idx.get(pos_id, -1))
					if pos_i < 0:
						pos_m = -1
						break
					pos_m |= (1 << pos_i)
			card_ints[off + 6] = pos_m
			card_ints[off + 17] = int(data.get("count", 0))
		elif kind_code == 7 and move_rc == 8: # sexton: the night it says it tolled, in [17]
			card_ints[off + 17] = int(data.get("night", card.get("night", -1)))
		elif kind_code == 3: # legacy trace
			card_ints[off + 11] = _block_code(str(data.get("material", "")))

		if has_relay:
			card_ints[off + 12] = int(id_idx.get(str(card.relay_source), -1))
			if not quoted:
				card_ints[off + 13] = int(card.relay_observed_at.day)
				card_ints[off + 14] = homes[src_idx] if src_idx >= 0 else -2
			else:
				card_ints[off + 13] = -1
				card_ints[off + 14] = -2
		else:
			card_ints[off + 12] = -1
			card_ints[off + 13] = -1
			card_ints[off + 14] = -2

		var inc_str: String
		if kind_code == 5 or kind_code == 11:
			inc_str = _alibi_incident(card)
		elif kind_code == 3:
			inc_str = "trace:%s:%d" % [str(data.get("scene", "")), int(data.get("slot", 0))]
		else:
			inc_str = str(card.get("id", ""))
		card_ints[off + 15] = _intern_tok(inc_map, inc_str)

		if kind_code == 9:
			var app: Dictionary = card.get("applies", {})
			card_ints[off + 18] = int(app.get("from", 0))
			card_ints[off + 19] = int(app.get("through", -1))
			# The beloved an Unrequited claim names (LiveActivityKernel.UnrequitedLikelihood), or -1.
			card_ints[off + 16] = int(id_idx.get(str(data.get("beloved", "")), -1)) if claim_walks(card) else -1
			# The night an announced spell break stops the visits (the meeting's day), or -1.
			card_ints[off + 17] = int(card.get("observed_at", {}).get("day", -1)) if bool(data.get("spell_broken", false)) else -1

		# own_faces() always reads hearing_weight (never 1 - self_doubt), even when known_self is true.
		card_doubles[out_i * 2] = float(card.get("hearing_weight", 1.0)) if kind_code == 12 else ((1.0 - float(card.get("self_doubt", 0.0))) if card.get("known_self", false) else (float(card.answer_weight) if kind_code == 11 else float(card.get("hearing_weight", 1.0))))
		# The second slot: a report's error, or an alibi's or refusal's good out-rate (out_rate, an excused lie).
		if kind_code == 5 or kind_code == 11:
			card_doubles[out_i * 2 + 1] = _own_home_out_rate(card, cards)
			# The rate a holder of the Unrequited keeps, in billionths (LiveActivityKernel.UnrequitedLikelihood).
			card_ints[off + 19] = roundi(float(card.get("out_rate", GOOD_OWN_ALIBI_OUT)) * 1e9)
		else:
			# The kernel never reads report_error for Sexton or Gravedigger (it reads it for the
			# Night Watch and Monitor); keeping nw_err here lets listeners who doubt a bell or Gravedigger reading
			# differently share cached walks (Lantern).
			var is_maniac_err_role: bool = str(card.get("kind", "")) == "report" and str(card.get("role", "")) in ["sexton", "gravedigger"]
			card_doubles[out_i * 2 + 1] = nw_err if is_maniac_err_role else clampf(float(card.get("report_error", nw_err)), nw_err, 0.45)
		# A Changeling on the script (FlagMayBeFace): this glimpse may be its stolen face, and a
		# Night Watch list may name a face. Off the script, nothing here changes.
		var named: Array = []
		if not own.nights.is_empty():
			named = card.get("subjects", [card.get("subject", "")]) if kind_code == 1 else WatchReports.seen(card) if kind_code == 7 and move_rc == 1 else []
		var face_share: float = share_told(float(face.get("share", 0.0)), own, named)
		if int(card.get("night", -1)) >= int(face.get("ends", 2147483647)):
			face_share *= float(face.get("after_end", 0.0))  # as far as that death may be wrong
		if face_share > 0.0 and not tolled_nights.has(int(card.get("night", -1))):
			var c_night: int = int(card.get("night", -1))
			var fc: float = face_chance(face_share, face.deaths, c_night)
			var fc_rest: float = face_left(fc, float(used.get(c_night, 0.0)))
			var kept: int = int(glimpsed_mask.get(c_night, 0))  # who has a chance of their own, in [18] and [19]
			if own.nights.has(c_night):
				# Whoever told of their own face there keeps its chance; it leaves the others less.
				var before: float = fc
				fc_rest = face_told(fc_rest, own, c_night)
				fc = face_told(before, own, c_night)
				for who in own.nights[c_night]:
					if who in named and id_idx.has(who):
						kept = (kept if kind_code != 1 else 0) | (1 << int(id_idx[who]))
						# Seen where they say they were anyway, there's nothing for the face to explain.
						var there: String = str(card.get("block", "")) if kind_code == 1 else str(card.get("data", {}).get("block", ""))
						fc = maxf(fc, before if says_there(cards, who, c_night, there, range(ids.size()).filter(func(h): return homes[h] == _block_code(there)).map(func(h): return ids[h])) else face_told(before, own, c_night, who))
			if kind_code == 1 and face_eligible(card, ids):
				card_ints[off + 1] |= (1 << 17)
				# By person, like a list below: one glimpse may name several people, and an innocent
				# among them mustn't keep the whole chance for the rest (Codex on #911).
				card_doubles[out_i * 2 + 1] = fc_rest
				if fc_rest < fc:
					card_ints[off + 18] |= kept
					card_ints[off + 19] = roundi(fc * 1e9)
			elif kind_code == 7 and move_rc == 1 and (card_ints[off + 16] == 0 or card_ints[off + 6] != 0):
				# (A Night Watch's "wasn't there" is never told of a stolen face, so it takes no error from one.)
				# Its error is by person (Codex on #911): the proven innocent keep the whole chance, in [18] (who) and
				# [19] (their error, in billionths). A broken gift and a stolen face are two ways to be wrong, each on its own, so
				# both count (Dec 28: only the likelier one did, and a Changeling softened nothing beside a Poisoner).
				var told_err: float = card_doubles[out_i * 2 + 1]
				var also := func(face_err: float) -> float: return clampf(1.0 - (1.0 - told_err) * (1.0 - face_err) if told_err > nw_err else maxf(told_err, face_err), nw_err, 0.45)
				card_doubles[out_i * 2 + 1] = also.call(fc_rest)
				if fc_rest < fc:
					card_ints[off + 18] |= kept
					card_ints[off + 19] = roundi(also.call(fc) * 1e9)
		out_i += 1

	card_ints.resize((out_i + summon.size()) * _CARD_STRIDE)
	card_doubles.resize((out_i + summon.size()) * 2)
	# The Confessor's summons (_pack_view_env's "summon"): one card per person after the
	# real ones (kind 10, night -1, so no night reads it), for the path builder only.
	for s_i in range(summon.size()):
		var s_off: int = (out_i + s_i) * _CARD_STRIDE
		var sm: Dictionary = summon[s_i]
		card_ints[s_off] = 10
		card_ints[s_off + 3] = int(sm.person)
		card_ints[s_off + 9] = -1
		card_ints[s_off + 10] = int(sm.work)
		card_ints[s_off + 11] = int(sm.h0)
		card_ints[s_off + 12] = int(sm.h1)
		card_ints[s_off + 15] = -1 - s_i
		card_ints[s_off + 16] = int(sm.get("open", -1))
		card_ints[s_off + 17] = int(sm.get("told", 0))
		card_doubles[(out_i + s_i) * 2] = float(sm.share)
		card_doubles[(out_i + s_i) * 2 + 1] = float(sm.p_work)

	return {"ints": card_ints, "doubles": card_doubles, "count": out_i, "base_cards": c_count, "summon_count": summon.size(), "next_inc_tok": inc_map.size() + 1}

static func routes(view: Dictionary, cards: Array, answers: Dictionary = {}, knowledge: Dictionary = {}, strict_reports: bool = true) -> Dictionary:
	if not SolverBackend.profiling_enabled:
		return _routes_dispatch(view, cards, answers, knowledge, strict_reports)
	var _st: int = SolverBackend.begin_stage("live_activity")
	var _res: Dictionary = _routes_dispatch(view, cards, answers, knowledge, strict_reports)
	SolverBackend.end_stage(_st)
	return _res

## Mirrors LiveActivityKernel.EvaluateRoutes's nightsOrder collection: when no card
## adds a night (no relevant non-evening/non-trace card with night >= 0, and no unquoted
## relay_source), EvaluateRoutes loops 0 times and returns {"okay": true, "nights": {}, "forced_lamp": []}.
static func _has_route_night(cards: Array) -> bool:
	for c in cards:
		if c.has("relay_source") and not bool(c.get("quoted", false)):
			return true
		var k: String = str(c.get("kind", ""))
		if k == "trace":
			continue
		if int(c.get("night", -1)) < 0:
			continue
		if k in ["sighting", "coverage", "alibi"] or is_night_refusal(c) or (k == "report" and str(c.get("role", "")) in ["nightwatch", "warden", "lamplighter", "veteran", "medium", "monitor", "confessor"]):
			return true
	return false

## Normalizes cards + relevant Lamplighter answers to only what LiveEvaluateRoutes reads,
## keeping route_cache shared across listeners that differ on irrelevant cards/answers/floats.
static func _route_cache_cards(cards: Array, answers: Dictionary, strict_reports: bool, has_changeling: bool = false, ids: Array = []) -> Array:
	var out: Array = []
	for c in cards:
		if bool(c.get("quoted", false)):
			continue
		if c.has("relay_source"):
			out.append(["relay", str(c.relay_source), int(c.relay_observed_at.day), str(c.get("source", "")) if strict_reports else ""])
		var kind_s: String = str(c.get("kind", ""))
		if kind_s == "trace":
			continue
		var night: int = int(c.get("night", -1))
		var role_s: String = str(c.get("role", ""))
		if kind_s == "report" and role_s == "sexton":
			out.append(["sexton", night, str(c.get("source", "")), int(c.get("data", {}).get("night", night))])
			continue
		if night < 0:
			continue
		if kind_s == "sighting":
			out.append(["sighting", night, float(c.get("hearing_weight", 1.0)) < 1.0, bool(c.get("admitted", false)), c.get("subjects", [c.get("subject", "")]), str(c.get("block", "")), bool(c.get("complete", false)), c.has("guard_claim"), c.get("excluded", []), bool(has_changeling and face_eligible(c, ids))])
		elif kind_s == "alibi":
			out.append(["alibi", night, str(c.get("subject", "")), bool(c.get("known_self", false))])
		elif kind_s == "coverage":
			out.append(["coverage", night, str(c.get("block", "")), c.get("excluded", []), float(c.get("hearing_weight", 1.0)) < 1.0])
		elif is_night_refusal(c):
			out.append(["refusal", night])
		elif kind_s == "report":
			if role_s == "lamplighter":
				var pos: Array = answers.get(c.get("id", ""), {}).get("positive", []) if not answers.is_empty() else []
				out.append(["lamplighter", night, str(c.get("source", "")), bool(c.get("duty_only", false)), int(c.get("data", {}).get("count", 0)), pos])
			elif role_s in ["nightwatch", "warden", "medium", "monitor", "veteran", "confessor"]:
				if not strict_reports:
					out.append(["r_night", night])
				elif role_s == "nightwatch":
					out.append(["nw", night, str(c.get("source", "")), bool(c.get("duty_only", false)), str(c.get("data", {}).get("block", "")), WatchReports.only_about(c), WatchReports.seen(c)])
				elif role_s == "monitor":
					var m_d: Dictionary = c.get("data", {}) if c.get("data") is Dictionary else {}
					out.append(["mon", night, str(c.get("source", "")), bool(c.get("duty_only", false)), str(m_d.get("block", "")), bool(m_d.get("walked", false))])
				elif role_s == "warden":
					out.append(["war", night, str(c.get("source", "")), str(c.get("block", ""))])
				elif role_s == "medium":
					var med_d: Dictionary = c.get("data", {}) if c.get("data") is Dictionary else {}
					out.append(["med", night, str(c.get("source", "")), str(med_d.get("block", c.get("block", "")))])
				else:
					out.append(["r_night", night])
	return out

## Single-pass equivalent of view.people.map(func(p): return _move_role_code(role_of(cards, p.id, knowledge))).
static func _all_move_role_codes(ids: Array, cards: Array, knowledge: Dictionary) -> PackedInt32Array:
	var n: int = ids.size()
	var codes := PackedInt32Array()
	codes.resize(n)
	var assigned := PackedByteArray()
	assigned.resize(n)
	var id_to_idx: Dictionary = {}
	for i in range(n):
		id_to_idx[ids[i]] = i
	var remaining: int = n
	var self_id = knowledge.get("self", "")
	if self_id is String and id_to_idx.has(self_id):
		var self_i: int = int(id_to_idx[self_id])
		codes[self_i] = _move_role_code(str(knowledge.get("own_role", "")))
		assigned[self_i] = 1
		remaining -= 1
	for card in cards:
		if remaining <= 0:
			break
		if bool(card.get("quoted", false)):
			continue
		if card.has("relay_source"):
			var r_id = card.get("relay_source")
			if id_to_idx.has(r_id):
				var ri: int = int(id_to_idx[r_id])
				if assigned[ri] == 0:
					codes[ri] = 5  # _move_role_code("medium")
					assigned[ri] = 1
					remaining -= 1
		if not bool(card.get("testimony_only", false)):
			var k: String = str(card.get("kind", ""))
			if k == "claim" or k == "report":
				var s_id = card.get("source", "")
				if id_to_idx.has(s_id):
					var si: int = int(id_to_idx[s_id])
					if assigned[si] == 0:
						codes[si] = _move_role_code(str(card.role))
						assigned[si] = 1
						remaining -= 1
	return codes

static func _routes_dispatch(view: Dictionary, cards: Array, answers: Dictionary, knowledge: Dictionary, strict_reports: bool) -> Dictionary:
	var plain: Dictionary = _routes_plain(view, cards, answers, knowledge, strict_reports)
	if plain.okay or not strict_reports:
		return plain
	# Whether the cards can all be true: missing someone clashes with no outing of theirs if they were the Demon and couldn't be seen that night
	# (the Vindictus; Michael, Dec 24 and 29). Only one person can have been.
	var Dark = preload("res://workshop/dark_nights.gd")
	var maybe: Dictionary = Dark.nights(view)
	var on: Array = maybe.keys().filter(func(night): return Dark.could_be(view, maybe[night], knowledge) and cards.any(func(c): return int(c.get("night", -1)) == night and Dark.watched(c)))
	if not on.is_empty():
		var faces: Array = view.people.map(func(q): return str(q.id)) if changeling_share(view) > 0.0 else []
		for p in view.people:
			if p.id in knowledge.get("good", []) or p.id == knowledge.get("self", ""):
				continue
			var read: Array = Dark.missed(cards, on, str(p.id), faces)
			if read != cards:
				var alt: Dictionary = _routes_plain(view, read, answers, knowledge, true)
				if alt.okay:
					return alt
	return plain

static func _move_role_name(code: int) -> String:
	match code:
		1:
			return "nightwatch"
		2:
			return "warden"
		3:
			return "lamplighter"
		4:
			return "veteran"
		5:
			return "medium"
		6:
			return "seer"
		7:
			return "monitor"
		8:
			return "sexton"
		9:
			return "confessor"
		_:
			return ""

static func _is_relevant_route_card(c: Dictionary) -> bool:
	var k: String = str(c.get("kind", ""))
	if k in ["sighting", "trace", "coverage", "alibi"] or is_night_refusal(c):
		return true
	if k == "report":
		var rc: int = _move_role_code(str(c.get("role", "")))
		return (rc >= 1 and rc <= 5) or rc == 7 or rc == 9
	return false

static func _routes_plain(view: Dictionary, cards: Array, answers: Dictionary, knowledge: Dictionary, strict_reports: bool) -> Dictionary:
	if not _has_route_night(cards):
		return {"okay": true, "nights": {}, "forced_lamp": []}
	# Checked list of fields read by _routes_cs / LiveEvaluateRoutes (note: re-check if
	# future lie-about-me work adds knowledge.evil to LiveEvaluateRoutes).
	var people: Array = view.people
	var ids: Array = []
	var people_homes: Array = []
	ids.resize(people.size())
	people_homes.resize(people.size())
	for pi in range(people.size()):
		var p: Dictionary = people[pi]
		var pid = p.id
		ids[pi] = pid
		people_homes[pi] = [pid, p.get("home", "")]
	var has_changeling: bool = changeling_share(view) > 0.0
	var deaths: Dictionary = view.get("timeline", {}).get("deaths", {})
	var route_knowledge: Array = [
		str(knowledge.get("self", "")) if knowledge.get("self") is String else "",
		str(knowledge.get("own_role", "")),
		knowledge.get("own_outings", {}),
	]
	# EvaluateRoutes reads only each person's movement role code (0..9), never the role name.
	var person_roles: PackedInt32Array = _all_move_role_codes(ids, cards, knowledge)
	# EvaluateRoutes reads no face chance ([18]/[19] or a sighting's second slot), so the
	# proven innocent stay out of this key (Argon on #911).
	var cache_cards: Array = _route_cache_cards(cards, answers, strict_reports, has_changeling, ids)
	var summon_r = summon_reach(view)
	var input = [people_homes, deaths, person_roles, cache_cards, route_knowledge, strict_reports, has_changeling,
		summon_r]  # the Confessor's summons opens three-block routes (#914)
	var key: String = SolverBackend.cache_key(input)
	if route_cache.has(key):
		var hit: Dictionary = route_cache[key]
		SolverBackend.lru_touch(route_cache, key, hit)
		return hit
	# Collect nights in exact EvaluateRoutes insertion order so multi-night calls can reuse
	# unchanged nights verbatim when a single card is dropped or toggled (Pass 1, Dec 31).
	var nights_order: Array = []
	var nights_seen: Dictionary = {}
	for c in cards:
		if not _is_relevant_route_card(c):
			continue
		var nt: int = int(c.get("night", -1))
		if nt >= 0 and str(c.get("kind", "")) != "trace" and not nights_seen.has(nt):
			nights_seen[nt] = true
			nights_order.append(nt)
	for c in cards:
		if bool(c.get("quoted", false)) or not c.has("relay_source"):
			continue
		var rnt: int = int(c.relay_observed_at.day)
		if not nights_seen.has(rnt):
			nights_seen[rnt] = true
			nights_order.append(rnt)
	var result: Dictionary
	if nights_order.size() >= 2:
		result = _routes_per_night(view, ids, people_homes, deaths, person_roles, cards, cache_cards, answers, knowledge, strict_reports, has_changeling, summon_r, nights_order)
	else:
		result = _routes_cs(view, cards, answers, knowledge, strict_reports)
	if route_cache.size() >= 4096:
		SolverBackend.evict_half(route_cache)
	route_cache[key] = result
	return result

static func _routes_per_night(view: Dictionary, ids: Array, people_homes: Array, deaths: Dictionary, person_roles: PackedInt32Array, cards: Array, cache_cards: Array, answers: Dictionary, knowledge: Dictionary, strict_reports: bool, has_changeling: bool, summon_r, nights_order: Array) -> Dictionary:
	var night_entries: Dictionary = {}
	for nt in nights_order:
		night_entries[nt] = []
	for entry in cache_cards:
		var tag: String = str(entry[0])
		if tag == "relay":
			var rnt: int = int(entry[2])
			if night_entries.has(rnt):
				night_entries[rnt].append(entry)
		elif tag == "sexton":
			# The night it tolled opens that walk; the night the card is of has no stolen face
			# (_pack_activity_cards), so where the two differ it belongs to both.
			for snt in ([int(entry[3])] if int(entry[1]) == int(entry[3]) else [int(entry[3]), int(entry[1])]):
				if night_entries.has(snt):
					night_entries[snt].append(entry)
		else:
			var ent: int = int(entry[1])
			if night_entries.has(ent):
				night_entries[ent].append(entry)
	var self_id: String = str(knowledge.get("self", "")) if knowledge.get("self") is String else ""
	var self_idx: int = ids.find(self_id) if self_id != "" else -1
	var own_role_str: String = str(knowledge.get("own_role", ""))
	var own_outings_dict: Dictionary = knowledge.get("own_outings", {})
	var base_key: Array = [people_homes, deaths, person_roles, strict_reports, has_changeling, summon_r]
	# Synthetic role prefix so RoleOf inside single-night EvaluateRoutes matches person_roles verbatim.
	var role_prefix: Array = []
	var role_prefix_built: bool = false
	var okay: bool = true
	var nights_out: Dictionary = {}
	var forced_lamp: Array = []
	var forced_lamp_seen: Dictionary = {}
	for nt in nights_order:
		var nt_str: String = str(nt)
		var own_out_nt = [self_id, bool(own_outings_dict[nt_str])] if own_outings_dict.has(nt_str) else null
		var nkey: String = SolverBackend.cache_key([base_key, nt, own_out_nt, night_entries[nt]])
		var nres: Dictionary
		if _route_night_cache.has(nkey):
			_per_night_stats["route_hits"] = int(_per_night_stats["route_hits"]) + 1
			nres = _route_night_cache[nkey]
			SolverBackend.lru_touch(_route_night_cache, nkey, nres)
		else:
			_per_night_stats["route_misses"] = int(_per_night_stats["route_misses"]) + 1
			if not role_prefix_built:
				role_prefix_built = true
				for i in range(ids.size()):
					if i == self_idx or person_roles[i] == 0:
						continue
					role_prefix.append({"kind": "claim", "source": ids[i], "role": _move_role_name(person_roles[i]), "night": -1})
			var nt_cards: Array = role_prefix.duplicate()
			for c in cards:
				if bool(c.get("quoted", false)):
					# It rules nothing out, but a night only quoted cards speak of is still a night (EvaluateRoutes).
					if int(c.get("night", -1)) == nt and str(c.get("kind", "")) != "trace" and _is_relevant_route_card(c):
						nt_cards.append(c)
					continue
				var ck: String = str(c.get("kind", ""))
				var cn: int = int(c.get("night", -1))
				var has_rel: bool = c.has("relay_source")
				var rnt: int = int(c.relay_observed_at.day) if has_rel else -1
				if ck == "report" and str(c.get("role", "")) == "sexton":
					var tnt: int = int(c.get("data", {}).get("night", cn))
					if tnt == nt or int(c.get("night", tnt)) == nt:
						if has_rel and rnt != nt:
							var sc: Dictionary = c.duplicate(false)
							sc.erase("relay_source")
							nt_cards.append(sc)
						else:
							nt_cards.append(c)
					elif has_rel and rnt == nt:
						nt_cards.append({"kind": "claim", "source": c.get("source", ""), "role": "", "night": -1, "testimony_only": true, "relay_source": c.relay_source, "relay_observed_at": c.relay_observed_at})
					continue
				var match_card: bool = (cn == nt and ck != "trace" and _is_relevant_route_card(c))
				var match_rel: bool = (has_rel and rnt == nt)
				if match_card and match_rel:
					nt_cards.append(c)
				elif match_card:
					if has_rel:
						var cc: Dictionary = c.duplicate(false)
						cc.erase("relay_source")
						nt_cards.append(cc)
					else:
						nt_cards.append(c)
				elif match_rel:
					nt_cards.append({"kind": "claim", "source": c.get("source", ""), "role": "", "night": -1, "testimony_only": true, "relay_source": c.relay_source, "relay_observed_at": c.relay_observed_at})
			var nt_outings: Dictionary = {}
			if own_outings_dict.has(nt_str):
				nt_outings[nt_str] = own_outings_dict[nt_str]
			var nt_knowledge: Dictionary = {"self": self_id, "own_role": own_role_str, "own_outings": nt_outings}
			var single: Dictionary = _routes_cs(view, nt_cards, answers, nt_knowledge, strict_reports)
			nres = {
				"okay": bool(single.okay),
				"night": single.nights.get(nt_str, {"compatible": 0, "forced_out": []}),
				"forced_lamp": single.forced_lamp,
			}
			if _route_night_cache.size() >= 8192:
				SolverBackend.evict_half(_route_night_cache)
			_route_night_cache[nkey] = nres
		if not bool(nres.okay):
			okay = false
		nights_out[nt_str] = nres.night
		for fid in nres.forced_lamp:
			if not forced_lamp_seen.has(fid):
				forced_lamp_seen[fid] = true
				forced_lamp.append(fid)
	# One Lamplighter at most, over all the nights together (EvaluateRoutes; Codex on #1740).
	return {"okay": okay and forced_lamp.size() <= 1, "nights": nights_out, "forced_lamp": forced_lamp}

static func _routes_cs(view: Dictionary, cards: Array, answers: Dictionary, knowledge: Dictionary, strict_reports: bool) -> Dictionary:
	var t0: int = Time.get_ticks_usec() if SolverBackend.profiling_enabled else 0
	var ids: Array = view.people.map(func(p): return p.id)
	var env: Dictionary = _pack_view_env(view, ids)
	var role_tok_map: Dictionary = {}
	var packed_cards: Dictionary = _pack_activity_cards(ids, env.homes, cards, answers, role_tok_map, view.get("chronology", {}).get("curse", {}), env.get("summon", []), env.get("face", {}))
	var self_id: String = str(knowledge.get("self", "")) if knowledge.get("self") is String else ""
	var self_idx: int = ids.find(self_id) if self_id != "" else -1
	var own_role_str: String = str(knowledge.get("own_role", ""))
	var own_move_rc: int = _move_role_code(own_role_str)
	var own_role_tok: int = _intern_tok(role_tok_map, own_role_str)
	var own_nw: int = 1 if bool(C.ROLES.get(own_role_str, {}).get("night_walk", false)) else 0
	var own_outings_dict: Dictionary = knowledge.get("own_outings", {})
	var own_outings := PackedInt32Array()
	for ok_k in own_outings_dict:
		own_outings.append(int(ok_k))
		own_outings.append(1 if bool(own_outings_dict[ok_k]) else 0)
	var header := PackedInt32Array([
		ids.size(),
		1 if strict_reports else 0,
		self_idx,
		own_move_rc,
		own_role_tok,
		own_nw,
	])
	var pack_u: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
	SolverBackend.record_boundary_call("LiveActivity.routes", pack_u)
	var raw: PackedInt32Array = SolverBackend._bridge().LiveEvaluateRoutes(
		header, env.homes, env.deaths, own_outings, packed_cards.ints, packed_cards.doubles
	)
	var okay: bool = raw[0] != 0
	var fl_cnt: int = raw[1]
	var forced_lamp: Array = []
	for i in range(fl_cnt):
		forced_lamp.append(ids[raw[2 + i]])
	var m_pos: int = 2 + fl_cnt
	var m_cnt: int = raw[m_pos]
	var nights: Dictionary = {}
	var n_people: int = ids.size()
	for ni in range(m_cnt):
		var b: int = m_pos + 1 + ni * 3
		var n_int: int = raw[b]
		var comp_cnt: int = raw[b + 1]
		var fo_mask: int = raw[b + 2]
		var out_ids: Array = []
		if comp_cnt > 0:
			for p_i in range(n_people):
				if (fo_mask & (1 << p_i)) != 0:
					out_ids.append(ids[p_i])
		nights[str(n_int)] = {"compatible": comp_cnt, "forced_out": out_ids}
	return {"okay": okay, "nights": nights, "forced_lamp": forced_lamp}

static func _count(mask: int) -> int:
	var result = 0
	while mask:
		mask &= mask - 1
		result += 1
	return result
