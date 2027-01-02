## Parity between LiveActivity._sighting_contests_cs_batch and the GDScript slow oracle
## (Oracles.sighting_contests_slow in tools/live_activity_oracles.gd), covering the cases flagged by Lantern and Codex on PR #1338:
##   1. An own_face claim, with and without a proven innocent, and in a real deal (_real_deal).
##   2. A Night Watch who tells of their own face and is one of the contested tellers.
##   3. A known-dead Changeling (faces_end) with a proven innocent glimpsed:
##      - after_end = 0.0 (direct parity with Oracles.sighting_contests_slow)
##      - after_end = 0.4 (cs_batch compared against slow run with share * 0.4 and no faces_end)
##   4. A proven-innocent Medium known only through an unquoted relay — both kept (ri.RoleToken != 0)
##      and removed by a contest (relay_source innocent meta |= 1).
##   5. A Sexton's toll on a contested night (kept and removed via private exclusion).
extends SceneTree

const Activity = preload("res://workshop/live_activity.gd")
const Oracles = preload("res://tools/live_activity_oracles.gd")
const Caches = preload("res://workshop/caches.gd")
const SolverBackend = preload("res://workshop/solver_backend.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")

var checks: int = 0
var fails: int = 0
const TOL: float = 1e-9


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error("FAIL: " + label)


func _max_diff(a, b) -> float:
	if typeof(a) == TYPE_FLOAT or typeof(a) == TYPE_INT:
		if typeof(b) == TYPE_FLOAT or typeof(b) == TYPE_INT:
			return absf(float(a) - float(b))
		return INF
	if typeof(a) == TYPE_ARRAY and typeof(b) == TYPE_ARRAY:
		if a.size() != b.size():
			return INF
		var mx: float = 0.0
		for i in range(a.size()):
			mx = maxf(mx, _max_diff(a[i], b[i]))
		return mx
	if typeof(a) == TYPE_DICTIONARY and typeof(b) == TYPE_DICTIONARY:
		if a.size() != b.size():
			return INF
		var mx: float = 0.0
		for k in a:
			if not b.has(k):
				return INF
			mx = maxf(mx, _max_diff(a[k], b[k]))
		return mx
	return 0.0 if a == b else INF


func _view(extra: Dictionary = {}) -> Dictionary:
	var homes: Dictionary = {"a": "hill", "b": "docks", "c": "market", "d": "square", "e": "market", "f": "square", "g": "docks"}
	var people: Array = []
	for id in homes:
		people.append({"id": id, "name": id, "home": homes[id], "alive": true, "work": ""})
	var v: Dictionary = {
		"people": people,
		"evil_count": 2,
		"day": 4,
		"live_activity": true,
		"world_options": {"roles": true, "identities": true, "modifiers": ["marked"]},
		"script_minions": ["changeling", "poisoner"],
		"timeline": {"events": [], "deaths": {}, "death_ticks": {}, "executions": {}},
	}
	for k in extra:
		v[k] = extra[k]
	return v


func _card(id: String, kind: String, source: String, who: String, night: int, block: String, extra: Dictionary = {}) -> Dictionary:
	var c: Dictionary = {
		"id": id, "fact_id": id, "kind": kind, "source": source,
		"subject": who, "subjects": [who], "night": night, "block": block,
		"role": "", "data": {}, "observed_at": {"day": night, "phase": "night"},
		"hearing_weight": 1.0, "base_hearing_weight": 1.0,
	}
	for k in extra:
		c[k] = extra[k]
	return c


func _setup_contest(view: Dictionary, cards: Array) -> Dictionary:
	var checked: Array = Activity._with_forced(view, cards)
	var ids: Array = view.people.map(func(p): return p.id)
	var env: Dictionary = Activity._pack_view_env(view, ids)
	var curse: Dictionary = view.get("chronology", {}).get("curse", {})
	var packed: Dictionary = Activity._pack_activity_cards(ids, env.homes, checked, {}, {}, curse, env.get("summon", []), env.get("face", {}))
	var has_curse: bool = env.has_curse
	var stride: int = 4 if has_curse else 3
	var bridge = SolverBackend._bridge()
	var raw_prof: PackedFloat64Array = bridge.LiveAllProfiles(
		has_curse, env.homes, env.deaths, env.demon_events, has_curse, env.curse_from, env.curse_until,
		packed.ints, packed.doubles
	)
	var profiles: Array = []
	for i in range(ids.size()):
		var b: int = i * stride
		var p_dict: Dictionary = {"good": raw_prof[b], "minion": raw_prof[b + 1], "demon": raw_prof[b + 2]}
		if has_curse:
			p_dict["converted"] = raw_prof[b + 3]
		profiles.append(p_dict)
	var by_person: Dictionary = {}
	var silent: Dictionary = {}
	var passed_on: Dictionary = {}
	var cursed_by: Dictionary = {}
	for c in checked:
		if c.get("quoted", false):
			continue
		var tellers: Array = []
		var si: int = ids.find(str(c.get("source", "")))
		var ri: int = ids.find(str(c.get("relay_source", ""))) if c.has("relay_source") else -1
		if ri >= 0:
			tellers.append(ri)
		elif si >= 0:
			tellers.append(si)
		if tellers.is_empty():
			continue
		var passed: PackedInt32Array = Activity.passers_of(view, c)
		var named: Array = []
		if c.kind == "sighting":
			named = c.get("subjects", [c.get("subject", "")])
		elif c.kind == "alibi" and ri >= 0:
			named = [c.get("subject", "")]
		elif c.kind == "alibi" and ri < 0 and str(c.get("subject", "")) != str(c.get("source", "")):
			named = [c.get("subject", "")]
		elif c.kind == "report" and str(c.get("role", "")) == "nightwatch" and c.get("data") is Dictionary and not c.get("duty_only", false):
			named = preload("res://workshop/watch_reports.gd").seen(c)
			for x in range(ids.size()):
				if not ids[x] in named and not x in tellers:
					if not silent.has(x):
						silent[x] = {}
					for ti in tellers:
						silent[x][ti] = int(silent[x].get(ti, 0)) + 1
						if Activity._told_cursed(curse, c):
							cursed_by["%d:%d" % [x, ti]] = true
					Activity.note_passers(passed_on, cursed_by, x, passed)
		for who in named:
			var pi: int = ids.find(str(who))
			if pi < 0:
				continue
			for ti in tellers:
				if pi == ti:
					continue
				if not by_person.has(pi):
					by_person[pi] = {}
				by_person[pi][ti] = int(by_person[pi].get(ti, 0)) + 1
				if Activity._told_cursed(curse, c):
					cursed_by["%d:%d" % [pi, ti]] = true
			if not pi in tellers:
				Activity.note_passers(passed_on, cursed_by, pi, passed)
	for x in silent.keys() + passed_on.keys():
		if not by_person.has(x):
			by_person[x] = {}
	var private_ids: Array = cards.filter(func(x): return x.get("known_self", false)).map(func(x): return str(x.get("id", "")))
	var disproved: Dictionary = Activity._disproved_vouches(view, checked)
	Activity._answered_walks(checked, disproved)
	return {
		"view": view, "ids": ids, "env": env, "cards": cards, "checked": checked,
		"curse": curse, "profiles": profiles, "guard_items": [],
		"by_person": by_person, "silent": silent, "passed_on": passed_on, "cursed_by": cursed_by,
		"private_ids": private_ids, "disproved": disproved,
		"has_curse": has_curse, "stride": stride, "bridge": bridge, "packed": packed,
	}


func _view_innocent_a(extra: Dictionary = {}) -> Dictionary:
	var v: Dictionary = _view(extra)
	v.timeline = {
		"events": [{"kind": "demon_death", "at": {"day": 3}, "subjects": ["a"]}],
		"deaths": {"a": 3},
		"death_ticks": {"a": 12},
		"executions": {},
	}
	return v


func _check_contest_parity(label: String, view: Dictionary, cards: Array) -> void:
	Caches.clear_all()
	var s: Dictionary = _setup_contest(view, cards)
	check(not s.by_person.is_empty(), label + ": has contested sighter")
	var slow: Array = Oracles.sighting_contests_slow(
		s.view, s.ids, s.env, s.cards, s.checked, s.curse, s.profiles, s.guard_items,
		s.by_person, s.silent, s.passed_on, s.cursed_by, s.private_ids, s.disproved, s.has_curse, s.stride, s.bridge
	)
	var batch: Array = Activity._sighting_contests_cs_batch(
		s.view, s.ids, s.env, s.cards, s.checked, s.curse, s.profiles, s.guard_items,
		s.by_person, s.silent, s.passed_on, s.cursed_by, s.private_ids, s.disproved, s.has_curse, s.stride, s.bridge
	)
	var d: float = _max_diff(batch, slow)
	check(d <= TOL, "%s: cs_batch matches slow (max diff %.12f)" % [label, d])


func _check_contest_dispatch(label: String, view: Dictionary, cards: Array) -> void:
	Caches.clear_all()
	var s: Dictionary = _setup_contest(view, cards)
	check(not s.by_person.is_empty(), label + ": has contested sighter")
	var slow: Array = Oracles.sighting_contests_slow(
		s.view, s.ids, s.env, s.cards, s.checked, s.curse, s.profiles, s.guard_items,
		s.by_person, s.silent, s.passed_on, s.cursed_by, s.private_ids, s.disproved, s.has_curse, s.stride, s.bridge
	)
	var got: Array = Activity._sighting_contests(
		s.view, s.ids, s.env, s.cards, s.checked, s.profiles, s.guard_items, s.packed
	)
	var d: float = _max_diff(got, slow)
	check(d <= TOL, "%s: _sighting_contests matches slow (max diff %.12f)" % [label, d])


func _init() -> void:
	# Synthetic fixtures below isolate low-level _sighting_contests_cs_batch vs _slow parity
	# across specific card combinations (the game cannot produce arbitrary isolated subsets).
	# 1a. own_face claim without a proven innocent (directly tests cs_batch vs slow).
	_check_contest_parity(
		"own_face without innocent",
		_view(),
		[
			_card("sd", "sighting", "g", "d", 1, "docks"),
			_card("hd", "alibi", "d", "d", 1, "square"),
			_card("sc", "sighting", "a", "c", 1, "hill"),
			_card("hc", "alibi", "c", "c", 1, "market"),
			_card("of", "own_face", "d", "d", 1, "docks", {"hearing_weight": 0.7}),
		]
	)

	# 1b. own_face claim WITH a proven innocent.
	var v_1b: Dictionary = _view_innocent_a()
	check(Activity.face_innocents(v_1b).has("a"), "own_face with innocent: a is face_innocent")
	_check_contest_parity(
		"own_face with innocent",
		v_1b,
		[
			_card("sa", "sighting", "g", "a", 1, "docks"),
			_card("sc", "sighting", "b", "c", 1, "market"),
			_card("hc", "alibi", "c", "c", 1, "market"),
			_card("sd", "sighting", "g", "d", 1, "docks"),
			_card("of", "own_face", "d", "d", 1, "docks", {"hearing_weight": 0.8}),
		]
	)

	# 1c. "They never left home", said of someone who had told of a walk (_answered_walks), beside a home alibi of another.
	var walked: Array = [
		_card("cw", "claim", "a", "a", -1, "", {"role": "nightwatch"}),
		_card("rw", "report", "a", "a", 1, "docks", {"role": "nightwatch", "data": {"block": "docks", "who": "b", "out": true}}),
		_card("vw", "alibi", "c", "a", 1, "hill"),
		_card("hb", "alibi", "b", "b", 1, "docks"),
	]
	_check_contest_parity("never left, told of a walker", _view(), walked)
	_check_contest_parity("never left, beside an own face", _view(), walked + [_card("of", "own_face", "b", "b", 1, "docks", {"hearing_weight": 0.7})])

	# 2. Night Watch who tells of their own face and is one of the contested tellers.
	_check_contest_parity(
		"nightwatch own_face contested teller",
		_view_innocent_a(),
		[
			_card("nw1", "report", "d", "d", 1, "docks", {"role": "nightwatch", "data": {"block": "docks", "who": "c", "out": true}}),
			_card("sc", "sighting", "b", "c", 1, "docks"),
			_card("hc", "alibi", "c", "c", 1, "market"),
			_card("sd", "sighting", "g", "d", 1, "docks"),
			_card("of", "own_face", "d", "d", 1, "docks", {"hearing_weight": 0.6}),
		]
	)

	# 2b. own_face with known_self=true and self_doubt=0.25 (removed by private exclusion):
	# verifies C# reads hearing_weight (1.0), never 1 - self_doubt (0.75).
	_check_contest_parity(
		"own_face known_self uses hearing_weight",
		_view(),
		[
			_card("sd", "sighting", "g", "d", 1, "docks"),
			_card("hd", "alibi", "d", "d", 1, "square"),
			_card("sc", "sighting", "b", "c", 1, "docks"),
			_card("hc", "alibi", "c", "c", 1, "market"),
			_card("of_self", "own_face", "d", "d", 1, "docks", {"known_self": true, "self_doubt": 0.25, "hearing_weight": 1.0}),
		]
	)

	# 2c. own_face passed on (passed_by) by a contested teller (removed via PassersEvil).
	_check_contest_parity(
		"own_face passed_by contested teller",
		_view(),
		[
			_card("of_p", "own_face", "e", "e", 1, "docks", {"hearing_weight": 0.8, "passed_by": {"b": {"day": 2, "phase": "evening"}}}),
			_card("se", "sighting", "g", "e", 1, "docks"),
			_card("he", "alibi", "e", "e", 1, "market"),
			_card("sd", "sighting", "b", "d", 1, "docks"),
			_card("sc", "sighting", "f", "c", 1, "hill"),
		]
	)

	# 2d. says_there across Warden, Medium, Confessor, Lamplighter, and admitted sighting (kept and removed).
	_check_contest_parity(
		"own_face says_there warden",
		_view(),
		[
			_card("of_d", "own_face", "d", "d", 1, "docks", {"hearing_weight": 0.6}),
			_card("wd_d", "report", "d", "d", 1, "", {"role": "warden", "data": {"target": "b"}}),  # b lives on docks
			_card("sd", "sighting", "g", "d", 1, "docks"),
			_card("hd", "alibi", "d", "d", 1, "square"),
			_card("sc", "sighting", "b", "c", 1, "market"),
		]
	)
	_check_contest_parity(
		"own_face says_there medium",
		_view(),
		[
			_card("of_d", "own_face", "d", "d", 1, "docks", {"hearing_weight": 0.6}),
			_card("md_d", "report", "d", "d", 1, "docks", {"role": "medium", "data": {"block": "docks"}}),
			_card("sd", "sighting", "g", "d", 1, "docks"),
			_card("hd", "alibi", "d", "d", 1, "square"),
			_card("sc", "sighting", "b", "c", 1, "market"),
		]
	)
	_check_contest_parity(
		"own_face says_there confessor",
		_view(),
		[
			_card("of_d", "own_face", "d", "d", 1, "docks", {"hearing_weight": 0.6}),
			_card("cf_d", "report", "d", "d", 1, "", {"role": "confessor", "data": {"loc": "wharf", "target": "c", "good": true}}),
			_card("sd", "sighting", "g", "d", 1, "docks"),
			_card("hd", "alibi", "d", "d", 1, "square"),
			_card("sc", "sighting", "b", "c", 1, "market"),
		]
	)
	_check_contest_parity(
		"own_face says_there lamplighter",
		_view(),
		[
			_card("of_d", "own_face", "d", "d", 1, "docks", {"hearing_weight": 0.6}),
			_card("ll_d", "report", "d", "d", 1, "", {"role": "lamplighter", "data": {"count": 2}}),
			_card("sd", "sighting", "g", "d", 1, "docks"),
			_card("hd", "alibi", "d", "d", 1, "square"),
			_card("sc", "sighting", "b", "c", 1, "market"),
		]
	)
	_check_contest_parity(
		"own_face says_there admitted sighting",
		_view(),
		[
			_card("of_d", "own_face", "d", "d", 1, "docks", {"hearing_weight": 0.6}),
			_card("ad_d", "sighting", "d", "d", 1, "docks", {"admitted": true}),
			_card("sd", "sighting", "g", "d", 1, "docks"),
			_card("hd", "alibi", "d", "d", 1, "square"),
			_card("sc", "sighting", "b", "c", 1, "market"),
		]
	)

	# 2e. own_face on a Sexton-tolled night (kept vs removed via private exclusion).
	_check_contest_parity(
		"own_face on sexton tolled night",
		_view_innocent_a(),
		[
			_card("sx", "report", "e", "e", 1, "market", {"role": "sexton", "data": {"night": 1}, "known_self": true}),
			_card("of_d", "own_face", "d", "d", 1, "docks", {"hearing_weight": 0.8}),
			_card("sa", "sighting", "g", "a", 1, "docks"),
			_card("sd", "sighting", "b", "d", 1, "docks"),
			_card("hc", "alibi", "c", "c", 1, "market"),
			_card("sc", "sighting", "f", "c", 1, "docks"),
		]
	)

	# 2f. Two own_face claims on the same night (verifies rest product and kept mask).
	_check_contest_parity(
		"two own_face claims same night",
		_view_innocent_a(),
		[
			_card("of_d", "own_face", "d", "d", 1, "docks", {"hearing_weight": 0.6}),
			_card("of_c", "own_face", "c", "c", 1, "docks", {"hearing_weight": 0.5}),
			_card("sa", "sighting", "g", "a", 1, "docks"),
			_card("sd", "sighting", "g", "d", 1, "docks"),
			_card("sc", "sighting", "b", "c", 1, "docks"),
			_card("scd", "sighting", "b", "d", 1, "docks", {"subjects": ["c", "d"]}),
			_card("nw", "report", "f", "f", 1, "docks", {"role": "nightwatch", "data": {"block": "docks", "who": "c", "out": true}}),
		]
	)

	# 2g. own_face with faces_end: after_end=0.0 (own_face on night>=ends ignored) and soft after_end=0.4.
	_check_contest_parity(
		"own_face faces_end after_end=0.0",
		_view_innocent_a({"faces_end": 2}),
		[
			_card("of2", "own_face", "d", "d", 2, "docks", {"hearing_weight": 0.9}),
			_card("sd2", "sighting", "g", "d", 2, "docks"),
			_card("sc2", "sighting", "b", "c", 2, "docks"),
			_card("hc2", "alibi", "c", "c", 2, "market"),
			_card("sd1", "sighting", "f", "d", 1, "docks"),
		]
	)
	var soft_of_cards: Array = [
		_card("of1", "own_face", "d", "d", 1, "docks", {"hearing_weight": 0.7}),
		_card("sd2", "sighting", "g", "d", 2, "docks"),
		_card("sc2", "sighting", "b", "c", 2, "docks"),
		_card("hc2", "alibi", "c", "c", 2, "market"),
		_card("sf2", "sighting", "g", "f", 2, "docks"),
		_card("sa1", "sighting", "f", "a", 1, "square"),
	]
	Caches.clear_all()
	var s_of_soft: Dictionary = _setup_contest(_view_innocent_a({"faces_end": 2}), soft_of_cards)
	var of_soft_env: Dictionary = s_of_soft.env.duplicate(true)
	of_soft_env.face["ends"] = 2
	of_soft_env.face["after_end"] = 0.4
	var batch_of_soft: Array = Activity._sighting_contests_cs_batch(
		s_of_soft.view, s_of_soft.ids, of_soft_env, s_of_soft.cards, s_of_soft.checked, s_of_soft.curse, s_of_soft.profiles, s_of_soft.guard_items,
		s_of_soft.by_person, s_of_soft.silent, s_of_soft.passed_on, s_of_soft.cursed_by, s_of_soft.private_ids, s_of_soft.disproved, s_of_soft.has_curse, s_of_soft.stride, s_of_soft.bridge
	)
	var slow_of_soft: Array = Oracles.sighting_contests_slow(
		s_of_soft.view, s_of_soft.ids, of_soft_env, s_of_soft.cards, s_of_soft.checked, s_of_soft.curse, s_of_soft.profiles, s_of_soft.guard_items,
		s_of_soft.by_person, s_of_soft.silent, s_of_soft.passed_on, s_of_soft.cursed_by, s_of_soft.private_ids, s_of_soft.disproved, s_of_soft.has_curse, s_of_soft.stride, s_of_soft.bridge
	)
	var d_of_soft: float = _max_diff(batch_of_soft, slow_of_soft)
	check(d_of_soft <= TOL, "own_face before ends with after_end=0.4 matches slow (max diff %.12f)" % d_of_soft)

	# 2h. A real deal with a face-stealer in it (Lantern's review of #1549).
	_real_deal()

	# 3a. Known-dead Changeling (faces_end = 2) with a proven innocent glimpsed (after_end = 0.0).
	var v_3a: Dictionary = _view_innocent_a({"faces_end": 2})
	check(Activity.face_innocents(v_3a).has("a"), "faces_end after_end=0.0: a is face_innocent")
	_check_contest_parity(
		"faces_end after_end=0.0 with innocent",
		v_3a,
		[
			_card("sa1", "sighting", "g", "a", 1, "docks"),
			_card("sc1", "sighting", "b", "c", 1, "docks"),
			_card("sa2", "sighting", "g", "a", 2, "docks"),
			_card("sc2", "sighting", "b", "c", 2, "docks"),
			_card("hc2", "alibi", "c", "c", 2, "market"),
			_card("sd1", "sighting", "f", "d", 1, "square"),
		]
	)

	# 3b. Soft faces_end (after_end = 0.4) — cs_batch should treat nights >= 2 as share * 0.4.
	var soft_cards: Array = [
		_card("sa2", "sighting", "g", "a", 2, "docks"),
		_card("sc2", "sighting", "b", "c", 2, "docks"),
		_card("hc2", "alibi", "c", "c", 2, "market"),
		_card("sf2", "sighting", "g", "f", 2, "docks"),
		_card("sa1", "sighting", "f", "a", 1, "square"),
	]
	Caches.clear_all()
	var s_soft: Dictionary = _setup_contest(_view_innocent_a({"faces_end": 2}), soft_cards)
	var soft_env: Dictionary = s_soft.env.duplicate(true)
	soft_env.face["ends"] = 2
	soft_env.face["after_end"] = 0.4
	var batch_soft: Array = Activity._sighting_contests_cs_batch(
		s_soft.view, s_soft.ids, soft_env, s_soft.cards, s_soft.checked, s_soft.curse, s_soft.profiles, s_soft.guard_items,
		s_soft.by_person, s_soft.silent, s_soft.passed_on, s_soft.cursed_by, s_soft.private_ids, s_soft.disproved, s_soft.has_curse, s_soft.stride, s_soft.bridge
	)
	# Reference: compute slow path on night-2-only cards with face.share * 0.4 and no faces_end.
	var s_ref_env: Dictionary = s_soft.env.duplicate(true)
	s_ref_env.face["share"] = float(s_soft.env.face["share"]) * 0.4
	s_ref_env.face["ends"] = 2147483647
	var ref_cards: Array = [
		_card("sa2", "sighting", "g", "a", 2, "docks"),
		_card("sc2", "sighting", "b", "c", 2, "docks"),
		_card("hc2", "alibi", "c", "c", 2, "market"),
		_card("sf2", "sighting", "g", "f", 2, "docks"),
	]
	Caches.clear_all()
	var s_ref: Dictionary = _setup_contest(_view_innocent_a({"faces_end": 2147483647}), ref_cards)
	# Compare soft cs_batch removing f (which also drops sa1, triggering RecomputeFaceFields on night 2)
	# against slow path removing f from the reference night-2-only cards with share * 0.4.
	var p_f: int = s_soft.ids.find("f")
	var p_a: int = s_soft.ids.find("a")
	var soft_a_alt: Array = []
	for entry in batch_soft:
		if int(entry.person) == p_a and p_f in entry.sighters:
			var fi: int = entry.sighters.find(p_f)
			var mask_idx: int = (1 << fi) - 1
			soft_a_alt = entry.subsets[mask_idx].alt
	# Build exact night-2 reference profile with f removed and share * 0.4.
	var minus_ref: Array = ref_cards.filter(func(c): return str(c.source) != "f")
	var p_ref: Dictionary = Activity._pack_activity_cards(s_ref.ids, s_ref_env.homes, minus_ref, {}, {}, s_ref.curse, s_ref_env.get("summon", []), s_ref_env.face)
	var raw_ref: PackedFloat64Array = s_ref.bridge.LiveAllProfiles(
		s_ref.has_curse, s_ref_env.homes, s_ref_env.deaths, s_ref_env.demon_events, s_ref.has_curse, s_ref_env.curse_from, s_ref_env.curse_until,
		p_ref.ints, p_ref.doubles
	)
	var ref_a_alt: Array = [raw_ref[p_a * s_ref.stride], raw_ref[p_a * s_ref.stride + 1], raw_ref[p_a * s_ref.stride + 2], 0.0]
	var d_soft: float = _max_diff(soft_a_alt, ref_a_alt)
	print("ids=%s p_a=%d p_f=%d soft_a_alt=%s ref_a_alt=%s" % [str(s_soft.ids), p_a, p_f, str(soft_a_alt), str(ref_a_alt)])
	check(not soft_a_alt.is_empty() and d_soft <= TOL, "faces_end after_end=0.4 matches share*0.4 on night>=ends (max diff %.12f)" % d_soft)

	# 4a. Proven-innocent Medium known only from an unquoted relay (kept when another sighter is removed).
	_check_contest_parity(
		"innocent implicit Medium kept",
		_view_innocent_a(),
		[
			_card("rel_m", "sighting", "e", "c", 1, "market", {"relay_source": "a", "relay_observed_at": {"day": 2}}),
			_card("sa", "sighting", "g", "a", 1, "docks"),
			_card("sb", "sighting", "f", "c", 1, "market"),
			_card("sd", "sighting", "b", "d", 1, "docks"),
			_card("sd2", "sighting", "g", "d", 1, "docks"),
		]
	)

	# 4b. Proven-innocent Medium known only from an unquoted relay (removed by contest -> relay_source meta |= 1).
	_check_contest_parity(
		"innocent implicit Medium removed by relay contest",
		_view_innocent_a(),
		[
			_card("rel_m", "sighting", "e", "c", 1, "market", {"relay_source": "a", "relay_observed_at": {"day": 2}}),
			_card("sa", "sighting", "g", "a", 1, "docks"),
			_card("sc", "sighting", "b", "c", 1, "market"),
			_card("hc", "alibi", "c", "c", 1, "market"),
			_card("sd", "sighting", "f", "a", 1, "square"),
		]
	)

	# 4c. A Night Watch list heard only second-hand (Michael, Dec 23): from one person, from two, and from one who
	# told it under a Revenant's curse.
	var told_2: Dictionary = {"day": 2, "phase": "evening"}
	for way in [["one passer", {"b": told_2}, {}], ["two passers", {"b": told_2, "g": told_2}, {}],
			["a turned passer", {"b": told_2}, {"chronology": {"curse": {"from": 8, "until": 12, "executed": "g", "yes_voters": ["b"], "alive": ["b"]}, "epochs": {}}}]]:
		_check_contest_parity(
			"a list passed on, " + way[0],
			_view(way[2]),
			[
				_card("nw", "report", "e", "e", 1, "docks", {"role": "nightwatch", "data": {"block": "docks", "who": "c", "out": true}, "passed_by": way[1]}),
				_card("hc", "alibi", "c", "c", 1, "market"),
				_card("sd", "sighting", "b", "d", 1, "docks"),
				_card("hd", "alibi", "d", "d", 1, "square"),
				_card("sc", "sighting", "g", "c", 1, "docks"),
			]
		)

	# 5. Sexton's toll on a contested night (kept and removed via private exclusion).
	_check_contest_parity(
		"sexton toll on contested night",
		_view_innocent_a(),
		[
			_card("sx", "report", "e", "e", 1, "market", {"role": "sexton", "data": {"night": 1}, "known_self": true}),
			_card("sa", "sighting", "g", "a", 1, "docks"),
			_card("sc", "sighting", "b", "c", 1, "docks"),
			_card("hc", "alibi", "c", "c", 1, "market"),
			_card("sd", "sighting", "f", "c", 1, "docks"),
		]
	)

	# --- Scion succession split parity cases (PR #1344, Lantern) ---
	_check_scion_split_parity(
		"scion own_face before hanging",
		_view_scion(),
		[
			_card("of1", "own_face", "d", "d", 1, "docks", {"hearing_weight": 0.8}),
			_card("sd1", "sighting", "g", "d", 1, "docks"),
			_card("sc1", "sighting", "b", "c", 1, "market"),
			_card("sd2", "sighting", "g", "d", 2, "docks"),
			_card("sc2", "sighting", "b", "c", 2, "docks"),
		]
	)

	_check_scion_split_parity(
		"scion own_face after hanging",
		_view_scion(),
		[
			_card("sd1", "sighting", "g", "d", 1, "docks"),
			_card("sc1", "sighting", "b", "c", 1, "market"),
			_card("of2", "own_face", "d", "d", 2, "docks", {"hearing_weight": 0.8}),
			_card("sd2", "sighting", "g", "d", 2, "docks"),
			_card("sc2", "sighting", "b", "c", 2, "docks"),
		]
	)

	_check_scion_split_parity(
		"scion nightwatch report on other side from own_face",
		_view_scion(),
		[
			_card("of1", "own_face", "d", "d", 1, "docks", {"hearing_weight": 0.7}),
			_card("sd1", "sighting", "g", "d", 1, "docks"),
			_card("nw2", "report", "d", "d", 2, "docks", {"role": "nightwatch", "data": {"block": "docks", "who": "c", "out": true}}),
			_card("sc2", "sighting", "b", "c", 2, "docks"),
		]
	)

	_check_scion_split_parity(
		"scion sexton toll on one side and sighting on other",
		_view_scion(),
		[
			_card("sx1", "report", "e", "e", 1, "market", {"role": "sexton", "data": {"night": 1}}),
			_card("sd1", "sighting", "g", "d", 1, "docks"),
			_card("sd2", "sighting", "g", "d", 2, "docks"),
			_card("sc2", "sighting", "b", "c", 2, "docks"),
		]
	)

	_check_scion_split_parity(
		"scion own_face with says_there warden and sexton toll across split",
		_view_scion({"faces_end": 3}),
		[
			_card("of1", "own_face", "d", "d", 1, "docks", {"hearing_weight": 0.7}),
			_card("wd1", "report", "d", "d", 1, "", {"role": "warden", "data": {"target": "b"}}),
			_card("sd1", "sighting", "g", "d", 1, "docks"),
			_card("sx2", "report", "e", "e", 2, "market", {"role": "sexton", "data": {"night": 2}}),
			_card("of2", "own_face", "d", "d", 2, "docks", {"hearing_weight": 0.8}),
			_card("sd2", "sighting", "g", "d", 2, "docks"),
			_card("sd3", "sighting", "g", "d", 3, "docks"),
		]
	)

	# Implicit innocent Medium (relay on night 1, glimpse on night 2) + known-dead Changeling (after_end=0.0).
	var v_sc_med: Dictionary = _view_scion({"faces_end": 3})
	check(Activity.face_innocents(v_sc_med).has("a"), "scion implicit Medium: a is face_innocent")
	_check_scion_split_parity(
		"scion implicit innocent Medium across split with faces_end",
		v_sc_med,
		[
			_card("rel_m", "sighting", "e", "c", 1, "market", {"relay_source": "a", "relay_observed_at": {"day": 2}}),
			_card("sa1", "sighting", "g", "a", 1, "docks"),
			_card("sa2", "sighting", "g", "a", 2, "docks"),
			_card("sd2", "sighting", "f", "d", 2, "docks"),
			_card("sd3", "sighting", "g", "d", 3, "docks"),
		]
	)

	# Soft faces_end (after_end=0.4) on Scion split post side (night 2 >= ends=2, relay removed by split).
	var sc_soft_cards: Array = [
		_card("rel_m", "sighting", "e", "c", 1, "market", {"relay_source": "a", "relay_observed_at": {"day": 2}}),
		_card("sa2", "sighting", "g", "a", 2, "docks"),
		_card("sd2", "sighting", "f", "d", 2, "docks"),
	]
	Caches.clear_all()
	var sc_view: Dictionary = _view_scion({"faces_end": 2})
	var sc_ids: Array = sc_view.people.map(func(p): return p.id)
	var sc_env: Dictionary = Activity._pack_view_env(sc_view, sc_ids)
	sc_env.face["ends"] = 2
	sc_env.face["after_end"] = 0.4
	var sc_batch: Array = Activity._scion_succession_splits_cs(sc_view, sc_ids, sc_env, sc_soft_cards)
	var sc_ref_env: Dictionary = sc_env.duplicate(true)
	sc_ref_env.face["share"] = float(sc_env.face["share"]) * 0.4
	sc_ref_env.face["ends"] = 2147483647
	var sc_ref_slow: Array = Oracles.scion_succession_splits_slow(sc_view, sc_ids, sc_ref_env, sc_soft_cards)
	var d_sc_soft: float = _max_diff(sc_batch[0].post_profiles, sc_ref_slow[0].post_profiles)
	check(sc_batch.size() == 1 and d_sc_soft <= TOL, "scion faces_end after_end=0.4 post matches share*0.4 (max diff %.12f)" % d_sc_soft)

	_check_maniac_variants_parity()

	print("CONTEST_BATCH_PARITY checks=%d fails=%d" % [checks, fails])
	quit(1 if fails > 0 else 0)


## Parity between LiveActivity._home_variants_batch (ComputeManiacVariantsBatch) and a fresh
## per-variant reference using LiveAllProfiles + _sighting_contests(..., skip_balance=true) +
## _guard_alt, including a curse window, converted sighter, Warden guard, and warm/cold cache order.
func _check_maniac_variants_parity() -> void:
	const Maniac = preload("res://workshop/maniac.gd")
	var v: Dictionary = _view({
		"script_minions": ["maniac", "poisoner"],
		"chronology": {"curse": {"from_day": 1, "until_day": 3, "possible": true}},
		"timeline": {
			"events": [{"kind": "demon_death", "at": {"day": 2}, "subjects": ["g"]}],
			"deaths": {"g": 2},
			"death_ticks": {"g": 6},
			"executions": {"2": ["f"]},
		},
	})
	var cards: Array = [
		_card("s1_d", "sighting", "b", "d", 1, "docks"),
		_card("s1_c", "sighting", "e", "c", 1, "market", {"observed_at": {"day": 2, "phase": "morning"}}),
		_card("s2_d", "sighting", "e", "d", 2, "market", {"observed_at": {"day": 2, "phase": "evening"}}),
		_card("s2_a", "sighting", "b", "a", 2, "square"),
		_card("a1_d", "alibi", "d", "d", 1, "square"),
		_card("nw1", "report", "c", "c", 1, "docks", {"role": "nightwatch", "data": {"block": "docks", "seen": ["d"]}}),
		_card("bell1", "report", "a", "a", 1, "", {"role": "sexton", "data": {"night": 1}}),
		_card("bell2", "report", "a", "a", 2, "", {"role": "sexton", "data": {"night": 2}}),
	]
	var ids: Array = v.people.map(func(p): return str(p.id))
	var checked: Array = Activity._with_forced(v, cards)
	var env: Dictionary = Activity._pack_view_env(v, ids)
	var stride: int = 4 if env.has_curse else 3
	var curse: Dictionary = v.get("chronology", {}).get("curse", {})
	var packed: Dictionary = Activity._pack_activity_cards(ids, env.homes, checked, {}, {}, curse, env.get("summon", []), env.get("face", {}), false)
	var bridge = SolverBackend._bridge()
	var raw_prof: PackedFloat64Array = bridge.LiveAllProfiles(
		env.has_curse, env.homes, env.deaths, env.demon_events, env.has_curse, env.curse_from, env.curse_until,
		packed.ints, packed.doubles
	)
	var profiles: Array = []
	for i in range(ids.size()):
		var p: Dictionary = {"good": raw_prof[i * stride], "minion": raw_prof[i * stride + 1], "demon": raw_prof[i * stride + 2]}
		if env.has_curse:
			p["converted"] = raw_prof[i * stride + 3]
		profiles.append(p)
	var guard_items: Array = [{"source": 0, "target": 1, "night": 1, "r": 0.5}]
	var nights_list: Array = [1 << 1, 1 << 2, (1 << 1) | (1 << 2)]

	# Cold batched run (with shared_fm populated by base _sighting_contests).
	Caches.clear_all()
	var fm: Dictionary = {}
	var base_contests: Array = Activity._sighting_contests(v, ids, env, cards, checked, profiles, guard_items, packed, fm, false)
	check(not base_contests.is_empty(), "maniac_variants_batch parity: has contests")
	var got_cold: Array = Activity._home_variants_batch(v, ids, env, cards, checked, packed, fm, guard_items, profiles, base_contests, stride, nights_list)

	# Warm subset/reordered run hits cache identically.
	var got_warm: Array = Activity._home_variants_batch(v, ids, env, cards, checked, packed, fm, guard_items, profiles, base_contests, stride, [nights_list[2], nights_list[0]])
	check(_max_diff(got_warm[0], got_cold[2]) == 0.0 and _max_diff(got_warm[1], got_cold[0]) == 0.0,
		"maniac_variants_batch warm cache hit is exact across order")

	# Fallback run when shared_fm has no _contest_plan (simulates _contests_result_cache hit).
	var got_noplan: Array = Activity._home_variants_batch(v, ids, env, cards, checked, packed, {}, guard_items, profiles, base_contests, stride, nights_list)
	check(_max_diff(got_noplan, got_cold) == 0.0, "maniac_variants_batch fallback plan matches cached plan")

	# Compare every variant against fresh per-variant reference.
	var mx: float = 0.0
	for mi in range(nights_list.size()):
		var nights: int = int(nights_list[mi])
		var out_env: Dictionary = env.duplicate(false)
		out_env["demon_events"] = Maniac.home_events(env.demon_events, nights)
		var raw_v: PackedFloat64Array = bridge.LiveAllProfiles(
			env.has_curse, env.homes, env.deaths, out_env.demon_events, env.has_curse, env.curse_from, env.curse_until,
			packed.ints, packed.doubles
		)
		var ref_profs: Array = []
		for i in range(ids.size()):
			var rp: Dictionary = profiles[i].duplicate(false)
			rp["demon"] = raw_v[i * stride + 2]
			ref_profs.append(rp)
		mx = maxf(mx, _max_diff(got_cold[mi].profiles, ref_profs))
		var ref_c: Array = Activity._sighting_contests(v, ids, out_env, cards, checked, ref_profs, guard_items, packed, {}, true)
		mx = maxf(mx, _max_diff(got_cold[mi].contests, ref_c))
		var ref_g: Array = Activity._guard_alt(guard_items, out_env, packed, env.has_curse, stride)
		mx = maxf(mx, _max_diff(got_cold[mi].guards.alt, ref_g))
	check(mx <= TOL, "maniac_variants_batch matches per-variant reference with curse+guards+contests (max diff %.12f)" % mx)

	# Without guards, with contests (verify guard_alt omitted and diffs stay <= TOL).
	Caches.clear_all()
	var fm_ng: Dictionary = {}
	var base_ng: Array = Activity._sighting_contests(v, ids, env, cards, checked, profiles, [], packed, fm_ng, false)
	var got_ng: Array = Activity._home_variants_batch(v, ids, env, cards, checked, packed, fm_ng, [], profiles, base_ng, stride, nights_list)
	var mx_ng: float = 0.0
	for mi in range(nights_list.size()):
		var out_env: Dictionary = env.duplicate(false)
		out_env["demon_events"] = Maniac.home_events(env.demon_events, int(nights_list[mi]))
		var raw_v: PackedFloat64Array = bridge.LiveAllProfiles(
			env.has_curse, env.homes, env.deaths, out_env.demon_events, env.has_curse, env.curse_from, env.curse_until,
			packed.ints, packed.doubles
		)
		var ref_profs: Array = []
		for i in range(ids.size()):
			var rp: Dictionary = profiles[i].duplicate(false)
			rp["demon"] = raw_v[i * stride + 2]
			ref_profs.append(rp)
		var ref_c: Array = Activity._sighting_contests(v, ids, out_env, cards, checked, ref_profs, [], packed, {}, true)
		mx_ng = maxf(mx_ng, _max_diff(got_ng[mi].contests, ref_c))
	check(mx_ng <= TOL, "maniac_variants_batch matches reference without guards (max diff %.12f)" % mx_ng)

	# Real-deal guard check: same shared_fm used with [] guards then [guard] never reuses stale guard pack.
	Caches.clear_all()
	var fm_g: Dictionary = {}
	var base_g0: Array = Activity._sighting_contests(v, ids, env, cards, checked, profiles, [], packed, fm_g, false)
	var got_g1: Array = Activity._home_variants_batch(v, ids, env, cards, checked, packed, fm_g, guard_items, profiles, base_g0, stride, [1 << 1])
	check(got_g1[0].has("guards") and got_g1[0].guards.alt.size() == 1 and got_g1[0].contests[0].subsets[0].has("guard_alt"),
		"maniac_variants_batch rebuilds guard pack from its own guard_items")


## A real town with a Changeling dealt, at its second day's meeting: every good listener's own view and cards, and on
## top of them one person's word that they met their own face on a night they were reported out. Real ones are too rare
## to search for, so this one is set; anyone reported out may say it, truly or not (OwnFace).
func _real_deal() -> void:
	var changeling_town := func():
		var s = ScriptDef.default_script()
		s.minions = ["changeling", "poisoner", "revenant"]
		s.forced = ["changeling"]
		return s
	# Setup only: someone living whom others reported out by night, in a listener's contested cards.
	var f: Dictionary = Seeds.search(2, func(g):
		if g.w.living_with_role("changeling") == null:
			return {}
		var found: Array = []
		for l in g.w.living_good():
			var pr: Dictionary = g._workshop_plans.get(l.id + ":good", {}).get("prepared", {})
			if pr.is_empty():
				continue
			for c in pr.view.cards:
				var who: String = str(c.get("subject", ""))
				if str(c.get("kind", "")) == "sighting" and not c.get("admitted", false) and not c.get("quoted", false) and who != str(c.get("source", "")) \
						and who != l.id and int(c.get("night", -1)) >= 1 and g.w.by_id.has(who) and g.w.by_id[who].alive:
					found.append({"l": l.id, "who": who, "night": int(c.night), "block": str(c.block)})
					break
		return {"found": found} if not found.is_empty() else {}, 7, Seeds.SEEDS_FROM, 30, changeling_town)
	check(not f.is_empty(), "a real deal with a Changeling and someone reported out")
	if f.is_empty():
		return
	var tried: int = 0
	for x in f.found:
		var view: Dictionary = f.g._workshop_plans[x.l + ":good"].prepared.view.duplicate(true)
		view["live_activity"] = true
		view.cards.append(_card("of_real", "own_face", x.who, x.who, x.night, x.block, {"hearing_weight": 0.6}))
		var cards: Array = view.cards.filter(func(c): return not c.get("context_only", false))
		Caches.clear_all()
		if _setup_contest(view, cards).by_person.is_empty():
			continue
		tried += 1
		_check_contest_parity("real deal, %s hears %s tell of their own face" % [x.l, x.who], view, cards)
	check(tried > 0, "a listener weighs a contested sighter there (%d)" % tried)


func _view_scion(extra: Dictionary = {}) -> Dictionary:
	var v: Dictionary = _view(extra)
	v.script_minions = ["changeling", "scion", "poisoner"]
	v.timeline = {
		"events": [{"kind": "demon_death", "at": {"day": 3}, "subjects": ["a"]}],
		"deaths": {"a": 3, "f": 2},
		"death_ticks": {"a": 12, "f": 10},
		"executions": {"2": ["f"]},
	}
	return v


func _check_scion_split_parity(label: String, view: Dictionary, cards: Array) -> void:
	Caches.clear_all()
	var ids: Array = view.people.map(func(p): return p.id)
	var env: Dictionary = Activity._pack_view_env(view, ids)
	var slow: Array = Oracles.scion_succession_splits_slow(view, ids, env, cards)
	check(not slow.is_empty(), label + ": has scion split")
	var packed_checked: Dictionary = Activity._pack_activity_cards(ids, env.homes, cards, {}, {}, view.get("chronology", {}).get("curse", {}), env.get("summon", []), env.get("face", {}), false)
	var got: Array = Activity._scion_succession_splits_cs(view, ids, env, cards, [], packed_checked, {})
	var d: float = _max_diff(got, slow)
	check(d <= TOL, "%s: scion_splits matches slow (max diff %.12f)" % [label, d])
