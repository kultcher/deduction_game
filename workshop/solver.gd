## Small exhaustive constraint solver. Receives public evidence only, never hidden truth.
## Counts measure compatible assignments, NOT posterior probabilities.
extends RefCounted
const WatchReports = preload("res://workshop/watch_reports.gd")
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Domain = preload("res://workshop/world_domain.gd")
const Roles = preload("res://workshop/role_constraints.gd")
const History = preload("res://workshop/live_history.gd")
const Activity = preload("res://workshop/live_activity.gd")

const CoronerList = preload("res://workshop/coroner_list.gd")
const MediumTold = preload("res://workshop/medium_told.gd")
const Graph = preload("res://workshop/case_graph.gd")
const TimeModel = preload("res://workshop/chronology.gd")
const Profiler = preload("res://workshop/profiler.gd")
static var universes: Dictionary = {}
static var report_matches: Dictionary = {}
static var movement_cache: Dictionary = {}
static var solve_cache: Dictionary = {}
static var conflict_cache: Dictionary = {}
static var reuse_solves = true # Offline parity checks can bypass memoization.
static var _cached_people = null
static var _cached_ids: Array = []
static var _cached_idx: Dictionary = {}
static var _cached_block_masks: Dictionary = {}
static var _cached_cards_ref = null
static var _cached_cards_size: int = 0
static var _cached_card_idx: Dictionary = {}

static func _ensure_people(view: Dictionary) -> void:
	if view.people == _cached_people:
		return
	_cached_people = view.people.duplicate(true)
	_cached_ids = []
	_cached_idx = {}
	_cached_block_masks = {}
	for i in range(view.people.size()):
		var p: Dictionary = view.people[i]
		_cached_idx[p.id] = i
		_cached_ids.append(p.id)
		_cached_block_masks[p.home] = _cached_block_masks.get(p.home, 0) | (1 << i)

static func person_index(view: Dictionary, id: String) -> int:
	_ensure_people(view)
	return _cached_idx.get(id, -1)

static func person_ids(view: Dictionary) -> Array:
	_ensure_people(view)
	return _cached_ids

static func empty_case() -> Dictionary:
	return {"id": "case-1", "version": 1, "cards": [], "positions": {}, "answers": {}, "reasons": {},
		"citations": {}, "conflict_scope": [], "challenges": {}, "reading_challenges": {}, "derived": [], "lines": [], "disputes": [], "faults": {}, "temporal_positions": [],
		"conclusion": {"type": "evil", "target": "constance", "at": "opening through day 3"}}

static func card_by_id(view: Dictionary, id: String) -> Dictionary:
	var cards_arr: Array = view.cards
	var sz: int = cards_arr.size()
	if not is_same(cards_arr, _cached_cards_ref) or sz < _cached_cards_size:
		_cached_cards_ref = cards_arr
		_cached_cards_size = sz
		_cached_card_idx.clear()
		for i in range(sz):
			var cid: String = str(cards_arr[i].get("id", ""))
			if not _cached_card_idx.has(cid):
				_cached_card_idx[cid] = i
	elif sz > _cached_cards_size:
		for i in range(_cached_cards_size, sz):
			var cid: String = str(cards_arr[i].get("id", ""))
			if not _cached_card_idx.has(cid):
				_cached_card_idx[cid] = i
		_cached_cards_size = sz
	if _cached_card_idx.has(id):
		var hit_i: int = int(_cached_card_idx[id])
		if hit_i >= 0 and hit_i < sz and cards_arr[hit_i].get("id", "") == id:
			return cards_arr[hit_i]
	for i in range(sz):
		var card: Dictionary = cards_arr[i]
		if card.get("id", "") == id:
			_cached_card_idx[id] = i
			return card
	return {}

static func _curse_active_at(view: Dictionary, at) -> bool:
	var chrono: Dictionary = view.get("chronology", {})
	if not chrono.has("curse"):
		return false
	var curse: Dictionary = chrono.curse
	if curse.is_empty():
		return false
	var time: int = TimeModel.tick(at) if at is Dictionary else int(chrono.get("epochs", {}).get(at, -1))
	return time >= int(curse.from) and time < int(curse.until)

static func _position_code(pos: String) -> int:
	match pos:
		"evil":
			return 1
		"demon":
			return 2
		"minion":
			return 3
		"marked":
			return 4
		"unmarked":
			return 5
		_:
			return 0

static func _secret_mod_code(mod_name: String) -> int:
	match mod_name:
		"delusional":
			return 0
		"marked":
			return 1
		# 2 and 3 were the Lovers and Sleepwalker 1.0; the burdens prototype reuses them
		# (WorldEntry.ModIllOmened and ModUnrequited in SolverContext.cs).
		"ill_omened":
			return 2
		"unrequited":
			return 3
		_:
			return -99

static func selected(view: Dictionary, case_data: Dictionary) -> Array:
	# Semantic identity is independent of wrapper id and presentation venue.
	var cards: Array = []
	var keys: Array = []
	for id in case_data.cards:
		var card = card_by_id(view, id)
		if not card.is_empty() and semantic_key(card) not in keys:
			if id in case_data.get("quoted_cards", []):
				card = card.duplicate(true)
				card["quoted"] = true
			cards.append(card)
			keys.append(semantic_key(card))
	return cards

static func semantic_key(card: Dictionary) -> String:
	if card.has("fact_id"):
		return card.fact_id
	var data: Dictionary = card.get("data", {}).duplicate(true)
	for key in ["pair", "group", "seen", "trio"]:
		if data.has(key):
			data[key].sort()
	return JSON.stringify([card.get("kind"), card.get("source"), card.get("role"), card.get("observed_at"), data, card.get("subject"), card.get("block")])

static func analyze(view: Dictionary, case_data: Dictionary, knowledge: Dictionary = {}, include_conflicts: bool = true) -> Dictionary:
	case_data = Graph.compile_case(view, case_data)
	var cards = selected(view, case_data)
	case_data = with_hanged_refuters(view, case_data, cards, true)
	var base = solve(view, cards, {}, {}, knowledge)
	var proposed_cards = TimeModel.hypothetical_cards(view, case_data, cards)
	var positions: Dictionary = case_data.positions.duplicate(true)
	var challenge_errors: Array = []
	for id in case_data.get("reading_challenges", {}):
		var mode: String = case_data.reading_challenges[id].get("mode", "")
		# One honest-mistake label (Nov 18): "impaired" is "misled"'s merged name.
		if mode == "impaired":
			mode = "misled"
		if mode in ["misled", "lying"]:
			var ch_card: Dictionary = card_by_id(view, id)
			# A Medium relay's challenge names whose word is doubted (Codex, #195): the
			# passing-on is the Medium's, so a lie there makes the Medium evil, not the dead.
			var source: String = str(ch_card.get("relay_source", "")) if ch_card.has("relay_source") and str(case_data.reading_challenges[id].get("attribution", "")) == "transmission" else str(ch_card.get("source", ""))
			var assumed: String = "good" if mode == "misled" else "evil"
			var allowed: Array = ["good", "marked"] if mode == "misled" else ["evil", "demon", "minion"]
			if positions.get(source, assumed) not in allowed:
				challenge_errors.append("The selected reader alignment conflicts with the %s explanation." % ("Lying" if mode == "lying" else preload("res://workshop/reading_challenges.gd").HONEST_LABEL))
			else:
				positions[source] = positions.get(source, assumed)
	for pcard in cards:
		if pcard.get("kind") == "report" and pcard.get("role", "") == "psychologist" and not case_data.get("reading_challenges", {}).has(pcard.id):
			var pdata: Dictionary = pcard.get("data", {}) if pcard.get("data") is Dictionary else {}
			if str(pdata.get("mode", "")) == "pair" and pdata.get("statements") is Array and pdata.statements.size() == 2:
				var pans: Dictionary = case_data.get("answers", {}).get(pcard.id, {})
				var fslot: String = str(pans.get("false_slot", ""))
				var fwhy: String = str(pans.get("false_reason", ""))
				if fslot in ["0", "1"] and fwhy in ["misled", "lying"]:
					var st_sel: Dictionary = pdata.statements[int(fslot)]
					var t_src: String = str(st_sel.get("source", ""))
					if t_src != "":
						var p_assumed: String = "good" if fwhy == "misled" else "evil"
						var p_allowed: Array = ["good", "marked"] if fwhy == "misled" else ["evil", "demon", "minion"]
						if positions.get(t_src, p_assumed) not in p_allowed:
							challenge_errors.append("The selected speaker alignment conflicts with the Psychologist %s explanation." % fwhy.capitalize())
						else:
							positions[t_src] = positions.get(t_src, p_assumed)
	var same_as_base: bool = proposed_cards == cards and positions.is_empty() and case_data.answers.is_empty() and case_data.get("temporal_positions", []).is_empty() and (case_data.conclusion.at == "" or case_data.conclusion.at == view.get("alignment_epoch", ""))
	var proposed = base if same_as_base else solve(view, proposed_cards, positions, case_data.answers, knowledge, case_data.conclusion.at, case_data.get("temporal_positions", []))
	var errors = validate_answers(view, case_data) + case_data.get("graph_errors", [])
	errors.append_array(challenge_errors)
	var conclusion: Dictionary = case_data.conclusion
	if conclusion.type in ["evil", "good", "marked"] and not proposed.worlds.is_empty() and not proposed.worlds.any(func(w): return holds(view, w, conclusion)):
		errors.append("The conclusion contradicts every world allowed by these premises and choices.")
	var n = 0
	var alternative = {}
	for world in base.worlds:
		if holds(view, world, conclusion):
			n += 1
		elif alternative.is_empty():
			alternative = describe_world(view, world, conclusion.at)
	var status = "incomplete"
	if not errors.is_empty() or proposed.worlds.is_empty() or not proposed.movement_ok:
		status = "conflicting"
	elif proposed.worlds.size() == 1:
		status = "coherent"
	var entailment = "possible"
	if base.worlds.is_empty() or not base.movement_ok:
		entailment = "conflicting"
	elif n == base.worlds.size():
		entailment = "forced"
	elif n == 0:
		entailment = "unsupported"
	var conflicts: Array = []
	if include_conflicts and (base.worlds.is_empty() or not base.movement_ok):
		conflicts = minimal_conflicts(view, cards, knowledge)
	return {"status": status, "entailment": entailment, "compatible": base.worlds.size(), "supporting": n, "hypothetically_released": cards.filter(func(c): return c not in proposed_cards).map(func(c): return c.id),
		"proposed": proposed.worlds.size(), "alternative": alternative, "errors": errors,
		"movement": proposed.movement, "movement_ok": proposed.movement_ok,
		"assumptions": assumption_labels(view, cards), "unresolved": unresolved(view, proposed.worlds), "conflicts": conflicts}

static func minimal_conflicts(view: Dictionary, cards: Array, knowledge: Dictionary = {}) -> Array:
	var inputs = [_query_view(view), cards, _query_knowledge(knowledge)]
	var key = hash(inputs)
	if reuse_solves and conflict_cache.has(key) and conflict_cache[key].inputs == inputs:
		return conflict_cache[key].result
	# Shrink one conflict, then explore excluding each member to discover other cores.
	# This avoids enumerating every unrelated subset for a simple alibi conflict.
	var has_th: bool = cards.any(func(c): return c.kind == "town_hall")
	var conflict_kinds: Array = ["report", "claim", "town_hall", "sighting", "alibi", "totem"] if has_th else ["report", "sighting", "alibi", "totem"]
	cards = cards.filter(func(c): return c.kind in conflict_kinds)
	var result: Array = []
	_find_conflicts(view, cards, knowledge, result, {})
	if reuse_solves:
		if conflict_cache.size() >= 128:
			conflict_cache.erase(conflict_cache.keys()[0])
		conflict_cache[key] = {"inputs": inputs.duplicate(true), "result": result}
	return result

static func _find_conflicts(view: Dictionary, cards: Array, knowledge: Dictionary, result: Array, visited: Dictionary) -> void:
	var ids: Array = cards.map(func(c): return c.id)
	var key = str(ids)
	if visited.has(key):
		return
	visited[key] = true
	var solved = solve(view, cards, {}, {}, knowledge)
	if not solved.worlds.is_empty() and solved.movement_ok:
		return
	var core = cards.duplicate()
	for card in cards:
		var trial = core.filter(func(c): return c.id != card.id)
		var tested = solve(view, trial, {}, {}, knowledge)
		if tested.worlds.is_empty() or not tested.movement_ok:
			core = trial
	var conflict: Array = core.map(func(c): return c.id)
	if not result.has(conflict):
		result.append(conflict)
	for card in core:
		_find_conflicts(view, cards.filter(func(c): return c.id != card.id), knowledge, result, visited)

static func solve(view: Dictionary, cards: Array, positions: Dictionary = {}, answers: Dictionary = {}, knowledge: Dictionary = {}, epoch: String = "", temporal_positions: Array = []) -> Dictionary:
	var span = Profiler.open("constraint_solve")
	# Bounded search, per-person theories and diagnostic explanations repeatedly ask
	# exactly the same question. Cache complete public inputs, including chronology
	# and private knowledge; never a partial key that could reuse an older night.
	var inputs = [_query_view(view), cards, positions, answers, _query_knowledge(knowledge), epoch, temporal_positions]
	var key = hash(inputs)
	if reuse_solves and solve_cache.has(key) and solve_cache[key].inputs == inputs:
		Profiler.count("solve_cache_hit")
		var cached: Dictionary = solve_cache[key].result
		Profiler.close(span)
		return cached
	var st: int = SolverBackend.begin_stage("world_domain") if SolverBackend.profiling_enabled else -1
	var result = _solve(view, cards, positions, answers, knowledge, epoch, temporal_positions)
	if st >= 0:
		SolverBackend.end_stage(st)
	if reuse_solves:
		if solve_cache.size() >= 1024:
			solve_cache.erase(solve_cache.keys()[0])
		solve_cache[key] = {"inputs": inputs.duplicate(true), "result": result}
	Profiler.close(span)
	return result

## The explicit cards argument already contains the selected receipts. Unselected
## library cards and attention bookkeeping are not inputs to _solve, roles or routes;
## retaining them in keys prevented identical scoped/union questions from sharing.
static func _query_view(view: Dictionary) -> Dictionary:
	var result = view.duplicate()
	result.erase("cards")
	return result

static func _query_knowledge(knowledge: Dictionary) -> Dictionary:
	var result = knowledge.duplicate()
	result.erase("own_reports")
	result.erase("attention_reports")
	return result

## Every legal world for this view (cached). Shared by the solve and by CaseEval.
static func universe(view: Dictionary) -> Array:
	return universes[_universe_key(view)] if universes.has(_universe_key(view)) else _build_universe(view)

static func _universe_key(view: Dictionary) -> String:
	return str([person_ids(view), view.evil_count, view.get("chronology", {}), view.get("world_options", {}), not_demon(view)])

## Who can't be the Demon, because they're dead and the case goes on (Michael, Dec 27: "teach the town that the demon must be
## alive"; docs/roles/general_rules.md; playtest 54667). A town's Demon is whoever holds it now, so this is true with a Scion on the
## script too: whoever took over is alive, and the one hanged may still have been it then. Only a live case's views carry
## "demon_lives", and not once good has won.
static func not_demon(view: Dictionary) -> Array:
	if not view.get("world_options", {}).get("demon_lives", false):
		return []
	var died: Dictionary = view.get("timeline", {}).get("death_ticks", {})
	return person_ids(view).filter(func(p): return died.has(p))

## `view` as it was dealt: anyone may be the Demon, dead or not (Connections.begin's starting chances).
static func as_dealt(view: Dictionary) -> Dictionary:
	if not_demon(view).is_empty():
		return view
	var out: Dictionary = view.duplicate(false)
	out["world_options"] = view.world_options.duplicate()
	out.world_options.erase("demon_lives")
	return out

static func _build_universe(view: Dictionary) -> Array:
	var ids: Array = person_ids(view)
	var key = _universe_key(view)
	if universes.size() >= 16:
		universes.clear()
	var all_worlds: Array = []
	if Domain.live(view):
		all_worlds = Domain.worlds(view)
		if view.get("chronology", {}).has("curse"):
			var expanded: Array = []
			for world in all_worlds:
				for candidate in TimeModel.expand(view, world):
					candidate["__i"] = expanded.size()
					expanded.append(candidate)
			all_worlds = expanded
	else:
		for evil in range(1 << ids.size()):
			if popcount(evil) == view.evil_count:
				for marked in range(ids.size()):
					if not evil & (1 << marked):
						all_worlds.append_array(TimeModel.expand(view, {"evil": evil, "marked": marked}))
	var dead: Array = not_demon(view).map(func(p): return ids.find(p))
	if not dead.is_empty() and not all_worlds.is_empty() and all_worlds[0].has("demon"):
		var left: Array = []
		for world in all_worlds:
			if int(world.demon) in dead:
				continue
			var kept: Dictionary = world.duplicate()  # Domain's own towns are cached, and numbered by their place
			kept["__i"] = left.size()
			left.append(kept)
		all_worlds = left
	universes[key] = all_worlds
	return all_worlds

## For one report (or curse event) card: a byte per universe world, 1 where the card's
## content holds as a healthy reading from a good source (cached by exact inputs).
## marked: answered "registered because Marked" (Dowser and Surveyor answers only).
## content_only: 1 where the content holds, whoever the source is and whatever their
## health (premises step 3's graded challenges weigh the source separately).
## Whether `role` is on this case's script (when the view carries the script's lists;
## unknown scripts in bare test fixtures allow any known role in C.ROLES).
static func role_on_script(view: Dictionary, role: String) -> bool:
	if role == "" or not C.ROLES.has(role):
		return false
	var align: String = str(C.ROLES[role].get("align", ""))
	if align == "good":
		var town: Array = view.get("script_town", [])
		return town.is_empty() or (role in town)
	if C.is_demon(role):
		var demons: Array = view.get("script_demons", [])
		return demons.is_empty() or (role in demons)
	var minions: Array = view.get("script_minions", [])
	return minions.is_empty() or (role in minions)


static func _scion_on_script(view: Dictionary) -> bool:
	var minions: Array = view.get("script_minions", [])
	return minions.is_empty() or ("scion" in minions)


## A Coroner's card that could be what it says: its early word, or a reading the morning after its person died, of roles on the script.
static func _coroner_fits(view: Dictionary, data: Dictionary, day: int) -> bool:
	if bool(data.get("assigned", false)):
		return not data.has("align") and not data.has("roles")
	return CoronerList.reads(data) and data.get("roles", []).all(func(r): return role_on_script(view, str(r))) \
		and (not view.has("timeline") or History.died_before_morning(view, str(data.target), day))


static func _pack_role_target_code(t_idx: int, role: String, marked_reg: bool, scion_ok: bool) -> int:
	var align_cls: int = 2 if C.is_demon(role) else (1 if C.is_minion(role) else 0)
	return (t_idx & 31) | (align_cls << 5) | ((1 << 7) if marked_reg else 0) | ((1 << 8) if (scion_ok and align_cls == 2) else 0)


static func report_table(view: Dictionary, card: Dictionary, positive: Array = [], positive_blocks: Array = [], marked: Array = [], content_only: bool = false) -> PackedByteArray:
	if card.has("lies"):
		return lie_table(view, card)
	if not SolverBackend.profiling_enabled:
		return _report_table_dispatch(view, card, positive, positive_blocks, marked, content_only)
	var st: int = SolverBackend.begin_stage("world_domain")
	var out: PackedByteArray = _report_table_dispatch(view, card, positive, positive_blocks, marked, content_only)
	SolverBackend.end_stage(st)
	return out

## The gifts whose content is settled by who's evil, who's the Demon and the town's burden, so a world shows it false
## as surely as true. The rest only ever COULD hold ("one of them is the Clerk" fits any world where either is good):
## where they don't fit, they're false, but where they fit they may be false too, and taking a lie there to mean
## "it doesn't fit" would make both of the Clerk's people evil.
const LIE_SHOWS = ["surveyor", "dowser", "diviner", "seer", "rumormonger", "magistrate", "chronicler", "martyr"]
static func lie_shows(reading: Dictionary) -> bool:
	var role: String = str(reading.get("role", ""))
	# A Gainsayer who named a Minion may have lied only of that, and no world says which Minions were dealt: put on its other facts, the
	# lie would make the person it cleared the Demon (Lantern on #1551).
	if role == "gainsayer":
		return str(reading.get("data", {}).get("minion", "")) == ""
	return role in LIE_SHOWS or is_minion_group(role) or (role == "confessor" and bool(reading.get("data", {}).get("good", false)))

## Where a reading is so as a matter of fact. reading_holds_table asks whether an honest gift could have read it, and a gift may
## take a Marked soul for evil: "two evil among them" fits one evil and one Marked, and is false all the same (Codex on #1551).
## So a world with a Marked soul in the reading takes the answer of the same world with the mark elsewhere. Readings about the
## burden itself keep theirs.
static func _truly_holds(view: Dictionary, reading: Dictionary) -> PackedByteArray:
	var holds: PackedByteArray = reading_holds_table(view, reading)
	if str(reading.get("role", "")) in ["seer", "rumormonger", "gainsayer", "chronicler"]:
		return holds
	var data: Dictionary = reading.get("data", {})
	var named: int = int(_cached_block_masks.get(str(data.get("block", "")), 0)) if not data.has("group") else 0
	var text: String = JSON.stringify(data)
	for p in view.people:
		if text.contains("\"%s\"" % p.id):
			named |= 1 << person_index(view, p.id)
	var worlds: Array = universe(view)
	var key := func(w: Dictionary) -> Dictionary:
		var k: Dictionary = w.duplicate()
		for field in ["marked", "modifier", "holders", "__key", "__i"]:
			k.erase(field)
		return k
	var plain: Dictionary = {}
	var fooled: Array = []
	for i in range(worlds.size()):
		var m: int = int(worlds[i].get("marked", -1))
		if m >= 0 and named & (1 << m):
			fooled.append(i)
		else:
			plain[key.call(worlds[i])] = holds[i]
	var out: PackedByteArray = holds.duplicate()
	for i in fooled:
		out[i] = plain.get(key.call(worlds[i]), holds[i])
	return out

## The player's word that a teller lied (`lies`: the readings called lies; `liar`: who told them): holds where the
## teller was evil when they told them AND none of them is so (Michael, Dec 27: a lie call means both). Readings that
## can't all be false leave only the first half.
static func lie_table(view: Dictionary, card: Dictionary) -> PackedByteArray:
	var liar: String = str(card.get("liar", ""))
	var input = [_universe_key(view), view.people, view.get("timeline", {}), view.get("live_activity", false), "lie", card.lies, liar]
	var key = hash(input)
	if question_cache.has(key) and question_cache[key].input == input:
		return question_cache[key].table
	var worlds: Array = universe(view)
	var evil := PackedByteArray()
	evil.resize(worlds.size())
	evil.fill(1)
	var out: PackedByteArray = evil.duplicate()
	for reading in card.lies:
		var holds: PackedByteArray = _truly_holds(view, reading) if lie_shows(reading) else PackedByteArray()
		for i in range(worlds.size()):
			if evil[i] != 0 and not TimeModel.evil_at(view, worlds[i], liar, reading.lied_at):
				evil[i] = 0
			if evil[i] == 0 or (not holds.is_empty() and holds[i] != 0):
				out[i] = 0
	if out.count(1) == 0:
		out = evil
	if question_cache.size() >= 128:
		question_cache.clear()
	question_cache[key] = {"input": input.duplicate(true), "table": out}
	return out

static func _report_table_dispatch(view: Dictionary, card: Dictionary, positive: Array, positive_blocks: Array, marked: Array, content_only: bool = false) -> PackedByteArray:
	var universe_key = _universe_key(view)
	var u_worlds: Array = universe(view)
	positive = positive.duplicate()
	positive.sort()
	positive_blocks = positive_blocks.duplicate()
	positive_blocks.sort()
	marked = marked.duplicate()
	marked.sort()
	# Homes affect Surveyor blocks; kind/event distinguish public process cards.
	# Hashes accelerate lookup, but exact snapshots guard collisions and edits.
	var inputs = [universe_key, view.people, view.get("timeline", {}), card.kind, card.get("event", ""), card.get("source", ""),
		card.get("role", ""), card.get("observed_at", {}), card.get("data", {}), positive, positive_blocks, card.get("duty_only", false)]
	if not marked.is_empty():
		inputs.append(marked)
	if card.get("testimony_only", false):
		inputs.append([true, card.get("reported_at")])
	if content_only:
		inputs.append("content_only")
	if str(card.get("role", "")) == "confessor" and bool(card.get("data", {}).get("forgot", false)):
		# Who could have met the Confessor reads the listener's haunt knowledge (Codex on #614).
		inputs.append(confessor_meet_mask(view, card))
	if str(card.get("role", "")) in ["clerk", "archivist", "gravedigger", "coroner", "registrar"] or MediumTold.gift(card) != "":
		inputs.append([view.get("script_town", []), view.get("script_minions", []), view.get("script_demons", [])])
	var passed: PackedInt32Array = Roles.passed_masks(view, card) if not content_only else PackedInt32Array([0, 0])
	var relay: PackedInt32Array = Roles.relay_masks(view, card) if not content_only else PackedInt32Array([0, 0])
	if passed[0] != 0 or relay[0] != 0:
		inputs.append(["passed", passed, relay])
	var key = hash(inputs)
	if not report_matches.has(key) or report_matches[key].inputs != inputs:
		if report_matches.size() > 512:
			report_matches.clear()
		var accepted: PackedByteArray = _report_table_cs(view, universe_key, u_worlds, card, positive, positive_blocks, marked, content_only)
		if passed[0] != 0 or relay[0] != 0:
			# Holds only where its reader could have given it, as for an evil reader: heard only second-hand,
			# it's made up where everyone who passed it on is evil, whatever it says (Codex on #1376), or its Medium is.
			accepted = accepted.duplicate()
			for i in range(mini(accepted.size(), u_worlds.size())):
				if Roles.passers_evil(u_worlds[i], passed) or Roles.passers_evil(u_worlds[i], relay):
					accepted[i] = 0
		report_matches[key] = {"inputs": inputs.duplicate(true), "accepted": accepted}
	return report_matches[key].accepted

static func _report_table_cs(view: Dictionary, universe_key: String, u_worlds: Array, card: Dictionary, positive: Array, positive_blocks: Array, marked: Array, content_only: bool = false) -> PackedByteArray:
	_ensure_people(view)
	var u_handle: int = SolverBackend.get_universe_handle(universe_key, u_worlds)
	var t0: int = Time.get_ticks_usec() if SolverBackend.profiling_enabled else 0
	var fallback: PackedInt64Array = SolverBackend.pack_worlds(u_worlds) if u_handle < 0 else PackedInt64Array()
	var n_people: int = _cached_ids.size()
	var is_live: bool = Domain.live(view)
	var c_kind: String = str(card.get("kind", ""))
	var kind_code: int = 1 if c_kind == "report" else (2 if (c_kind == "event" and card.get("event", "") == "curse") else 0)
	var testimony_only: bool = bool(card.get("testimony_only", false))
	var src_str: String = str(card.get("source", ""))
	var src_idx: int = person_index(view, src_str)
	var obs_at = card.get("observed_at", {})
	var gift_and_alive_ok: bool = true
	if kind_code == 1 and is_live and not testimony_only:
		gift_and_alive_ok = Domain._gift_time_gd(card) and History.observer_alive(view, src_str, History.learned_at(card))
	var role_str: String = str(card.get("role", ""))
	var conv_stmt: bool = _curse_active_at(view, TimeModel.statement_time(card)) if testimony_only else false
	var conv_obs: bool = _curse_active_at(view, {"day": int(obs_at.get("day", -1)), "phase": "afternoon"}) if role_str == "magistrate" else _curse_active_at(view, obs_at)

	var has_ans_pos: bool = not positive.is_empty()
	var ans_pos_mask: int = 0
	var ans_pos_unknown: bool = false
	for id in positive:
		var pi: int = person_index(view, str(id))
		if pi < 0:
			ans_pos_unknown = true
		else:
			ans_pos_mask |= (1 << pi)

	var req_marked := PackedInt32Array()
	req_marked.resize(marked.size())
	for mi in range(marked.size()):
		req_marked[mi] = person_index(view, str(marked[mi]))

	var chosen_block_masks := PackedInt32Array()
	var chosen_blocks_invalid: bool = false
	for blk in positive_blocks:
		if not _cached_block_masks.has(blk):
			chosen_blocks_invalid = true
		else:
			chosen_block_masks.append(int(_cached_block_masks[blk]))

	var all_block_masks := PackedInt32Array()
	var bm_vals: Array = _cached_block_masks.values()
	all_block_masks.resize(bm_vals.size())
	for bi in range(bm_vals.size()):
		all_block_masks[bi] = int(bm_vals[bi])

	var rdef = C.role_def(role_str)
	var data: Dictionary = card.get("data", {}) if card.get("data", {}) is Dictionary else {}
	var content_mode: int = 0
	var pair_or_group_mask: int = 0
	var target_or_secret: int = 0

	if kind_code == 1:
		var pre_fail: bool = false
		if role_str == "gravedigger":
			var gd_r: String = str(data.get("role", ""))
			if not role_on_script(view, gd_r):
				pre_fail = true
			elif view.has("timeline"):
				var gd_n: int = int(card.night) if int(card.get("night", -1)) >= 0 else int(obs_at.get("day", -1))
				if not History.executed(view, str(data.get("executed", "")), gd_n):
					pre_fail = true
		if not pre_fail and role_str == "clerk":
			var cl_r: String = str(data.get("role", ""))
			if not role_on_script(view, cl_r) or str(C.ROLES.get(cl_r, {}).get("align", "")) != "good" or cl_r == "clerk":
				pre_fail = true
		if not pre_fail and role_str == "archivist":
			var ar_r: String = str(data.get("role", ""))
			if not role_on_script(view, ar_r) or not C.is_minion(ar_r):
				pre_fail = true
		if not pre_fail and role_str == "coroner":
			var ex_t_idx: int = person_index(view, str(data.get("target", "")))
			if ex_t_idx < 0 or (not testimony_only and src_idx >= 0 and ex_t_idx == src_idx):
				pre_fail = true
			elif not _coroner_fits(view, data, int(obs_at.get("day", -1))):
				pre_fail = true
		if not pre_fail and role_str == "registrar":
			var rg_roles = data.get("roles")
			if not Roles._registrar_roles_ok(rg_roles) or not rg_roles.all(func(r): return role_on_script(view, str(r))):
				pre_fail = true
			elif data.has("target") or data.has("yes"):
				var rg_t_idx: int = person_index(view, str(data.get("target", "")))
				if not (data.has("target") and data.get("yes") is bool) or rg_t_idx < 0 or (not testimony_only and src_idx >= 0 and rg_t_idx == src_idx):
					pre_fail = true
		if not pre_fail and role_str == "magistrate":
			if not _magistrate_nomination_ok(view, card, not testimony_only):
				pre_fail = true
		if not pre_fail and role_str == "warden":
			var obs_day: int = int(obs_at.get("day", -1))
			var w_tgt: String = str(data.get("target", ""))
			if Activity.guard_nights(view).landed.has("%d:%s" % [obs_day, w_tgt]):
				pre_fail = true
				content_mode = 1  # the Demon reached the guarded door that night: never a healthy reading
			elif bool(data.get("saved", false)):
				content_mode = 2
				target_or_secret = person_index(view, w_tgt)
			else:
				content_mode = 0
		elif pre_fail:
			content_mode = 1
		else:
			var handled: bool = false
			if is_live:
				if role_str == "medium" and MediumTold.told(card):
					# What the dead person was (medium_told.gd): of one gift, and so good; or holding the Burden.
					handled = true
					var told_i: int = person_index(view, str(data.dead))
					if told_i < 0 or (MediumTold.gift(card) != "" and not role_on_script(view, MediumTold.gift(card))):
						content_mode = 1
					elif MediumTold.gift(card) != "":
						content_mode = 14
						target_or_secret = _pack_role_target_code(told_i, MediumTold.gift(card), false, false)
					else:
						content_mode = 3
						pair_or_group_mask = 1 << told_i
						target_or_secret = _secret_mod_code(MediumTold.burden(card))
				elif role_str == "medium" and bool(card.get("duty_only", false)):
					var dblock: String = str(data.get("block", ""))
					var m_night: int = int(card.get("night", -1))
					var has_corpse: bool = view.people.any(func(p): return p.home == dblock and not History.alive_at_night(view, p.id, m_night))
					content_mode = 0 if has_corpse else 1
					handled = true
				elif rdef != null and rdef.shape == "NIGHT_SPOT":
					# The Night Watch only ever learns of someone alive that night, seen there or not. Its account of the round
					# alone names nobody.
					if not card.get("duty_only", false) and not History.alive_at_night(view, str(data.get("who", "")), int(card.get("night", -1))):
						content_mode = 1
						handled = true
				elif role_str == "rumormonger":
					content_mode = 3
					for pid in data.get("pair", []):
						var p_i: int = person_index(view, str(pid))
						if p_i >= 0:
							pair_or_group_mask |= (1 << p_i)
					target_or_secret = _secret_mod_code(str(data.get("secret", "")))
					handled = true
			if not handled:
				if role_str == "gainsayer":
					# The person isn't the Demon and the world's burden isn't the one named (SolverKernel.ContentGainsayer).
					content_mode = 17
					var gs_p: int = person_index(view, str(data.get("person", ""))) if str(data.get("person", "")) != "" else 31
					var gs_s: int = _secret_mod_code(str(data.get("secret", ""))) if str(data.get("secret", "")) != "" else -1
					gs_s = maxi(gs_s, -1)  # an unknown burden names nothing the worlds hold
					if gs_p < 0:
						content_mode = 1
					else:
						target_or_secret = gs_p | ((gs_s + 1) << 5) | (augur_later_hanged_mask(view, int(obs_at.get("day", -1)) + 1) << 8)
				elif role_str == "rumormonger":
					content_mode = 4
					for pid in data.get("pair", []):
						var p_i: int = person_index(view, str(pid))
						if p_i >= 0:
							pair_or_group_mask |= (1 << p_i)
				elif role_str == "chronicler":
					var trio_arr = data.get("trio", [])
					var trio_m: int = 0
					var trio_ok: bool = trio_arr is Array and trio_arr.size() == 3
					if trio_ok:
						for pid in trio_arr:
							var p_i: int = person_index(view, str(pid))
							if p_i < 0 or (trio_m & (1 << p_i)) != 0:
								trio_ok = false
							else:
								trio_m |= (1 << p_i)
					if not trio_ok or (not testimony_only and src_idx >= 0 and (trio_m & (1 << src_idx)) != 0):
						content_mode = 1
					else:
						content_mode = 8
						pair_or_group_mask = trio_m
						target_or_secret = Roles.risen_since(view, _cached_ids, 0)  # it's about the start of the case
				elif role_str == "augur":
					content_mode = 9
					target_or_secret = maxi(0, AUGUR_LEVELS.find(str(data.get("level", ""))))
					# Who a Scion's rise could make the Demon of the reading's day: the souls
					# hanged after it (augur_world_outcome_prob's branch). An evil one of them may
					# explain a Hot too (Codex on #609).
					pair_or_group_mask = augur_later_hanged_mask(view, int(obs_at.get("day", -1)))
				elif role_str == "monitor":
					var m_blk: String = str(data.get("block", ""))
					if not _cached_block_masks.has(m_blk) or (not testimony_only and src_idx >= 0 and (int(_cached_block_masks[m_blk]) & (1 << src_idx)) == 0):
						content_mode = 1
					else:
						content_mode = 10
						var m_cls: int = 0
						if data.has("role"):
							var m_role: String = str(data.get("role", ""))
							m_cls = 1 if C.is_minion(m_role) else (2 if C.is_demon(m_role) else 3)
						target_or_secret = (1 if bool(data.get("walked", false)) else 0) | (m_cls << 1)
				elif role_str == "confessor":
					if bool(data.get("forgot", false)):
						content_mode = 11
						# The Confessor rework: where the confession was heard narrows who gave it
						# (bit 0 of target_or_secret: the place is known; the mask: who could meet there).
						var cf_meet: int = confessor_meet_mask(view, card)
						if cf_meet >= 0:
							target_or_secret = 1
							pair_or_group_mask = cf_meet
					elif bool(data.get("good", false)):
						var c_t: int = person_index(view, str(data.get("target", "")))
						if c_t < 0 or (not testimony_only and src_idx >= 0 and c_t == src_idx):
							content_mode = 1
						else:
							content_mode = 2  # as a Warden save: the target is not evil
							target_or_secret = c_t
					else:
						content_mode = 1
				elif role_str == "magistrate":
					var a_i: int = person_index(view, str(data.get("nominator", "")))
					var b_i: int = person_index(view, str(data.get("nominee", "")))
					content_mode = 7
					pair_or_group_mask = ((1 << a_i) if a_i >= 0 else 0) | ((1 << b_i) if b_i >= 0 else 0)
					target_or_secret = 1 if bool(data.get("same", false)) else 0
				elif role_str == "clerk":
					for pid in data.get("pair", []):
						var p_i: int = person_index(view, str(pid))
						if p_i >= 0:
							pair_or_group_mask |= (1 << p_i)
					content_mode = 12 if pair_or_group_mask != 0 else 1
				elif role_str == "archivist":
					for pid in data.get("pair", []):
						var p_i: int = person_index(view, str(pid))
						if p_i >= 0:
							pair_or_group_mask |= (1 << p_i)
					content_mode = 13 if pair_or_group_mask != 0 else 1
					target_or_secret = _scion_found_since(view, card)
				elif role_str == "gravedigger":
					var gd_id: String = str(data.get("executed", ""))
					var gd_ti: int = person_index(view, gd_id)
					if gd_ti < 0:
						content_mode = 1
					else:
						content_mode = 14
						target_or_secret = _pack_role_target_code(gd_ti, str(data.get("role", "")), true, false)
						pair_or_group_mask = Roles._scion_exec_alive_demon_mask(view, person_ids(view), gd_id) if _scion_on_script(view) else 0
				elif role_str == "coroner":
					# Their side; what the list says of who holds what is the role check's.
					if CoronerList.reads(data) and data.has("align"):
						content_mode = 14
						target_or_secret = person_index(view, str(data.target)) | (3 << 5) | (1 << 7) | (0 if str(data.align) == "evil" else 1 << 8)
					else:
						content_mode = 0
				elif role_str == "registrar":
					if data.has("target") and bool(data.get("yes", false)):
						var rg_ti2: int = person_index(view, str(data.get("target", "")))
						var rg_has_min2: bool = data.get("roles", []).any(func(r): return C.is_minion(str(r)))
						content_mode = 15 if rg_has_min2 else 2
						target_or_secret = rg_ti2
						if rg_has_min2:
							pair_or_group_mask = _register_hanged(view, card)
					else:
						content_mode = 0
				else:
					var is_site_group: bool = rdef != null and rdef.shape == "ROLE_AT_SITE" and rdef.site_mode == "group_count" and rdef.site_group_key == "group"
					var is_surveyor: bool = rdef != null and rdef.shape == "GROUP_COUNT" and rdef.count_mode == "blocks"
					if is_minion_group(role_str):
						content_mode = 16
						for pid in data.get(rdef.site_group_key, []):
							var g_i: int = person_index(view, str(pid))
							if g_i >= 0:
								pair_or_group_mask |= (1 << g_i)
						target_or_secret = (1 if bool(data.get("yes", false)) else 0) | (augur_later_hanged_mask(view, int(obs_at.get("day", -1))) << 1)
					elif is_site_group:
						content_mode = 5
						for pid in data.get(rdef.site_group_key, []):
							var p_i: int = person_index(view, str(pid))
							if p_i >= 0:
								pair_or_group_mask |= (1 << p_i)
						target_or_secret = int(data.get("count", 0))
					elif is_surveyor and data.has("block") and data.has("same"):
						var blk_s: String = str(data.get("block", ""))
						var b_mask_s: int = int(_cached_block_masks.get(blk_s, 0))
						if not _cached_block_masks.has(blk_s) or popcount(b_mask_s) < 2 or (not testimony_only and src_idx >= 0 and (b_mask_s & (1 << src_idx)) != 0):
							content_mode = 1
						else:
							content_mode = 7
							pair_or_group_mask = b_mask_s
							target_or_secret = 1 if bool(data.get("same", false)) else 0
					elif is_surveyor:
						content_mode = 6
						target_or_secret = int(data.get("count", 0))
					else:
						content_mode = 0
					if role_str not in CONTENT_ROLES and not testimony_only:
						content_mode = 0

	var pre_testim_fail: bool = false
	var testim_shape: int = 0
	var marked_reg: bool = false
	var testim_mask: int = 0
	var testim_secret_code: int = -99

	if testimony_only and kind_code == 1:
		if content_mode == 1:
			pre_testim_fail = true
		if role_str == "gravedigger" and view.has("timeline"):
			var gd_nt: int = int(card.night) if int(card.get("night", -1)) >= 0 else int(obs_at.get("day", -1))
			if not History.executed(view, str(data.get("executed", "")), gd_nt):
				pre_testim_fail = true
		var pair_t: int = 0
		for pid in data.get("pair", []):
			var p_i: int = person_index(view, str(pid))
			if p_i >= 0:
				pair_t |= (1 << p_i)
		if rdef != null and rdef.shape == "ROLE_IN_GROUP":
			if rdef.role_group_key == "pair":
				testim_mask = pair_t
			else:
				var g_i: int = person_index(view, str(data.get(rdef.role_group_key, "")))
				testim_mask = (1 << g_i) if g_i >= 0 else 0
			match rdef.role_target_pool:
				"good":
					testim_shape = 1
				"minion":
					testim_shape = 2
					marked_reg = bool(rdef.marked_registers)
				_:
					var named_align: String = str(C.ROLES.get(str(data.get("role", "")), {}).get("align", ""))
					testim_shape = 3 if named_align == "evil" else 4
					marked_reg = bool(rdef.marked_registers)
		elif rdef != null and rdef.shape == "PING":
			testim_mask = pair_t
			testim_shape = 5 if bool(data.get("yes", false)) else 6
		elif rdef != null and rdef.shape == "SECRET_PAIR":
			testim_mask = pair_t
			testim_secret_code = _secret_mod_code(str(data.get("secret", "")))
			testim_shape = 7
		elif role_str == "coroner":
			var ex_ti: int = person_index(view, str(data.get("target", "")))
			if ex_ti < 0:
				pre_testim_fail = true
			elif CoronerList.reads(data) and data.has("align"):
				testim_mask = 1 << ex_ti
				testim_shape = 3 if str(data.align) == "evil" else 4
				marked_reg = true
			else:
				testim_shape = 0
		elif role_str == "registrar":
			if data.has("target"):
				var rg_ti: int = person_index(view, str(data.get("target", "")))
				if rg_ti < 0:
					pre_testim_fail = true
				elif bool(data.get("yes", false)):
					testim_mask = 1 << rg_ti
					var rg_has_min: bool = data.get("roles", []).any(func(r): return C.is_minion(str(r)))
					testim_shape = 6 if rg_has_min else 4
				else:
					testim_shape = 0
			else:
				testim_shape = 0
		else:
			testim_shape = 0

	var spec := PackedInt32Array([
		kind_code,
		1 if testimony_only else 0,
		src_idx,
		1 if gift_and_alive_ok else 0,
		1 if conv_stmt else 0,
		1 if conv_obs else 0,
		content_mode,
		pair_or_group_mask,
		target_or_secret,
		1 if has_ans_pos else 0,
		ans_pos_mask,
		1 if ans_pos_unknown else 0,
		1 if chosen_blocks_invalid else 0,
		1 if pre_testim_fail else 0,
		testim_shape,
		1 if marked_reg else 0,
		testim_mask,
		testim_secret_code,
		1 if content_only else 0,
	])
	var pack_u: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
	SolverBackend.record_boundary_call("Solver.report_table", pack_u)
	return SolverBackend._bridge().SolverReportTable(u_handle, fallback, n_people, is_live, spec, req_marked, chosen_block_masks, all_block_masks)

## A world's key without the demon's identity. Report contents and source validity
## never read it, so worlds differing only there share one answer. -1: no key.
static func content_sig(view: Dictionary, world: Dictionary) -> int:
	if world.has("converted"):
		return int(world.get("__i", -1)) # Source validity now depends on the turnee.
	if not world.has("__key"):
		return -1
	if world.has("demon"):
		return int(world.__key) / (view.people.size() + 1)
	return int(world.__key)

## Roles whose report content can fail in a world (the rest only need a valid source).
const CONTENT_ROLES = ["gainsayer", "surveyor", "diviner", "dowser", "rumormonger", "nightwatch", "warden", "medium", "gravedigger", "chronicler", "augur", "magistrate", "coroner", "registrar", "monitor", "confessor"]

static var _bits: Dictionary = {}

## Per universe: each world's evil bits and Delusional holders' bits, and whether any
## world has a conversion history (fixture curse worlds).
static func world_bits(view: Dictionary) -> Dictionary:
	var key = _universe_key(view)
	if _bits.has(key):
		return _bits[key]
	if _bits.size() > 16:
		_bits.clear()
	var st: int = SolverBackend.begin_stage("world_domain") if SolverBackend.profiling_enabled else -1
	var u_worlds: Array = universe(view)
	var out: Dictionary = _world_bits_cs(key, u_worlds)
	if st >= 0:
		SolverBackend.end_stage(st)
	_bits[key] = out
	return out

static func _world_bits_cs(u_key: String, u_worlds: Array) -> Dictionary:
	var u_handle: int = SolverBackend.get_universe_handle(u_key, u_worlds)
	var t0: int = Time.get_ticks_usec() if SolverBackend.profiling_enabled else 0
	var fallback: PackedInt64Array = SolverBackend.pack_worlds(u_worlds) if u_handle < 0 else PackedInt64Array()
	var pack_u: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
	SolverBackend.record_boundary_call("Solver.world_bits", pack_u)
	var raw: PackedInt64Array = SolverBackend._bridge().SolverWorldBits(u_handle, fallback)
	var n: int = u_worlds.size()
	return {
		"evil": raw.slice(1, 1 + n),
		"deluded": raw.slice(1 + n, 1 + 2 * n),
		"plain": raw[0] != 0,
	}

## source_valid for every world of the universe.
static func valid_table(view: Dictionary, card: Dictionary) -> PackedByteArray:
	if not SolverBackend.profiling_enabled:
		return _valid_table_dispatch(view, card)
	var st: int = SolverBackend.begin_stage("world_domain")
	var out: PackedByteArray = _valid_table_dispatch(view, card)
	SolverBackend.end_stage(st)
	return out

static func _valid_table_dispatch(view: Dictionary, card: Dictionary) -> PackedByteArray:
	var u_key: String = _universe_key(view)
	var u_worlds: Array = universe(view)
	var out: PackedByteArray = _valid_table_cs(view, u_key, u_worlds, card)
	var passed: PackedInt32Array = Roles.passed_masks(view, card)
	var relay: PackedInt32Array = Roles.relay_masks(view, card)
	if passed[0] != 0 or relay[0] != 0:
		# A reading heard only second-hand, where everyone who passed it on is evil: made up, so it says
		# nothing (Michael, Dec 23; SharedLedger.passers). So is one from the dead, where its Medium is (Michael, Dec 28).
		out = out.duplicate()
		for i in range(mini(out.size(), u_worlds.size())):
			if Roles.passers_evil(u_worlds[i], passed) or Roles.passers_evil(u_worlds[i], relay):
				out[i] = 0
	var omen: int = Roles.omen_mask(person_ids(view), card)
	if omen != 0:
		# A reading inside a fallen omen's window is unhealthy wherever its claimant truly held
		# Ill-Omened (burdens prototype): every good person was poisoned then.
		out = out.duplicate()
		for i in range(mini(out.size(), u_worlds.size())):
			var w: Dictionary = u_worlds[i]
			if str(w.get("modifier", "")) == "ill_omened" and (int(w.get("holders", 0)) & omen) != 0:
				out[i] = 0
	return out

static func _valid_table_cs(view: Dictionary, u_key: String, u_worlds: Array, card: Dictionary) -> PackedByteArray:
	var u_handle: int = SolverBackend.get_universe_handle(u_key, u_worlds)
	var t0: int = Time.get_ticks_usec() if SolverBackend.profiling_enabled else 0
	var fallback: PackedInt64Array = SolverBackend.pack_worlds(u_worlds) if u_handle < 0 else PackedInt64Array()
	var n_people: int = person_ids(view).size()
	var is_live: bool = Domain.live(view)
	var kind_code: int = 1 if card.get("kind", "") == "report" else 0
	var testimony_only: bool = bool(card.get("testimony_only", false))
	var src_str: String = str(card.get("source", ""))
	var src_idx: int = person_index(view, src_str)
	var obs_at = card.get("observed_at", {})
	var gift_ok: bool = true
	if kind_code == 1 and is_live and not testimony_only:
		gift_ok = Domain._gift_time_gd(card) and History.observer_alive(view, src_str, History.learned_at(card))
	var conv_check: bool = _curse_active_at(view, TimeModel.statement_time(card) if testimony_only else obs_at)
	var pack_u: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
	SolverBackend.record_boundary_call("Solver.valid_table", pack_u)
	return SolverBackend._bridge().SolverValidTable(u_handle, fallback, n_people, is_live, kind_code, testimony_only, src_idx, gift_ok, conv_check)

static var _sig_groups: Dictionary = {}

## Per universe: worlds grouped by content_sig (dense ids, one representative each).
## Worlds without a key get a group of their own.
static func sig_groups(view: Dictionary) -> Dictionary:
	var key = _universe_key(view)
	if _sig_groups.has(key):
		return _sig_groups[key]
	if _sig_groups.size() > 16:
		_sig_groups.clear()
	var st: int = SolverBackend.begin_stage("world_domain") if SolverBackend.profiling_enabled else -1
	var u_worlds: Array = universe(view)
	var out: Dictionary = _sig_groups_cs(view, key, u_worlds)
	if st >= 0:
		SolverBackend.end_stage(st)
	_sig_groups[key] = out
	return out

static func _sig_groups_cs(view: Dictionary, u_key: String, u_worlds: Array) -> Dictionary:
	var u_handle: int = SolverBackend.get_universe_handle(u_key, u_worlds)
	var t0: int = Time.get_ticks_usec() if SolverBackend.profiling_enabled else 0
	var fallback: PackedInt64Array = SolverBackend.pack_worlds(u_worlds) if u_handle < 0 else PackedInt64Array()
	var n_people: int = person_ids(view).size()
	var is_live: bool = Domain.live(view)
	var pack_u: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
	SolverBackend.record_boundary_call("Solver.sig_groups", pack_u)
	var raw: PackedInt32Array = SolverBackend._bridge().SolverSigGroups(u_handle, fallback, n_people, is_live)
	var r_len: int = raw[0]
	return {
		"rep": raw.slice(1, 1 + r_len),
		"of": raw.slice(1 + r_len),
	}

## Whether a card is constrained by a report table (reports, and the curse event).
static func tabled(card: Dictionary) -> bool:
	return card.kind == "report" or (card.kind == "event" and card.get("event") == "curse")

## The source-side conditions of _report_holds: a good, healthy source able to read then.
## Where this fails, the report says nothing about the world (CaseEval: likelihood q).
static func source_valid(view: Dictionary, world: Dictionary, card: Dictionary) -> bool:
	if card.kind != "report":
		return true
	if card.get("testimony_only", false):
		return not TimeModel.evil_at(view, world, card.source, TimeModel.statement_time(card))
	if TimeModel.evil_at(view, world, card.source, card.observed_at):
		return false
	if Domain.live(view):
		if not Domain.healthy(view, world, card.source) or not Domain.gift_time(card):
			return false
		if not History.observer_alive(view, card.source, History.learned_at(card)):
			return false
	return true

static func _solve(view: Dictionary, cards: Array, positions: Dictionary = {}, answers: Dictionary = {}, knowledge: Dictionary = {}, epoch: String = "", temporal_positions: Array = []) -> Dictionary:
	if not positions.is_empty() or not temporal_positions.is_empty():
		# Candidate theories differ only in position filters. Reports, roles and routes
		# do not read those filters, so compute their common surviving worlds once.
		var base = solve(view, cards, {}, answers, knowledge, epoch)
		return {"worlds": _positions(view, base.worlds, positions, epoch, temporal_positions),
			"movement": base.movement, "movement_ok": base.movement_ok}
	var u_key: String = _universe_key(view)
	var u_worlds: Array = universe(view)
	var tables: Array = []
	for card in cards:
		if not tabled(card):
			continue
		tables.append(report_table(view, card, answers.get(card.id, {}).get("positive", []), answers.get(card.id, {}).get("blocks", []), answers.get(card.id, {}).get("marked", [])))

	var claims_ok: bool = not Domain.live(view) or Domain.claims_compatible(cards, knowledge)
	var worlds: Array = []
	var surviving_indices := PackedInt32Array()
	var u_handle: int = SolverBackend.get_universe_handle(u_key, u_worlds)

	if claims_ok:
		surviving_indices = _filter_candidates_cs(view, u_worlds, u_handle, tables, positions, knowledge, epoch, temporal_positions)
		worlds.resize(surviving_indices.size())
		for k_i in range(surviving_indices.size()):
			worlds[k_i] = u_worlds[surviving_indices[k_i]]

	var movement_cards: Array = cards.filter(func(c): return c.kind in ["sighting", "alibi"] or (c.kind == "report" and c.get("role", "") in ["nightwatch", "lamplighter"]))
	if view.get("world_options", {}).get("roles", false) and not worlds.is_empty():
		# One role table for the surviving worlds (same answers as fits per world).
		var fit: PackedByteArray = Roles.fits_table(view, worlds, cards, knowledge, answers, false, u_handle, surviving_indices)
		var kept: Array = []
		for i in range(worlds.size()):
			if fit[i] == 1:
				kept.append(worlds[i])
		worlds = kept
	if not worlds.is_empty():
		for ac in cards:
			if ac.kind == "report" and ac.get("role", "") == "augur" and not ac.get("quoted", false) and not ac.get("testimony_only", false):
				var aspec: Dictionary = augur_day_spec(view, cards, ac, answers.get(ac.id, {}))
				if aspec.has_day_evidence:
					worlds = worlds.filter(func(w): return not source_valid(view, w, ac) or augur_world_outcome_prob(w, aspec) > 0.0)
			# The Psychologist's pair no longer rules worlds out here: CaseEval weighs it per world
			# (case_eval_classes.gd _psych_factors; F25, Michael, Dec 12).
	var movement = movement_for(view, cards if view.get("live_activity", false) else movement_cards, answers, knowledge)
	return {"worlds": worlds, "movement": movement.nights, "movement_ok": movement.okay}

static func _filter_candidates_cs(view: Dictionary, u_worlds: Array, u_handle: int, tables: Array, positions: Dictionary, knowledge: Dictionary, epoch: String, temporal_positions: Array) -> PackedInt32Array:
	var n: int = u_worlds.size()
	if n == 0:
		return PackedInt32Array()
	var t0: int = Time.get_ticks_usec() if SolverBackend.profiling_enabled else 0
	var fallback: PackedInt64Array = SolverBackend.pack_worlds(u_worlds) if u_handle < 0 else PackedInt64Array()
	var has_curse: bool = view.get("chronology", {}).has("curse")
	var must_be_good: int = 0
	var must_be_evil: int = 0
	var marked_req: int = -2
	var pos_specs := PackedInt32Array()
	var eff_epoch = view.get("alignment_epoch", "") if epoch == "" else epoch
	var conv_eff_epoch: bool = _curse_active_at(view, eff_epoch)

	if not has_curse and temporal_positions.is_empty():
		for id in knowledge.get("good", []):
			var idx: int = person_index(view, str(id))
			if idx >= 0:
				must_be_good |= (1 << idx)
		for id in positions:
			var idx: int = person_index(view, str(id))
			var pv: String = str(positions[id])
			if idx < 0:
				if pv in ["evil", "marked", "unmarked"]:
					return PackedInt32Array()
				continue
			if pv == "good":
				must_be_good |= (1 << idx)
			elif pv == "evil":
				must_be_evil |= (1 << idx)
			elif pv == "marked":
				if marked_req >= 0 and marked_req != idx:
					return PackedInt32Array()
				marked_req = idx
			else:
				pos_specs.append(idx)
				pos_specs.append(_position_code(pv))
				pos_specs.append(1 if conv_eff_epoch else 0)
	else:
		var good_ep = knowledge.get("good_epoch", epoch)
		var eff_good_ep = view.get("alignment_epoch", "") if good_ep == "" else good_ep
		var conv_good_ep: bool = _curse_active_at(view, eff_good_ep)
		for id in knowledge.get("good", []):
			pos_specs.append(person_index(view, str(id)))
			pos_specs.append(0)
			pos_specs.append(1 if conv_good_ep else 0)
		for id in positions:
			pos_specs.append(person_index(view, str(id)))
			pos_specs.append(_position_code(str(positions[id])))
			pos_specs.append(1 if conv_eff_epoch else 0)
		for assignment in temporal_positions:
			var conv_assn: bool = _curse_active_at(view, assignment.at)
			for id in assignment.positions:
				pos_specs.append(person_index(view, str(id)))
				pos_specs.append(_position_code(str(assignment.positions[id])))
				pos_specs.append(1 if conv_assn else 0)

	var tg_specs := PackedInt32Array()
	for fact in knowledge.get("timed_good", []):
		tg_specs.append(person_index(view, str(fact.person)))
		tg_specs.append(1 if _curse_active_at(view, fact.at) else 0)

	var t_count: int = tables.size()
	var flat_tables := PackedByteArray()
	if t_count == 1:
		flat_tables = tables[0]
	elif t_count > 1:
		for tab in tables:
			flat_tables.append_array(tab)

	var pack_u: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
	SolverBackend.record_boundary_call("Solver.filter_candidates", pack_u)
	return SolverBackend._bridge().SolverFilterCandidates(u_handle, fallback, t_count, flat_tables, must_be_good, must_be_evil, marked_req, pos_specs, tg_specs)

static func _positions(view: Dictionary, worlds: Array, positions: Dictionary, epoch: String, temporal: Array) -> Array:
	if worlds.is_empty():
		return []
	if worlds.size() < 64:
		return _positions_gd(view, worlds, positions, epoch, temporal)  # small sets: cheaper than a crossing
	var cs_kept_idx: PackedInt32Array = _positions_cs_indices(view, worlds, positions, epoch, temporal)
	var cs_worlds: Array = []
	cs_worlds.resize(cs_kept_idx.size())
	for k_i in range(cs_kept_idx.size()):
		cs_worlds[k_i] = worlds[cs_kept_idx[k_i]]
	return cs_worlds

static func _positions_gd(view: Dictionary, worlds: Array, positions: Dictionary, epoch: String, temporal: Array) -> Array:
	if view.get("chronology", {}).has("curse") or not temporal.is_empty():
		for id in positions:
			worlds = worlds.filter(func(w): return position_holds(view, w, id, positions[id], epoch))
		for assignment in temporal:
			for id in assignment.positions:
				worlds = worlds.filter(func(w): return position_holds(view, w, id, assignment.positions[id], assignment.at))
		return worlds
	var good = 0
	var evil = 0
	var marked = -2
	var other: Array = []
	for id in positions:
		var index = person_index(view, id)
		if index < 0:
			if positions[id] in ["evil", "marked", "unmarked"]:
				return []
			continue
		match positions[id]:
			"good": good |= 1 << index
			"evil": evil |= 1 << index
			"marked":
				if marked >= 0 and marked != index:
					return []
				marked = index
			_: other.append(id)
	worlds = worlds.filter(func(w): return not (w.evil & good) and (w.evil & evil) == evil and (marked < 0 or w.marked == marked))
	for id in other:
		worlds = worlds.filter(func(w): return position_holds(view, w, id, positions[id], epoch))
	return worlds

static func _positions_cs_indices(view: Dictionary, worlds: Array, positions: Dictionary, epoch: String, temporal: Array) -> PackedInt32Array:
	var t0: int = Time.get_ticks_usec() if SolverBackend.profiling_enabled else 0
	var u_key: String = _universe_key(view)
	var u_worlds: Array = universe(view)
	var u_handle: int = SolverBackend.get_universe_handle(u_key, u_worlds)
	var sub_idx := PackedInt32Array()
	var fallback := PackedInt64Array()
	var can_index: bool = u_handle >= 0 and worlds.all(func(w): return w.has("__i"))
	if can_index:
		sub_idx.resize(worlds.size())
		for i in range(worlds.size()):
			sub_idx[i] = int(worlds[i]["__i"])
	else:
		u_handle = -1
		fallback = SolverBackend.pack_worlds(worlds)

	var has_curse: bool = view.get("chronology", {}).has("curse")
	var must_good: int = 0
	var must_evil: int = 0
	var marked_req: int = -2
	var pos_specs := PackedInt32Array()
	var eff_epoch = view.get("alignment_epoch", "") if epoch == "" else epoch
	var conv_eff: bool = _curse_active_at(view, eff_epoch)

	if has_curse or not temporal.is_empty():
		for id in positions:
			pos_specs.append(person_index(view, str(id)))
			pos_specs.append(_position_code(str(positions[id])))
			pos_specs.append(1 if conv_eff else 0)
		for assignment in temporal:
			var conv_a: bool = _curse_active_at(view, assignment.at)
			for id in assignment.positions:
				pos_specs.append(person_index(view, str(id)))
				pos_specs.append(_position_code(str(assignment.positions[id])))
				pos_specs.append(1 if conv_a else 0)
	else:
		for id in positions:
			var idx: int = person_index(view, str(id))
			var pv: String = str(positions[id])
			if idx < 0:
				if pv in ["evil", "marked", "unmarked"]:
					return PackedInt32Array()
				continue
			match pv:
				"good":
					must_good |= (1 << idx)
				"evil":
					must_evil |= (1 << idx)
				"marked":
					if marked_req >= 0 and marked_req != idx:
						return PackedInt32Array()
					marked_req = idx
				_:
					pos_specs.append(idx)
					pos_specs.append(_position_code(pv))
					pos_specs.append(1 if conv_eff else 0)

	var pack_u: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
	SolverBackend.record_boundary_call("Solver.filter_positions", pack_u)
	return SolverBackend._bridge().SolverFilterPositions(u_handle, sub_idx, fallback, must_good, must_evil, marked_req, pos_specs)

static func movement_for(view: Dictionary, cards: Array, answers: Dictionary = {}, knowledge: Dictionary = {}) -> Dictionary:
	if Activity.available(view):
		return Activity.routes(view, cards, answers, knowledge)
	var ids: Array = view.people.map(func(p): return p.id)
	var movement_cards: Array = cards.filter(func(c): return c.kind in ["sighting", "alibi"] or (c.kind == "report" and c.get("role", "") in ["nightwatch", "lamplighter"]))
	var movement_key = JSON.stringify([ids, movement_cards, answers, knowledge])
	if not movement_cache.has(movement_key):
		if movement_cache.size() > 256:
			movement_cache.clear()
		movement_cache[movement_key] = _movement(view, movement_cards, answers, knowledge)
	return movement_cache[movement_key]

static func popcount(bits: int) -> int:
	var count = 0
	while bits:
		bits &= bits - 1
		count += 1
	return count

static func position_holds(view: Dictionary, world: Dictionary, id: String, position: String, epoch: String = "") -> bool:
	if position in ["demon", "minion"]:
		var i: int = person_index(view, id)
		return i >= 0 and (world.get("demon", -1) == i if position == "demon" else ((world.evil & (1 << i)) != 0 and world.get("demon", -1) != i))
	if position in ["marked", "unmarked"]:
		var index: int = person_index(view, id)
		if index < 0:
			return false
		return world.marked == index if position == "marked" else world.marked != index
	var evil: bool = TimeModel.evil_at(view, world, id, view.alignment_epoch if epoch == "" else epoch)
	return evil if position == "evil" else not evil

static func _report_holds(view: Dictionary, world: Dictionary, card: Dictionary, answer: Dictionary) -> bool:
	_ensure_people(view)
	if card.kind == "event" and card.get("event") == "curse":
		return answer.get("positive", []).is_empty() or view.people[world.get("converted", -1)].id in answer.positive
	if card.kind != "report":
		return true
	if card.get("testimony_only", false):
		return source_valid(view, world, card) and _testimony_content(view, world, card)
	# An accepted healthy gift assumes a good source at the reading's time.
	return source_valid(view, world, card) and _report_content(view, world, card, answer)

## Cheap compatibility of the recounted content, with no anonymous role holder.
## This is weak testimony, not a faithful original reading or a role proof.
static func _testimony_content(view: Dictionary, world: Dictionary, card: Dictionary) -> bool:
	_ensure_people(view)
	var data: Dictionary = card.data
	var pair = 0
	for person in data.get("pair", []):
		pair |= 1 << person_index(view, person)
	var evil: int = world.evil
	if world.has("converted") and TimeModel.evil_index(view, world, world.converted, card.observed_at):
		evil |= 1 << int(world.converted)
	if card.role == "gravedigger" and view.has("timeline"):
		var gd_night_t: int = card.night if int(card.get("night", -1)) >= 0 else int(card.get("observed_at", {}).get("day", -1))
		if not History.executed(view, str(data.get("executed", "")), gd_night_t):
			return false
	var rdef = C.role_def(card.role)
	if rdef != null and rdef.shape == "ROLE_IN_GROUP":
		var group_mask: int = pair if rdef.role_group_key == "pair" else (1 << person_index(view, data.get(rdef.role_group_key, "")))
		match rdef.role_target_pool:
			"good":
				return (group_mask & ~world.evil) != 0
			"minion":
				var d_bit_t: int = (1 << int(world.get("demon", -1))) if (world.has("demon") and int(world.get("demon", -1)) >= 0) else 0
				var t_src_idx: int = person_index(view, str(card.get("source", "")))
				var m_idx_t: int = int(world.get("marked", -1))
				var m_bit_t: int = (1 << m_idx_t) if (rdef.marked_registers and m_idx_t >= 0 and m_idx_t != t_src_idx) else 0
				return (group_mask & ((world.evil & ~d_bit_t) | m_bit_t)) != 0
			_:
				var reads_evil: bool = (world.evil & group_mask) != 0 or (rdef.marked_registers and world.marked >= 0 and (group_mask & (1 << world.marked)) != 0)
				return reads_evil if Domain.C.ROLES.get(data.role, {}).get("align") == "evil" else (world.evil & group_mask) == 0
	if rdef != null and rdef.shape == "PING":
		var demon: bool = world.get("demon", -1) >= 0 and (pair & (1 << int(world.demon))) != 0
		return demon or (pair & ~evil) != 0 if data.yes else not demon
	if rdef != null and rdef.shape == "SECRET_PAIR":
		return world.get("modifier", "marked") == data.secret and (int(world.get("holders", 1 << world.marked)) & pair) != 0
	if card.role == "coroner":
		var ex_ti_gd: int = person_index(view, str(data.get("target", "")))
		if ex_ti_gd < 0:
			return false
		if not _coroner_fits(view, data, int(card.get("observed_at", {}).get("day", -1))):
			return false
		if not data.has("align"):
			return true
		var ex_evil: bool = (evil & (1 << ex_ti_gd)) != 0
		return ex_evil or (world.marked >= 0 and world.marked == ex_ti_gd) if str(data.align) == "evil" else not ex_evil
	if card.role in ["monitor", "confessor"]:
		return _report_content_impl(view, world, card, {}, true)
	if card.role == "registrar":
		if not Roles._registrar_roles_ok(data.get("roles")):
			return false
		if not data.has("target") and not data.has("yes"):
			return true
		if not (data.has("target") and data.get("yes") is bool):
			return false
		var rg_ti_gd: int = person_index(view, str(data.get("target", "")))
		if rg_ti_gd < 0:
			return false
		if bool(data.get("yes", false)):
			var rg_has_min_gd: bool = data.get("roles", []).any(func(r): return C.is_minion(str(r)))
			if rg_has_min_gd:
				return not (world.get("demon", -1) >= 0 and int(world.demon) == rg_ti_gd) or _register_hanged(view, card) & int(world.evil) & ~(1 << rg_ti_gd) != 0
			return (world.evil & (1 << rg_ti_gd)) == 0
		return true
	return _report_content_impl(view, world, card, {}, true)

static func _magistrate_nomination_ok(view: Dictionary, card: Dictionary, check_source: bool) -> bool:
	_ensure_people(view)
	var d: Dictionary = card.get("data", {}) if card.get("data", {}) is Dictionary else {}
	var nom_a: String = str(d.get("nominator", ""))
	var nom_b: String = str(d.get("nominee", ""))
	var a_i: int = person_index(view, nom_a)
	var b_i: int = person_index(view, nom_b)
	if a_i < 0 or b_i < 0 or a_i == b_i:
		return false
	var src: String = str(card.get("source", ""))
	if check_source and nom_a == src:
		return false
	if not view.has("timeline"):
		return true
	var obs_day: int = int(card.get("observed_at", {}).get("day", -1))
	var events: Array = view.get("timeline", {}).get("events", [])
	var has_day_record: bool = events.any(func(ev): return int(ev.get("at", {}).get("day", -1)) == obs_day and ev.get("kind", "") in ["nomination", "meeting"])
	if not has_day_record:
		return true
	if check_source:
		for ev in events:
			if ev.get("kind", "") != "nomination" or int(ev.get("at", {}).get("day", -1)) != obs_day:
				continue
			var by: String = str(ev.get("by", ""))
			var subs: Array = ev.get("subjects", [])
			var tgt: String = str(subs[0]) if not subs.is_empty() else ""
			if by == "" or by == "player" or by == src or tgt == "" or tgt == by:
				continue
			if person_index(view, by) >= 0 and person_index(view, tgt) >= 0:
				return by == nom_a and tgt == nom_b
		return false
	# Testimony-only (unnamed Magistrate): valid if some non-nominator townsperson sees (nom_a, nom_b) first.
	for cand in _cached_ids:
		if cand == nom_a:
			continue
		var matched: bool = false
		var seen_first: bool = false
		for ev in events:
			if ev.get("kind", "") != "nomination" or int(ev.get("at", {}).get("day", -1)) != obs_day:
				continue
			var by2: String = str(ev.get("by", ""))
			var subs2: Array = ev.get("subjects", [])
			var tgt2: String = str(subs2[0]) if not subs2.is_empty() else ""
			if by2 == "" or by2 == "player" or by2 == cand or tgt2 == "" or tgt2 == by2:
				continue
			if person_index(view, by2) >= 0 and person_index(view, tgt2) >= 0:
				seen_first = true
				matched = (by2 == nom_a and tgt2 == nom_b)
				break
		if seen_first and matched:
			return true
	return false

## The Augur rework (docs/design/augur_rework.md): a reading is the level (cold, warm, hot) at
## one town place in one part of a day. Each person's chance of being at that place, and of
## being elsewhere on its block, then, comes from DayPresence (schedules, haunts and what the
## listener holds). Per world: Hot if the Demon of that day was at the place, or a good Marked
## soul registering as the Demon (Setup.MARKED_CHECK_CHANCE) was; Warm if the Demon (or such a
## Marked soul) was elsewhere on the block, or a Minion was at the place; else Cold. People
## are independent of each other (the sim draws each part of the day afresh).
const AUGUR_LEVELS: Array = ["cold", "warm", "hot"]

## {src_idx, day, level (0 cold .. 2 hot), pres: [at place, on the block elsewhere] per person,
## later: the hangings after the reading a Scion's rise could follow ([hanged, alive mask],
## latest first), minion_roles (the Scion's odds), p_ref, has_day_evidence}.
static func augur_day_spec(view: Dictionary, cards: Array, augur_card: Dictionary, answer: Dictionary = {}) -> Dictionary:
	_ensure_people(view)
	var ids: Array = _cached_ids
	var n: int = ids.size()
	var src: String = str(augur_card.get("source", ""))
	var src_idx: int = person_index(view, src)
	var day_num: int = int(augur_card.get("observed_at", {}).get("day", -1))
	var data: Dictionary = augur_card.get("data", {}) if augur_card.get("data") is Dictionary else {}
	var level: int = AUGUR_LEVELS.find(str(data.get("level", "")))
	var phase: int = int(data.get("phase", -1))
	var loc: String = str(data.get("loc", ""))
	var DayPresence = load("res://workshop/day_presence.gd")
	var li: int = DayPresence.place_index(loc)
	var pres := PackedFloat64Array()
	pres.resize(2 * n)
	var has_day_evidence: bool = false
	# The person the player picked to explain a Hot (the case's answer), and whether the
	# listener holds where they were then: a picked person known to be elsewhere can't explain it.
	var pos_arr: Array = answer.get("positive", []) if answer.get("positive") is Array else []
	var picked_idx: int = person_index(view, str(pos_arr[0])) if not pos_arr.is_empty() else -1
	var picked_known: bool = false
	if level >= 0 and li >= 0 and phase in [0, 1, 2] and day_num >= 1:
		var blk: String = DayPresence.place_block(li)
		var table: Dictionary = DayPresence.build(view, cards)
		var key: String = "%d:%d" % [day_num, phase]
		for j in range(n):
			if j == src_idx:
				continue
			var row = table.get(ids[j], {}).get(key, null)
			if row == null:
				continue
			var at: float = float(row[li])
			var near: float = 0.0
			for k in range(DayPresence.HOME):
				if k != li and DayPresence.place_block(k) == blk:
					near += float(row[k])
			pres[2 * j] = clampf(at, 0.0, 1.0)
			pres[2 * j + 1] = clampf(near, 0.0, 1.0 - pres[2 * j])
			has_day_evidence = true
			if j == picked_idx:
				picked_known = true
	var minions: Array = view.get("script_minions", [])
	var spec: Dictionary = {"src_idx": src_idx, "day": day_num, "level": level, "pres": pres,
		"later": augur_later_hangings(view, ids, day_num),
		"minion_roles": minions.size() if not minions.is_empty() else 0,
		"has_day_evidence": has_day_evidence and level >= 0,
		"picked_idx": picked_idx if level == 2 else -1, "picked_known": picked_known}
	# The level's chance with nobody evil but an average Demon: only the error mix reads it.
	var ref: float = 0.0
	var cnt: int = 0
	for j in range(n):
		if j != src_idx and (pres[2 * j] > 0.0 or pres[2 * j + 1] > 0.0):
			ref += augur_level_probs(pres, src_idx, j, 1 << j, -1)[maxi(level, 0)]
			cnt += 1
	spec["p_ref"] = clampf(ref / cnt, 1e-6, 1.0) if cnt > 0 else 1.0
	return spec

## The hangings on or after the reading's day (it reads a part of the day before that evening's
## meeting) that a Scion's rise could follow, as the Seer's (RoleConstraints).
static func augur_later_hangings(view: Dictionary, ids: Array, day_num: int) -> Array:
	return Roles._seer_later_hangings(view, ids, day_num - 1)

## The people hanged after the reading's day whom a Scion's rise could have made its Demon,
## as a mask: a Hot's explanation may name one where they're evil in the world.
static func augur_later_hanged_mask(view: Dictionary, day_num: int) -> int:
	_ensure_people(view)
	var m: int = 0
	for lh in augur_later_hangings(view, _cached_ids, day_num):
		if int(lh[0]) >= 0:
			m |= 1 << int(lh[0])
	return m

## Those hanged whom a Scion on a Registrar's register could have followed as the Demon, as a mask: 0 with no Scion on the register. A
## risen Scion is still the Scion there (sim/roles/registrar.gd), so a "yes" about them is true whether they were hanged before the check or
## since (Michael, Dec 25 and 27; Codex on #1571).
static func _register_hanged(view: Dictionary, card: Dictionary) -> int:
	return augur_later_hanged_mask(view, 1) if "scion" in card.get("data", {}).get("roles", []) else 0

## For an Archivist who found the Scion in a pair (Dec 27; playtest 84166, Kiran's reading of Agnes): Roles.risen_since.
static func _scion_found_since(view: Dictionary, card: Dictionary) -> int:
	if str(card.get("data", {}).get("role", "")) != "scion":
		return 0
	_ensure_people(view)
	return Roles.risen_since(view, _cached_ids, int(card.night) if int(card.get("night", -1)) >= 0 else int(card.get("observed_at", {}).get("day", -1)))

## [cold, warm, hot] for one Demon of the reading's day, the evil team then and the Marked.
static func augur_level_probs(pres: PackedFloat64Array, src_idx: int, demon_then: int, evil_mask: int, marked: int) -> Array:
	var no_hot: float = 1.0
	var cold: float = 1.0
	var reg: float = Tuning.Setup.MARKED_CHECK_CHANCE
	for j in range(pres.size() / 2):
		if j == src_idx:
			continue
		var at: float = pres[2 * j]
		var near: float = pres[2 * j + 1]
		var h: float = 0.0
		var wm: float = 0.0
		if j == demon_then:
			h = at
			wm = near
		elif (evil_mask & (1 << j)) != 0:
			wm = at
		elif j == marked:
			h = reg * at
			wm = reg * near
		else:
			continue
		no_hot *= 1.0 - h
		cold *= maxf(0.0, 1.0 - h - wm)
	return [cold, maxf(0.0, no_hot - cold), 1.0 - no_hot]

## The reading's chance in a world: the Demon now, or, where a Scion may have risen since
## (a hanged evil soul alive-before the Demon now), the hanged soul as the Demon of that day
## and the Demon now a Minion then, at the Scion's odds (1 / the script's Minion roles), as
## the Seer's reading does (RoleConstraints).
static func augur_world_outcome_prob(world: Dictionary, spec: Dictionary) -> float:
	var src_idx: int = int(spec.src_idx)
	var d_idx: int = int(world.get("demon", -1))
	var level: int = int(spec.level)
	if level < 0 or (src_idx >= 0 and d_idx == src_idx):
		return 0.0
	var evil: int = int(world.get("evil", 0))
	var m_idx: int = int(world.get("marked", -1))
	var pres: PackedFloat64Array = spec.pres
	# A picked explanation of a Hot (Codex on #609): the kernel's content check holds them to
	# the Demon or the Marked; here they must also have been able to be at the place.
	var picked: int = int(spec.get("picked_idx", -1))
	if picked >= 0 and bool(spec.get("picked_known", false)) and pres[2 * picked] <= 0.0:
		return 0.0
	var p_a: float = float(augur_level_probs(pres, src_idx, d_idx, evil, m_idx)[level])
	var then: int = d_idx
	for later in spec.get("later", []):
		var hx: int = int(later[0])
		if hx >= 0 and hx != then and then >= 0 and (evil & (1 << hx)) != 0 and (int(later[1]) & (1 << then)) != 0:
			then = hx
	if then == d_idx:
		return p_a
	var roles_n: int = int(spec.get("minion_roles", 0))
	var r: float = 1.0 / float(roles_n if roles_n > 0 else maxi(1, popcount(evil) - 1))
	var p_b: float = float(augur_level_probs(pres, src_idx, then, evil, m_idx)[level])
	return (p_a + r * p_b) / (1.0 + r)

## Which registrations of the world's Marked person a counting reading's content check tries
## (both by default; marked_count_weight pins one to weigh it).
static var _mark_reads_only: int = -1

static func _mark_options(required: bool) -> Array:
	if required:
		return [true]
	if _mark_reads_only >= 0:
		return [_mark_reads_only == 1]
	return [false, true]

## Whether a gift says only if a crowd held a Minion (the Diviner; Michael, Dec 24).
static func is_minion_group(role: String) -> bool:
	var rdef = C.role_def(role)
	return rdef != null and rdef.shape == "ROLE_AT_SITE" and rdef.site_mode == "group_minion"

## Whether a reading counts people and a Marked person among them registers evil by chance
## (Tuning.Setup.MARKED_CHECK_CHANCE, sim World.registers_evil): the Dowser and Hearthwitch
## (a group count), the Surveyor (blocks, or a parity of a block), the Magistrate (parity).
static func marked_counts(card: Dictionary) -> bool:
	if str(card.get("kind", "")) != "report" or card.get("quoted", false):
		return false
	var role: String = str(card.get("role", ""))
	if role in ["surveyor", "magistrate"] or is_minion_group(role):
		return true
	var rdef = C.role_def(role)
	return rdef != null and ((rdef.shape == "ROLE_AT_SITE" and rdef.site_mode == "group_count") or (rdef.shape == "GROUP_COUNT" and rdef.count_mode == "blocks"))

## How well a counting reading fits this world when its content holds only under one
## registration of the world's Marked person: the chance of that registration (Michael's
## design: Marked registers evil half the time), as the Seer's Marked weight does. 1 when the
## Marked person doesn't change the count, or there's none; the content table handles a miss.
## Measurement switch: on in play; off, a counting reading takes either registration in full.
static var marked_count_weighting: bool = true

static func marked_count_weight(view: Dictionary, world: Dictionary, card: Dictionary) -> float:
	if not marked_count_weighting or int(world.get("marked", -1)) < 0 or not marked_counts(card):
		return 1.0
	_mark_reads_only = 1
	var as_evil: bool = _report_content(view, world, card, {})
	_mark_reads_only = 0
	var as_good: bool = _report_content(view, world, card, {})
	_mark_reads_only = -1
	if as_evil == as_good:
		return 1.0
	var p: float = Tuning.Setup.MARKED_CHECK_CHANCE
	return p if as_evil else 1.0 - p

## What a report says, given a valid source (see source_valid): does it hold here?
static func _report_content(view: Dictionary, world: Dictionary, card: Dictionary, answer: Dictionary, content_only: bool = false) -> bool:
	return _report_content_impl(view, world, card, answer, false, content_only)

## The Confessor rework (docs/design/confessor_rework.md): who could have met the Confessor
## at the place a reading names, as a mask, or -1 when it names none. The summons meets at the
## summoned's workplace or one of their two haunts: a person counts if they work there, if the
## listener knows it as one of their haunts, or if the listener doesn't know both their haunts.
## Only the living that night.
static func confessor_meet_mask(view: Dictionary, card: Dictionary) -> int:
	var cdata: Dictionary = card.get("data", {}) if card.get("data") is Dictionary else {}
	var loc: String = str(cdata.get("loc", ""))
	if loc == "":
		return -1
	_ensure_people(view)
	var night: int = int(card.get("observed_at", {}).get("day", -1))
	var known: Dictionary = view.get("regular_haunts", {})
	var m: int = 0
	for p in view.people:
		var pid: String = str(p.get("id", ""))
		var i: int = person_index(view, pid)
		if i < 0 or (night >= 0 and not History.alive_at_night(view, pid, night)):
			continue
		var hs: Array = known.get(pid, []) if known.get(pid) is Array else []
		if str(p.get("work", "")) == loc or loc in hs or hs.size() < 2:
			m |= 1 << i
	return m

## How likely each person was the one the Confessor met at the place a forgotten reading
## names, if the summons fell on them, from the listener's knowledge: the summons meets at the
## summoned's workplace (Tuning.Roles.CONFESSOR_SUMMON_WORKPLACE) or at one of their two haunts,
## each the rest equally. A haunt the listener knows counts in full; an unknown one is spread
## evenly over the town's other places. -1 for those it couldn't summon (the dead that night and
## the Confessor itself). Indexed by person; empty when the reading names no place (Michael,
## Nov 29: a forgotten place points at who's tied to it).
static func confessor_place_shares(view: Dictionary, card: Dictionary) -> PackedFloat64Array:
	var out := PackedFloat64Array()
	var cdata: Dictionary = card.get("data", {}) if card.get("data") is Dictionary else {}
	var loc: String = str(cdata.get("loc", ""))
	if loc == "":
		return out
	_ensure_people(view)
	out.resize(view.people.size())
	out.fill(-1.0)
	var night: int = int(card.get("observed_at", {}).get("day", -1))
	var known: Dictionary = view.get("regular_haunts", {})
	var src: String = str(card.get("source", ""))
	var p_work: float = Tuning.Roles.CONFESSOR_SUMMON_WORKPLACE
	var p_haunt: float = (1.0 - p_work) / 2.0
	for p in view.people:
		var pid: String = str(p.get("id", ""))
		var i: int = person_index(view, pid)
		if i < 0 or pid == src or (night >= 0 and not History.alive_at_night(view, pid, night)):
			continue
		var hs: Array = known.get(pid, []) if known.get(pid) is Array else []
		var work: String = str(p.get("work", ""))
		var s: float = 0.0
		if work == loc:
			s += p_work
		if loc in hs:
			s += p_haunt
		var unknown: int = maxi(0, 2 - hs.size())
		if unknown > 0 and work != loc and not (loc in hs):
			# Spread over the places not already its workplace or a known haunt, so a person's
			# chances over every place sum to 1.
			var taken: int = (1 if C.LOCATIONS.has(work) else 0) + hs.filter(func(h): return h != work and C.LOCATIONS.has(h)).size()
			s += p_haunt * float(unknown) / float(maxi(1, C.LOCATIONS.size() - taken))
		out[i] = s
	return out

## A forgotten reading's weight in one world, as a likelihood ratio: the chance an honest
## forgotten reading names this place, given who registers evil here (the summons fell on one of
## them, each alike), against the chance of naming it knowing nothing (one place of the town's).
## It averages 1 over the places a reading could name, so it moves belief between worlds only by
## who is tied to the place, not towards or away from the reading being honest. The Marked soul
## counts at its chance of registering evil (Tuning.Setup.MARKED_CHECK_CHANCE), the curse's
## convert once turned. 1 when the reading names no place or no one here registers evil (the
## content check settles that world).
static func confessor_forgot_weight(view: Dictionary, world: Dictionary, card: Dictionary, shares: PackedFloat64Array = PackedFloat64Array()) -> float:
	var cdata: Dictionary = card.get("data", {}) if card.get("data") is Dictionary else {}
	if str(card.get("role", "")) != "confessor" or not bool(cdata.get("forgot", false)) or str(cdata.get("loc", "")) == "":
		return 1.0
	if shares.is_empty():
		shares = confessor_place_shares(view, card)
	if shares.is_empty():
		return 1.0
	var evil: int = int(world.get("evil", 0))
	if world.has("converted") and int(world.converted) >= 0 and TimeModel.evil_index(view, world, int(world.converted), card.get("observed_at", {})):
		evil |= 1 << int(world.converted)
	var marked: int = int(world.get("marked", -1))
	var reg: float = 0.0
	var at: float = 0.0
	for i in range(shares.size()):
		if shares[i] < 0.0:
			continue
		var r: float = 1.0 if (evil & (1 << i)) != 0 else (Tuning.Setup.MARKED_CHECK_CHANCE if i == marked else 0.0)
		reg += r
		at += r * shares[i]
	if reg <= 0.0:
		return 1.0
	return (at / reg) * float(C.LOCATIONS.size())

static func _role_target_holds_gd(view: Dictionary, world: Dictionary, t_idx: int, target_id: String, role: String, marked_reg: bool) -> bool:
	if t_idx < 0 or t_idx >= _cached_ids.size():
		return false
	var t_bit: int = 1 << t_idx
	var is_evil: bool = (int(world.evil) & t_bit) != 0
	var has_demon: bool = world.has("demon") and int(world.demon) >= 0
	var demon_idx: int = int(world.demon) if has_demon else -1
	var is_demon: bool = (demon_idx == t_idx) if has_demon else is_evil
	var is_marked: bool = marked_reg and int(world.get("marked", -1)) == t_idx
	if C.is_demon(role):
		var scion_mask: int = Roles._scion_exec_alive_demon_mask(view, _cached_ids, target_id) if _scion_on_script(view) else 0
		var scion_succ: bool = is_evil and scion_mask != 0 and (not has_demon or (demon_idx >= 0 and (scion_mask & (1 << demon_idx)) != 0))
		return is_demon or scion_succ or is_marked
	if C.is_minion(role):
		return (is_evil and not is_demon) or is_marked
	return not is_evil


static func _report_content_impl(view: Dictionary, world: Dictionary, card: Dictionary, answer: Dictionary, from_testimony: bool, content_only: bool = false) -> bool:
	_ensure_people(view)
	if card.role == "gravedigger":
		var gd_r_impl: String = str(card.data.get("role", ""))
		if not role_on_script(view, gd_r_impl):
			return false
		var gd_ex_id: String = str(card.data.get("executed", ""))
		if view.has("timeline"):
			var gd_night: int = card.night if int(card.get("night", -1)) >= 0 else int(card.get("observed_at", {}).get("day", -1))
			if not History.executed(view, gd_ex_id, gd_night):
				return false
		var gd_ti_impl: int = person_index(view, gd_ex_id)
		return _role_target_holds_gd(view, world, gd_ti_impl, gd_ex_id, gd_r_impl, true)
	if card.role == "clerk":
		var cl_r_impl: String = str(card.data.get("role", ""))
		if not role_on_script(view, cl_r_impl) or str(C.ROLES.get(cl_r_impl, {}).get("align", "")) != "good" or cl_r_impl == "clerk":
			return false
		var cl_mask: int = 0
		for pid in card.data.get("pair", []):
			var pi_c: int = person_index(view, str(pid))
			if pi_c >= 0:
				cl_mask |= 1 << pi_c
		return cl_mask != 0 and (cl_mask & ~int(world.evil)) != 0
	if card.role == "archivist":
		var ar_r_impl: String = str(card.data.get("role", ""))
		if not role_on_script(view, ar_r_impl) or not C.is_minion(ar_r_impl):
			return false
		var ar_mask: int = 0
		for pid in card.data.get("pair", []):
			var pi_a: int = person_index(view, str(pid))
			if pi_a >= 0:
				ar_mask |= 1 << pi_a
		var a_src_idx: int = -1 if from_testimony else person_index(view, str(card.get("source", "")))
		var m_idx_a: int = int(world.get("marked", -1))
		var m_bit_a: int = (1 << m_idx_a) if (not content_only and m_idx_a >= 0 and m_idx_a != a_src_idx) else 0
		return ar_mask != 0 and _held_minion(view, world, ar_mask, _scion_found_since(view, card), m_bit_a)
	if card.role == "monitor":
		var m_blk: String = str(card.data.get("block", ""))
		var m_walked: bool = bool(card.data.get("walked", false))
		var m_src_i: int = -1 if from_testimony else person_index(view, str(card.get("source", "")))
		if not _cached_block_masks.has(m_blk):
			return false
		var m_blk_mask: int = int(_cached_block_masks[m_blk])
		if m_src_i >= 0 and (m_blk_mask & (1 << m_src_i)) == 0:
			return false
		var m_pos: Array = answer.get("positive", [])
		if not m_pos.is_empty():
			if not m_walked or not card.data.has("role"):
				return false
			var m_role: String = str(card.data.get("role", ""))
			for pid in m_pos:
				var pi: int = person_index(view, str(pid))
				if pi < 0 or (m_src_i >= 0 and pi == m_src_i):
					return false
				if C.is_minion(m_role):
					var is_evil_m: bool = (int(world.evil) & (1 << pi)) != 0
					var is_marked_m: bool = (int(world.marked) == pi)
					if not is_evil_m and not is_marked_m:
						return false
				elif C.is_demon(m_role):
					var is_dem: bool = (int(world.get("demon", -1)) == pi) if world.has("demon") else ((int(world.evil) & (1 << pi)) != 0)
					var is_marked_d: bool = (int(world.marked) == pi)
					if not is_dem and not is_marked_d:
						return false
				else:
					if (int(world.evil) & (1 << pi)) != 0:
						return false
		return true
	if card.role == "confessor":
		var c_src_i: int = -1 if from_testimony else person_index(view, str(card.get("source", "")))
		if bool(card.data.get("forgot", false)):
			# Someone evil, or the Marked soul, who could have met the Confessor where it heard
			# the confession (as the kernel's ContentConfessorForgot).
			var cf_meet2: int = confessor_meet_mask(view, card)
			if cf_meet2 >= 0:
				var cf_cand: int = cf_meet2 & ~((1 << c_src_i) if c_src_i >= 0 else 0)
				var cf_reg: int = int(world.evil) | ((1 << int(world.marked)) if int(world.marked) >= 0 else 0)
				if world.has("converted") and int(world.converted) >= 0 and TimeModel.evil_index(view, world, int(world.converted), card.get("observed_at", {})):
					cf_reg |= 1 << int(world.converted)  # the curse's convert, once turned (Codex on #614)
				if (cf_cand & cf_reg) == 0:
					return false
				for pid_m in answer.get("positive", []):
					var pm_i: int = person_index(view, str(pid_m))
					if pm_i < 0 or (cf_cand & (1 << pm_i)) == 0:
						return false
			var cf_pos: Array = answer.get("positive", [])
			if not cf_pos.is_empty():
				for pid in cf_pos:
					var pi2: int = person_index(view, str(pid))
					if pi2 < 0 or (c_src_i >= 0 and pi2 == c_src_i):
						return false
					var is_ev2: bool = (int(world.evil) & (1 << pi2)) != 0
					var is_mk2: bool = (int(world.marked) == pi2)
					if not is_ev2 and not is_mk2:
						return false
			return true
		if bool(card.data.get("good", false)):
			var cf_tgt_str: String = str(card.data.get("target", ""))
			var cf_tgt_i: int = person_index(view, cf_tgt_str)
			if cf_tgt_i < 0 or (c_src_i >= 0 and cf_tgt_i == c_src_i):
				return false
			if (int(world.evil) & (1 << cf_tgt_i)) != 0:
				return false
			return true
		return false
	if card.role == "coroner":
		var ex_t_impl: int = person_index(view, str(card.data.get("target", "")))
		var ex_s_impl: int = -1 if from_testimony else person_index(view, str(card.get("source", "")))
		if ex_t_impl < 0 or (ex_s_impl >= 0 and ex_t_impl == ex_s_impl):
			return false
		if not _coroner_fits(view, card.data, int(card.get("observed_at", {}).get("day", -1))):
			return false
		if not card.data.has("align"):
			return true
		var ex_ev_impl: bool = TimeModel.evil_index(view, world, ex_t_impl, card.get("observed_at", {}))
		return ex_ev_impl or int(world.get("marked", -1)) == ex_t_impl if str(card.data.align) == "evil" else not ex_ev_impl
	if card.role == "registrar":
		var rg_roles_impl = card.data.get("roles")
		if not Roles._registrar_roles_ok(rg_roles_impl) or not rg_roles_impl.all(func(r): return role_on_script(view, str(r))):
			return false
		if card.data.has("target") or card.data.has("yes"):
			var rg_t_impl: int = person_index(view, str(card.data.get("target", "")))
			var rg_s_impl: int = -1 if from_testimony else person_index(view, str(card.get("source", "")))
			if not (card.data.has("target") and card.data.get("yes") is bool) or rg_t_impl < 0 or (rg_s_impl >= 0 and rg_t_impl == rg_s_impl):
				return false
			if bool(card.data.get("yes", false)):
				var rg_has_min_impl: bool = rg_roles_impl.any(func(r): return C.is_minion(str(r)))
				if rg_has_min_impl:
					return not (world.has("demon") and int(world.demon) == rg_t_impl) or _register_hanged(view, card) & int(world.evil) & ~(1 << rg_t_impl) != 0
				return (int(world.evil) & (1 << rg_t_impl)) == 0
		return true
	if card.role == "magistrate":
		if not _magistrate_nomination_ok(view, card, not from_testimony):
			return false
	if card.role == "warden":
		# The Demon reached the guarded door that night (with a delayed Demon, the night of its
		# visit, not of the death: LiveActivity.guard_nights).
		if Activity.guard_nights(view).landed.has("%d:%s" % [int(card.observed_at.day), str(card.data.target)]):
			return false
		# A claimed save (the quiet night was the Demon turned away from this door) holds
		# only where the target is good: the Demon goes for the good (Oct 30).
		if card.data.get("saved", false):
			var ti: int = person_index(view, card.data.target)
			return ti < 0 or (int(world.evil) & (1 << ti)) == 0
		return true
	var rdef = C.role_def(card.role)
	if Domain.live(view):
		if MediumTold.gift(card) != "":
			return role_on_script(view, MediumTold.gift(card)) and _role_target_holds_gd(view, world, person_index(view, str(card.data.dead)), str(card.data.dead), MediumTold.gift(card), false)
		if MediumTold.burden(card) != "":
			return Domain.rumor(view, world, MediumTold.as_rumour(card), answer)
		if card.role == "medium" and card.get("duty_only", false):
			var dblock: String = str(card.data.get("block", ""))
			var has_corpse: bool = view.people.any(func(p): return p.home == dblock and not History.alive_at_night(view, p.id, card.night))
			return has_corpse
		if rdef != null and rdef.shape == "NIGHT_SPOT" and not card.get("duty_only", false) and not History.alive_at_night(view, str(card.data.get("who", "")), card.night):
			return false
		if card.role == "rumormonger":
			return Domain.rumor(view, world, card, answer)
	var d: Dictionary = card.data
	if card.role == "rumormonger":
		var marked: int = world.marked
		var marked_id: String = _cached_ids[marked] if marked >= 0 and marked < _cached_ids.size() else ""
		return marked_id in d.pair and (answer.get("positive", []).is_empty() or marked_id in answer.positive)
	if card.role == "chronicler":
		if not answer.get("blocks", []).is_empty() or not answer.get("marked", []).is_empty():
			return false
		var trio_arr = d.get("trio", [])
		if not (trio_arr is Array) or trio_arr.size() != 3:
			return false
		var trio_mask: int = 0
		for pid in trio_arr:
			var p_i: int = person_index(view, str(pid))
			if p_i < 0 or (trio_mask & (1 << p_i)) != 0:
				return false
			trio_mask |= (1 << p_i)
		var c_src_idx: int = -1 if from_testimony else person_index(view, str(card.get("source", "")))
		if c_src_idx >= 0 and (trio_mask & (1 << c_src_idx)) != 0:
			return false
		if Domain.live(view) and c_src_idx >= 0 and (int(world.get("holders", 0)) & ~(1 << c_src_idx)) == 0:
			return false
		var all_m: int = (1 << _cached_ids.size()) - 1
		var secret_m: int = (int(world.get("holders", 0)) & ~int(world.evil)) if Domain.live(view) else (((1 << int(world.marked)) if int(world.marked) >= 0 else 0) & ~int(world.evil))
		var folk_m: int = all_m & ~int(world.evil) & ~secret_m
		if (trio_mask & secret_m) == 0 or (trio_mask & folk_m) == 0:
			return false
		var c_ans_m: int = 0
		for pid in answer.get("positive", []):
			var ap_i: int = person_index(view, str(pid))
			if ap_i < 0:
				return false
			c_ans_m |= (1 << ap_i)
		return (c_ans_m & trio_mask) == c_ans_m and _held_minion(view, world, trio_mask, Roles.risen_since(view, _cached_ids, 0), 0, c_ans_m)
	if card.role == "augur":
		if not answer.get("blocks", []).is_empty() or not answer.get("marked", []).is_empty():
			return false
		var a_src_idx: int = -1 if from_testimony else person_index(view, str(card.get("source", "")))
		var a_demon: int = int(world.get("demon", -1))
		if a_src_idx >= 0 and a_demon == a_src_idx:
			return false
		var a_pos: Array = answer.get("positive", [])
		if not a_pos.is_empty():
			if str(d.get("level", "")) != "hot":  # only a Hot is explained by someone (the rework)
				return false
			var a_ans_m: int = 0
			for pid in a_pos:
				var ap_i2: int = person_index(view, str(pid))
				if ap_i2 < 0 or (a_src_idx >= 0 and ap_i2 == a_src_idx):
					return false
				a_ans_m |= (1 << ap_i2)
			var reg_d_m: int = (((1 << a_demon) if a_demon >= 0 else 0) if world.has("demon") else int(world.evil)) | ((1 << int(world.marked)) if int(world.marked) >= 0 else 0)
			# A hanged evil soul a Scion's rise could have made the Demon that day (as the kernel).
			reg_d_m |= augur_later_hanged_mask(view, int(card.get("observed_at", {}).get("day", -1))) & int(world.get("evil", 0))
			if (a_ans_m & reg_d_m) != a_ans_m:
				return false
		return true
	if card.role == "gainsayer":
		# As the kernel (SolverKernel.ContentGainsayer).
		var gs_who: String = str(d.get("person", ""))
		if gs_who != "":
			var gs_i: int = person_index(view, gs_who)
			if gs_i < 0:
				return false
			if int(world.get("demon", -1)) == gs_i and augur_later_hanged_mask(view, int(card.get("observed_at", {}).get("day", -1)) + 1) & int(world.evil) & ~(1 << gs_i) == 0:
				return false
		return str(d.get("secret", "")) == "" or str(world.get("modifier", "")) != str(d.secret)
	var is_parity_surveyor: bool = card.role == "surveyor" and d.has("block") and d.has("same")
	if is_parity_surveyor or card.role == "magistrate":
		if not answer.get("blocks", []).is_empty():
			return false
		var p_group_m: int = 0
		if is_parity_surveyor:
			var blk_id: String = str(d.get("block", ""))
			if not _cached_block_masks.has(blk_id):
				return false
			p_group_m = int(_cached_block_masks[blk_id])
			var s_src_i: int = -1 if from_testimony else person_index(view, str(card.get("source", "")))
			if popcount(p_group_m) < 2 or (s_src_i >= 0 and (p_group_m & (1 << s_src_i)) != 0):
				return false
		else:
			var ma_i: int = person_index(view, str(d.get("nominator", "")))
			var mb_i: int = person_index(view, str(d.get("nominee", "")))
			if ma_i < 0 or mb_i < 0 or ma_i == mb_i:
				return false
			p_group_m = (1 << ma_i) | (1 << mb_i)
		var p_ans_pos: Array = answer.get("positive", [])
		var p_ans_m: int = 0
		for pid in p_ans_pos:
			var pi_p: int = person_index(view, str(pid))
			if pi_p < 0 or (p_group_m & (1 << pi_p)) == 0:
				return false
			p_ans_m |= (1 << pi_p)
		var p_req_marked: Array = answer.get("marked", [])
		for mid in p_req_marked:
			var mi_p: int = person_index(view, str(mid))
			if mi_p != int(world.marked) or (p_group_m & (1 << mi_p)) == 0:
				return false
		var p_evil_bits: int = int(world.evil)
		if world.has("converted") and int(world.converted) >= 0:
			var p_stamp = {"day": int(card.observed_at.get("day", -1)), "phase": "afternoon"} if card.role == "magistrate" else card.observed_at
			if TimeModel.evil_index(view, world, int(world.converted), p_stamp):
				p_evil_bits |= (1 << int(world.converted))
		var grp_sz: int = popcount(p_group_m)
		var want_same: bool = bool(d.get("same", false))
		for mark_reads in _mark_options(not p_req_marked.is_empty()):
			var pos_m: int = p_evil_bits | ((1 << int(world.marked)) if (mark_reads and int(world.marked) >= 0) else 0)
			if not p_ans_pos.is_empty() and (pos_m & p_ans_m) != p_ans_m:
				continue
			var cnt_p: int = popcount(pos_m & p_group_m)
			var is_same_p: bool = (cnt_p == 0 or cnt_p == grp_sz)
			if is_same_p == want_same:
				return true
		return false
	var is_site_group: bool = rdef != null and rdef.shape == "ROLE_AT_SITE" and rdef.site_mode == "group_count" and rdef.site_group_key == "group"
	var is_surveyor: bool = rdef != null and rdef.shape == "GROUP_COUNT" and rdef.count_mode == "blocks"
	if is_minion_group(str(card.role)):
		return _crowd_minion_holds(view, world, card, answer)
	if not is_site_group and not is_surveyor:
		return true
	# A Marked person may register either way, independently for each reading.
	var evil_bits: int = world.evil
	if world.has("converted") and world.converted >= 0:
		if TimeModel.evil_index(view, world, world.converted, card.observed_at):
			evil_bits |= (1 << world.converted)
	var ans_pos = answer.get("positive", [])
	var ans_mask: int = 0
	for id in ans_pos:
		var index = person_index(view, id)
		if index < 0:
			return false
		ans_mask |= 1 << index
	var group_mask: int = 0
	if is_site_group:
		for id in d.get(rdef.site_group_key, []):
			group_mask |= (1 << person_index(view, id))
	var target_count: int = d.count
	_ensure_people(view)
	var b_masks: Array = _cached_block_masks.values()
	var chosen_blocks: Array = answer.get("blocks", [])
	if not is_surveyor and not chosen_blocks.is_empty():
		return false
	for block in chosen_blocks:
		if not _cached_block_masks.has(block):
			return false
	# "Registered because Marked": that person is the Marked one and read as evil.
	var required_marked: Array = answer.get("marked", [])
	for id in required_marked:
		if person_index(view, id) != world.marked:
			return false
	for mark_reads in _mark_options(not required_marked.is_empty()):
		var pos_mask: int = evil_bits | ((1 << world.marked) if (mark_reads and world.marked >= 0) else 0)
		if (pos_mask & ans_mask) != ans_mask:
			continue
		if not chosen_blocks.all(func(block): return bool(pos_mask & _cached_block_masks[block])):
			continue
		var count: int = 0
		if is_surveyor:
			for b in b_masks:
				if (pos_mask & b) != 0:
					count += 1
		else:
			count = popcount(pos_mask & group_mask)
		if count == target_count:
			return true
	return false

## Whether `crowd` held a Minion at an earlier time, and everyone in `picked` was one: today's Demon was the Demon then, or
## someone evil hanged since was, and a Scion followed them (`risen`: Roles.risen_since; SolverKernel's CrowdHeldMinion, for a "yes").
static func _held_minion(view: Dictionary, world: Dictionary, crowd: int, risen: int, marked: int, picked: int = 0) -> bool:
	var evil: int = int(world.evil)
	var demon: int = 1 << int(world.demon) if int(world.get("demon", -1)) >= 0 else 0
	var before: int = risen & 0x7FFF & evil & ~demon if risen & (demon << 15) != 0 else 0
	for i in range(-1, view.people.size()):
		if i >= 0 and before & (1 << i) == 0:
			continue
		var counted: int = (evil & ~(demon if i < 0 else 1 << i)) | marked
		if crowd & counted != 0 and picked & ~counted == 0:
			return true
	return false

## The Diviner's reading in one world (SolverKernel's ContentGroupMinion and CrowdHeldMinion).
static func _crowd_minion_holds(view: Dictionary, world: Dictionary, card: Dictionary, answer: Dictionary) -> bool:
	var d: Dictionary = card.get("data", {})
	var yes: bool = bool(d.get("yes", false))
	var positive: Array = answer.get("positive", [])
	if not answer.get("blocks", []).is_empty() or (not positive.is_empty() and not yes):
		return false
	var evil: int = int(world.evil)
	var marked: int = 1 << int(world.marked) if int(world.get("marked", -1)) >= 0 else 0
	var demon: int = 1 << int(world.demon) if int(world.get("demon", -1)) >= 0 else 0
	var crowd: int = 0
	for id in d.get("group", []):
		var i: int = person_index(view, str(id))
		crowd |= (1 << i) if i >= 0 else 0
	# Who the Demon was then: today's, or someone evil hanged since whom a Scion followed.
	var demons: Array = [demon]
	var hanged: int = augur_later_hanged_mask(view, int(card.get("observed_at", {}).get("day", -1))) & evil & ~demon if demon != 0 else 0
	for i in range(view.people.size()):
		if hanged & (1 << i):
			demons.append(1 << i)
	var picked: int = 0
	for id in positive:
		var p_i: int = person_index(view, str(id))
		if p_i < 0 or (crowd & (1 << p_i)) == 0:
			return false
		picked |= 1 << p_i
	var required: Array = answer.get("marked", [])
	for id in required:
		if person_index(view, str(id)) != int(world.get("marked", -1)):
			return false
	for registers in _mark_options(not required.is_empty()):
		for then in demons:
			# Everyone the player picked must be a Minion in the same way of it (Codex on #1401).
			var counted: int = (evil & ~then) | (marked if registers else 0)
			if ((crowd & counted) != 0) == yes and (picked & ~counted) == 0:
				return true
	return false

static func _movement(view: Dictionary, cards: Array, answers: Dictionary, knowledge: Dictionary = {}) -> Dictionary:
	return _movement_cs(view, cards, answers, knowledge)

static func _movement_cs(view: Dictionary, cards: Array, answers: Dictionary, knowledge: Dictionary) -> Dictionary:
	var t0: int = Time.get_ticks_usec() if SolverBackend.profiling_enabled else 0
	var ids: Array = person_ids(view)
	var n_people: int = ids.size()
	var own: String = str(knowledge.get("self", ""))
	var own_idx: int = person_index(view, own)
	var own_outings: Dictionary = knowledge.get("own_outings", {})
	# Keep each night as the cards give it: the GDScript twin keys `nights` by str(night),
	# which is "1.0" for JSON-loaded (float) nights. Only the C# spec gets int(night).
	var observed_nights: Array = []
	var night_keys: Dictionary = {}
	for card in cards:
		if card.get("night", -1) >= 0 and card.night not in observed_nights:
			observed_nights.append(card.night)
			night_keys[int(card.night)] = str(card.night)

	var night_specs := PackedInt32Array()
	var card_specs := PackedInt32Array()
	var card_cursor: int = 0

	for night in observed_nights:
		var relevant: Array = cards.filter(func(c): return not c.get("quoted", false) and c.get("night", -1) == night and (c.kind in ["sighting", "alibi"] or c.get("role", "") in ["nightwatch", "lamplighter"]))
		if relevant.is_empty():
			continue
		var n_str: String = str(night)
		var own_state: int = -1
		if own_idx >= 0 and own_outings.has(n_str):
			own_state = 1 if bool(own_outings[n_str]) else 0
		night_specs.append(int(night))
		night_specs.append(own_state)
		night_specs.append(card_cursor)
		night_specs.append(relevant.size())

		for card in relevant:
			var kind_code: int = 1
			var req_list: Array = []
			var alibi_idx: int = -1
			var lamp_src: int = -1
			var lamp_cnt: int = 0
			if card.kind == "sighting":
				req_list = card.get("subjects", [card.get("subject", "")])
			elif card.kind == "alibi":
				kind_code = 2
				alibi_idx = person_index(view, str(card.get("subject", "")))
				if alibi_idx < 0:
					# In GDScript 1 << -1 is 0 so mask & 0 == 0 (never invalidates).
					alibi_idx = -1
			elif card.get("role", "") in WatchReports.ROLES:
				var src_s: String = str(card.get("source", ""))
				req_list = [src_s] if bool(card.get("duty_only", false)) else (WatchReports.seen(card) + [src_s])
			elif card.get("role", "") == "lamplighter":
				var src_s: String = str(card.get("source", ""))
				req_list = [src_s] + answers.get(card.get("id", ""), {}).get("positive", [])
				if not bool(card.get("duty_only", false)):
					kind_code = 3
					lamp_src = person_index(view, src_s)
					lamp_cnt = int(card.get("data", {}).get("count", 0))
			var req_mask: int = 0
			var has_invalid_req: bool = false
			for req_id in req_list:
				var ri: int = person_index(view, str(req_id))
				if ri < 0:
					has_invalid_req = true
				else:
					req_mask |= (1 << ri)
			card_specs.append(kind_code)
			card_specs.append(req_mask)
			card_specs.append(1 if has_invalid_req else 0)
			card_specs.append(alibi_idx)
			card_specs.append(lamp_src)
			card_specs.append(lamp_cnt)
			card_cursor += 1

	var pack_u: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
	SolverBackend.record_boundary_call("Solver._movement", pack_u)
	var raw: PackedInt32Array = SolverBackend._bridge().SolverFixtureMovement(n_people, own_idx, night_specs, card_specs)
	var nights: Dictionary = {}
	var p: int = 1
	while p + 2 < raw.size():
		var night: int = raw[p]
		var compat: int = raw[p + 1]
		var f_mask: int = raw[p + 2]
		p += 3
		var forced: Array = []
		if compat > 0:
			for i in range(n_people):
				if (f_mask & (1 << i)) != 0:
					forced.append(ids[i])
		nights[night_keys.get(night, str(night))] = {"compatible": compat, "forced_out": forced}
	return {"okay": raw[0] != 0, "nights": nights}

## "X is the Demon" about someone already hanged means "X was the Demon when hanged"
## (Michael, Nov 19): the world's Demon is the Demon now, so a hanged Demon whose Scion rose
## sits in it as an evil non-Demon. Holds where X is the world's Demon, or where X was evil,
## the hanging had five or more alive, a Scion is possible on the script, and the world's
## Demon was alive at it (the succession; LiveActivity's SuccessionApplies and the role
## constraints' Scion mask read it the same way). -1 when X wasn't hanged: the plain question.
static func hanged_demon(view: Dictionary, world: Dictionary, target: String, refuters: Array = []) -> int:
	var ctx: Dictionary = hanged_context(view, target, refuters)
	return -1 if ctx.is_empty() else hanged_demon_in(world, ctx)

## The world-independent part, computed once per question: {} when the target wasn't hanged.
## `refuters` are the case's readings that can refute it (hanged_refuters; carried on the
## conclusion by with_hanged_refuters).
static func hanged_context(view: Dictionary, target: String, refuters: Array = []) -> Dictionary:
	var index: int = person_index(view, target)
	if index < 0:
		return {}
	var hanged: bool = false
	for day_str in view.get("timeline", {}).get("executions", {}):
		if target in view.timeline.executions[day_str]:
			hanged = true
	if not hanged:
		return {}
	var minions: Array = view.get("script_minions", [])
	var scion: bool = minions.is_empty() or "scion" in minions
	return {"index": index, "alive_mask": Roles._scion_exec_alive_demon_mask(view, person_ids(view), target) if scion else 0,
		"refuters": _refuter_indices(view, refuters) if scion else [], "view": view}

## The judged readings that name the hanged `target`'s role as something other than a Demon (a
## Gravedigger's of the hanging, a Coroner's of its target; Michael, Nov 19): [source id,
## relayer id or ""] each, sorted. In a world where its teller (and any relayer) is good,
## such a reading says the target wasn't the Demon, so "was the Demon when hanged" fails there
## (hanged_demon_in). Like every premise test, a good teller's reading is taken as healthy here:
## poison and Delusion come in through reliability, so in those worlds the premise loses the
## share a broken reading would leave it (the reader's broken chance, about 0.1-0.3 on a
## Poisoner or Delusional script; Lantern on the design). Quoted, duty-only and testimony-only
## cards don't count, nor a reading the target gives of itself.
static func hanged_refuters(view: Dictionary, cards: Array, target: String) -> Array:
	var demons: Array = view.get("script_demons", [])
	var out: Array = []
	for c in cards:
		if str(c.get("kind", "")) != "report" or bool(c.get("quoted", false)) or bool(c.get("duty_only", false)) or bool(c.get("testimony_only", false)):
			continue
		var data: Dictionary = c.get("data", {}) if c.get("data") is Dictionary else {}
		var role: String = str(c.get("role", ""))
		var about: String = ""
		if role == "gravedigger":
			about = str(data.get("executed", ""))
		var named: String = str(data.get("role", ""))
		if CoronerList.told(c):
			# "Good" says they were no Demon. "Evil" could be either.
			if str(data.target) != target or str(data.get("align", "")) != "good":
				continue
		elif about != target or named == "" or named in demons or C.is_demon(named):
			continue
		var src: String = str(c.get("source", ""))
		if person_index(view, src) < 0 or src == target:
			continue
		# With the times the tellers' alignment is read at (a Revenant's turned reader is evil
		# from its turning, Codex on #356): the reading's, and the relay's statement.
		var entry: Array = [src, str(c.get("relay_source", "")) if c.has("relay_source") else "", c.get("observed_at", {}), TimeModel.statement_time(c) if c.has("relay_source") else {}]
		if entry not in out:
			out.append(entry)
	out.sort_custom(func(a, b): return str(a) < str(b))
	return out

static func _refuter_indices(view: Dictionary, refuters: Array) -> Array:
	return refuters.filter(func(r): return person_index(view, str(r[0])) >= 0)

## `case_data` with its conclusion carrying `refuters` (hanged_refuters of the cards the case
## is judged on), so that every judge of "was the Demon when hanged" (CaseEval's mask,
## Solver.holds in the Jury, the Reasoner and the support model, the Why) refutes it alike, and
## every cache keyed on the conclusion keys on them too (Lantern on the design). Always
## recomputed, never kept (Codex on #356): from `cards` when the caller has the cards it
## judges, else from the case's own compiled, selected cards (Graph.compile_case drops lines
## that don't support it; Solver.selected marks quoted ones), so an excluded, quoted or
## unattended reading refutes nothing. Unchanged when the refuters are.
## `explicit`: `cards` are the cards judged even when empty (Reasoner.search's accepted cards,
## Codex on #356), never the case's own.
static func with_hanged_refuters(view: Dictionary, case_data: Dictionary, cards: Array = [], explicit: bool = false) -> Dictionary:
	var conclusion: Dictionary = case_data.get("conclusion", {})
	if str(conclusion.get("type", "")) not in ["demon", "notdemon"]:
		return case_data
	var target: String = str(conclusion.get("target", ""))
	var held: Array = cards
	# Derived questions cite their supports (Graph.roots), the reading among them (Codex on #356).
	if not explicit and held.is_empty() and _may_refute(view, Graph.roots(case_data, case_data.get("cards", [])), target):
		var bare: Dictionary = case_data.duplicate(false)
		bare["conclusion"] = conclusion.duplicate(true)
		bare.conclusion.erase("refuters")
		held = selected(view, Graph.compile_case(view, bare))
	var refuters: Array = hanged_refuters(view, held.filter(func(c): return c is Dictionary and not c.is_empty()), target) if not held.is_empty() else []
	if refuters == conclusion.get("refuters", []):
		return case_data
	var out: Dictionary = case_data.duplicate(false)
	out["conclusion"] = conclusion.duplicate(true)
	if refuters.is_empty():
		out.conclusion.erase("refuters")
	else:
		out.conclusion["refuters"] = refuters
	return out

## Whether any of the case's card ids is a Gravedigger or Coroner reading about `target`: the
## cheap check before compiling the case for its refuters.
static func _may_refute(view: Dictionary, ids: Array, target: String) -> bool:
	for id in ids:
		var c: Dictionary = card_by_id(view, str(id))
		var data: Dictionary = c.get("data", {}) if c.get("data") is Dictionary else {}
		if str(c.get("role", "")) == "gravedigger" and str(data.get("executed", "")) == target:
			return true
		if str(c.get("role", "")) == "coroner" and str(data.get("target", "")) == target:
			return true
	return false

static func hanged_demon_in(world: Dictionary, ctx: Dictionary) -> int:
	var demon: int = int(world.get("demon", -1))
	var index: int = int(ctx.index)
	if demon == index:
		return 1
	if demon < 0 or (int(world.evil) & (1 << index)) == 0:
		return 0
	if (int(ctx.alive_mask) & (1 << demon)) == 0:
		return 0
	for r in ctx.get("refuters", []):
		var good_teller: bool = not TimeModel.evil_at(ctx.view, world, str(r[0]), r[2] if r.size() > 2 else {})
		var good_relay: bool = str(r[1]) == "" or not TimeModel.evil_at(ctx.view, world, str(r[1]), r[3] if r.size() > 3 else {})
		if good_teller and good_relay:
			return 0  # a good teller names a non-Demon role: X was a Minion, not the Demon
	return 1

static func holds(view: Dictionary, world: Dictionary, conclusion: Dictionary) -> bool:
	var index: int = person_index(view, conclusion.target)
	if index < 0:
		return false
	if conclusion.type in ["demon", "notdemon"]:
		var hd: int = hanged_demon(view, world, conclusion.target, conclusion.get("refuters", []))
		if hd >= 0:
			return (hd == 1) == (conclusion.type == "demon")
	match conclusion.type:
		"demon": return position_holds(view, world, conclusion.target, conclusion.type, conclusion.at)
		"notdemon": return not position_holds(view, world, conclusion.target, "demon", conclusion.at)
		"evil", "suspicious": return TimeModel.evil_index(view, world, index, conclusion.at)
		"good": return not TimeModel.evil_index(view, world, index, conclusion.at)
		"marked": return world.marked == index
		# "X was turned by the Revenant's curse" (BACKLOG "Time-scoped Revenant possession
		# premise"): X is the soul the curse turned, so good before and after it and evil
		# only while it held. Never true with no public curse (no world is turned).
		"turned": return int(world.get("converted", -1)) == index
		"secret_mod": return world.get("modifier", "marked") == conclusion.get("mod", "") and (int(world.get("holders", 1 << world.marked)) & (1 << index)) != 0
		"notrole":
			# A declaration question, not an extra hidden role assignment: the live
			# adapter requires a cited matching claim. Good declarations are binding, so
			# a bluffed one means evil; the existing joint role table weighs whether those
			# claims fit together. ("Holds their claimed gift" was merged into "is good",
			# Michael, Nov 20.)
			return TimeModel.evil_index(view, world, index, conclusion.at)
		"lied", "truthful":
			# Existing challenge semantics: evil-reader versus honest-reader
			# explanations. Impairment is not deliberate dishonesty.
			var evil: bool = TimeModel.evil_index(view, world, index, conclusion.get("question_at", conclusion.at))
			return evil if conclusion.type == "lied" else not evil
		"inconsistent":
			# Premises step 3: not every one of the source's readings' content holds here.
			var i_w: int = world.get("__i", -1)
			if i_w < 0:
				i_w = universe(view).find(world)
			for rid in conclusion.get("reports", []):
				var rep: Dictionary = card_by_id(view, str(rid))
				if rep.is_empty() or i_w < 0:
					continue
				var tbl: PackedByteArray = reading_holds_table(view, rep, conclusion.get("at", view.get("alignment_epoch", "")))
				if i_w < tbl.size() and tbl[i_w] == 0:
					return true
			return false
		"misled", "unreliable":
			var table: PackedByteArray = question_table(view, conclusion)
			var i: int = world.get("__i", -1)
			if i < 0:
				i = universe(view).find(world)
			return i >= 0 and i < table.size() and table[i] != 0
	return false

static var question_cache: Dictionary = {}

## Premises step 3: a byte per universe world, 1 where a reading's content holds, whoever
## gave it and however healthy they were (the source's goodness and the reading's error
## are weighed separately, as r in ReadingChallenges.graded_challenge). The Seer's content
## is the Demon's place: a Red Herring or Marked registration is how a false Seer reading
## happens, not the reading holding.
static func reading_holds_table(view: Dictionary, report: Dictionary, at = null) -> PackedByteArray:
	var worlds: Array = universe(view)
	var epoch = view.get("alignment_epoch", "") if at == null else at
	var input = [_universe_key(view), view.people, view.get("timeline", {}), view.get("live_activity", false), "holds", report, epoch, preload("res://workshop/reading_challenges.gd").graded_rule]
	var key = hash(input)
	if question_cache.has(key) and question_cache[key].input == input:
		return question_cache[key].table
	var out := PackedByteArray()
	out.resize(worlds.size())
	if report.get("kind", "") != "report" or not tabled(report):
		out.fill(1)
	elif str(report.get("role", "")) == "seer":
		var pair: Array = report.get("data", {}).get("pair", []).map(func(p): return str(p))
		var yes: bool = bool(report.get("data", {}).get("yes", false))
		for i in range(worlds.size()):
			var in_pair: bool = pair.any(func(p): return person_index(view, p) >= 0 and position_holds(view, worlds[i], p, "demon", epoch))
			out[i] = 1 if in_pair == yes else 0
	else:
		out = report_table(view, report, [], [], [], true)
		# Role-content gifts are checked in the role constraints, not the report table, so
		# the table alone holds everywhere (ReadingChallenges.graded_rule "roles").
		# Content only: whether what the reading says holds in each world, whoever told it.
		# The graded test weighs the reader's honesty separately (r), so the source's
		# alignment, claimed role and relayer stay out of the mask (Codex, #142).
		var rule: String = preload("res://workshop/reading_challenges.gd").graded_rule
		if rule in ["roles", "roles_source"] and str(report.get("role", "")) in ["archivist", "clerk", "coroner", "gravedigger", "registrar", "martyr", "nightwatch", "warden", "veteran", "seer"]:
			var content: Dictionary = report.duplicate(true)
			if rule == "roles":
				content["content_only"] = true
				content.erase("relay_source")
			var fits: PackedByteArray = Roles.fits_table(view, worlds, [content], {}, {}, false, SolverBackend.get_universe_handle(_universe_key(view), worlds))
			for i in range(mini(out.size(), fits.size())):
				if fits[i] == 0:
					out[i] = 0
	if question_cache.size() >= 128:
		question_cache.clear()
	question_cache[key] = {"input": input.duplicate(true), "table": out}
	return out

static func question_inputs(view: Dictionary, conclusion: Dictionary) -> Array:
	if conclusion.get("type") == "inconsistent":
		return [conclusion, conclusion.get("reports", []).map(func(rid): return card_by_id(view, str(rid)))]
	return [conclusion, card_by_id(view, conclusion.get("report", ""))] if conclusion.get("type") in ["misled", "unreliable", "holds"] else [conclusion]

## Existing report truth and role tables answer reading questions without adding
## honesty/source states to the world domain.
static func question_table(view: Dictionary, conclusion: Dictionary) -> PackedByteArray:
	if not SolverBackend.profiling_enabled:
		return _question_table_dispatch(view, conclusion)
	var st: int = SolverBackend.begin_stage("world_domain")
	var out: PackedByteArray = _question_table_dispatch(view, conclusion)
	SolverBackend.end_stage(st)
	return out

static func _question_table_dispatch(view: Dictionary, conclusion: Dictionary) -> PackedByteArray:
	var u_key: String = _universe_key(view)
	var input = [u_key, view.people, view.get("timeline", {}), view.get("live_activity", false), question_inputs(view, conclusion)]
	var key = hash(input)
	if question_cache.has(key) and question_cache[key].input == input:
		return question_cache[key].table
	var worlds: Array = universe(view)
	var report = card_by_id(view, conclusion.get("report", ""))
	var out := PackedByteArray()
	out.resize(worlds.size())
	if report.get("kind") == "report":
		var u_handle: int = SolverBackend.get_universe_handle(u_key, worlds)
		var accepted: PackedByteArray = report_table(view, report)
		var roles: PackedByteArray = Roles.fits_table(view, worlds, [report], {}, {}, false, u_handle)
		out = _question_table_cs(view, worlds, u_handle, conclusion, report, accepted, roles)
	if question_cache.size() >= 128:
		question_cache.clear()
	question_cache[key] = {"input": input.duplicate(true), "table": out}
	return out

static func _question_table_cs(view: Dictionary, worlds: Array, u_handle: int, conclusion: Dictionary, report: Dictionary, accepted: PackedByteArray, roles: PackedByteArray) -> PackedByteArray:
	var t0: int = Time.get_ticks_usec() if SolverBackend.profiling_enabled else 0
	var fallback: PackedInt64Array = SolverBackend.pack_worlds(worlds) if u_handle < 0 else PackedInt64Array()
	var is_misled: bool = conclusion.get("type", "") == "misled"
	var is_seer_yes: bool = report.get("role", "") == "seer" and bool(report.get("data", {}).get("yes", false))
	var pair_mask: int = 0
	var pair_has_minus_one: bool = false
	for pid in report.get("data", {}).get("pair", []):
		var pi: int = person_index(view, str(pid))
		if pi < 0:
			pair_has_minus_one = true
		else:
			pair_mask |= (1 << pi)
	var src_idx: int = person_index(view, str(report.get("source", "")))
	var conv_obs: bool = _curse_active_at(view, report.get("observed_at", {}))
	var pack_u: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
	SolverBackend.record_boundary_call("Solver.question_table", pack_u)
	return SolverBackend._bridge().SolverQuestionTable(u_handle, fallback, accepted, roles, is_misled, is_seer_yes, pair_mask, pair_has_minus_one, src_idx, conv_obs)

static func describe_world(view: Dictionary, world: Dictionary, epoch: String = "") -> Dictionary:
	var ids: Array = person_ids(view)
	var result = {"evil": ids.filter(func(id): return TimeModel.evil_at(view, world, id, view.alignment_epoch if epoch == "" else epoch)), "marked": ids[world.marked] if world.marked >= 0 else ""}
	if Domain.live(view):
		result["modifier"] = world.modifier
		if world.has("demon"):
			result["demon"] = ids[world.demon]
		result["holders"] = ids.filter(func(id): return world.holders & (1 << ids.find(id)))
	if world.has("converted"):
		result["converted"] = ids[world.converted]
	return result

static func unresolved(view: Dictionary, worlds: Array) -> Array:
	var result: Array = []
	if worlds.is_empty():
		return result
	# A person is unresolved when they are evil in some worlds and good in others.
	var all_mask: int = (1 << view.people.size()) - 1
	var any_evil: int = 0
	var any_good: int = 0
	for w in worlds:
		any_evil |= w.evil
		any_good |= ~w.evil & all_mask
		if any_evil & any_good == all_mask:
			break
	for i in range(view.people.size()):
		if any_evil & any_good & (1 << i):
			result.append(view.people[i].id)
	return result

static func assumption_labels(view: Dictionary, cards: Array) -> Array:
	var result: Array = []
	for card in cards:
		if card.kind == "report":
			result.append("%s: %s held %s, was good and healthy at %s %s, and reported honestly." % [card.id, person_name(view, card.source), card.role, card.observed_at.phase, card.observed_at.day])
		elif card.kind == "alibi":
			result.append("%s: challenge the home alibi using the linked observation; falsity is conditional on that observation, and does not prove intent or evil." % card.id if card.get("quoted", false) else "%s: accept the home alibi as accurate." % card.id)
	return result

static func validate_answers(view: Dictionary, case_data: Dictionary) -> Array:
	var errors: Array = []
	for id in case_data.answers:
		if id not in case_data.cards:
			continue
		var card = card_by_id(view, id)
		var positive: Array = case_data.answers[id].get("positive", [])
		var chosen_blocks: Array = case_data.answers[id].get("blocks", [])
		var role_v: String = str(card.get("role", ""))
		var cdata: Dictionary = card.get("data", {}) if card.get("data", {}) is Dictionary else {}
		var is_parity_surv: bool = role_v == "surveyor" and cdata.has("block")
		var surv_res: Array = view.people.filter(func(p): return p.home == cdata.get("block", "")).map(func(p): return p.id) if is_parity_surv else []
		var maximum: int = 10
		if role_v == "seer":
			maximum = 0 if cdata.get("yes") == false else 1
		elif role_v == "augur":
			maximum = 1 if str(cdata.get("level", "")) == "hot" else 0
		elif role_v in ["rumormonger", "clerk", "archivist", "chronicler"]:
			maximum = 1
		elif is_minion_group(role_v):
			maximum = cdata.get("group", []).size() if bool(cdata.get("yes", false)) else 0
		elif role_v == "magistrate":
			maximum = 2 if bool(cdata.get("same", false)) else 1
		elif is_parity_surv:
			maximum = surv_res.size() if bool(cdata.get("same", false)) else maxi(1, surv_res.size() - 1)
		else:
			maximum = int(cdata.get("count", 10))
		if positive.size() + chosen_blocks.size() > maximum:
			errors.append("%s: there are more answers than positive slots." % id)
		var unique: Array = []
		for person in positive:
			if person not in view.people.map(func(p): return p.id):
				errors.append("%s: choose a known person." % id)
				continue
			if person in unique:
				errors.append("%s: the same person fills two slots." % id)
			unique.append(person)
		var cdef = C.role_def(role_v)
		if cdef != null and cdef.shape == "ROLE_AT_SITE" and cdef.site_mode in ["group_count", "group_minion"] and not positive.all(func(p): return p in cdata.get(cdef.site_group_key, [])):
			errors.append("%s: choose people in this reading's group." % id)
		if role_v in ["clerk", "archivist", "seer"] and not positive.all(func(p): return p in cdata.get("pair", [])):
			errors.append("%s: choose a person in this reading's pair." % id)
		if role_v == "chronicler" and not positive.all(func(p): return p in cdata.get("trio", [])):
			errors.append("%s: choose someone in this reading's trio." % id)
		if role_v == "magistrate" and not positive.all(func(p): return p in [cdata.get("nominator", ""), cdata.get("nominee", "")]):
			errors.append("%s: choose someone named in this nomination." % id)
		if role_v == "augur" and card.get("source", "") in positive:
			errors.append("%s: the Augur cannot cross paths with themselves." % id)
		if is_parity_surv and not positive.all(func(p): return p in surv_res):
			errors.append("%s: choose residents living on %s." % [id, C.block_name(str(cdata.get("block", "")))])
		if role_v == "psychologist":
			var f_slot_v: String = str(case_data.answers[id].get("false_slot", ""))
			var f_why_v: String = str(case_data.answers[id].get("false_reason", ""))
			if f_slot_v not in ["", "0", "1", "both"]:
				errors.append("%s: invalid Psychologist statement choice." % id)
			if f_why_v not in ["", "lying", "misled"]:
				errors.append("%s: invalid Psychologist explanation." % id)
			if f_slot_v in ["0", "1"] and f_why_v == "misled" and cdata.get("statements") is Array and cdata.statements.size() == 2:
				if str(cdata.statements[int(f_slot_v)].get("kind", "")) == "sighting":
					errors.append("%s: a direct night sighting cannot be misled; choose Lying or leave the cause unresolved." % id)
		if role_v == "seer" and case_data.answers[id].get("registration", "") not in ["", "demon", "marked", "red_herring"]:
			errors.append("%s: choose a valid registration explanation." % id)
		if cdef != null and cdef.shape == "GROUP_COUNT" and cdef.count_mode == "walkers" and card.source in positive:
			errors.append("%s: the count excludes the Lamplighter." % id)
		if cdef != null and cdef.shape == "GROUP_COUNT" and cdef.count_mode == "blocks" and not is_parity_surv:
			var blocks: Array = []
			for block in chosen_blocks:
				if block not in C.BLOCKS:
					errors.append("%s: choose a known block." % id)
				if block in blocks:
					errors.append("%s: each slot needs a different block." % id)
				blocks.append(block)
			for person in positive:
				var matches: Array = view.people.filter(func(p): return p.id == person)
				if matches.is_empty():
					continue
				var home: String = matches[0].home
				if home in blocks:
					errors.append("%s: each slot needs a different block." % id)
				blocks.append(home)
		elif not chosen_blocks.is_empty():
			errors.append("%s: only block-count Surveyor answers can name blocks." % id)
		if role_v == "rumormonger" and not positive.all(func(p): return p in cdata.get("pair", [])):
			errors.append("%s: choose someone in the named pair." % id)
		if card.get("kind", "") == "town_hall":
			var th_pick: String = str(case_data.answers[id].get("in_play_role", ""))
			if th_pick != "" and th_pick not in card.get("data", {}).get("roles", []):
				errors.append("%s: choose one of the two roles named in this Town Hall record." % id)
			if not positive.is_empty():
				errors.append("%s: Town Hall records select a role, not a person." % id)
	return errors

static func person_name(view: Dictionary, id: String) -> String:
	for p in view.people:
		if p.id == id:
			return p.name
	return id
