## Parity checks for CaseEval._doubted_role_fits' batched swap path (RoleConstraintsKernel.FitsWeightsBatch)
## covering the counting-card extensions:
##   1. Lamplighter doubted reports (route-matching and route-changing).
##   2. Marked-count (Dowser / Surveyor) doubted reports.
##   3. Listener whose own report is a counting card (own_counting, including testimony_only)
##      alongside other doubted reports.
## Every check compares the batched swap directly against _class_fits via CaseEval.verify_shortcuts = true
## (exact == float equality), and verifies the swaps actually went through the batch.
##
## Synthetic-kernel fixture exception (Tests rule; Codex on #1373):
##   This suite deliberately uses a minimal synthetic 7-person town rather than tools/fixture_seeds.gd.
##   It is a pure kernel numerical-parity test targeting specific bitmask/flag branches inside
##   RoleConstraintsKernel.MarkedCountWeightsFiltered and FitsWeightsBatch — notably skipping a
##   swapped counting card in mc_card_indices, clearing skip_deluded via bit 8 on a testimony_only
##   own_counting card under Delusional, and batching Lamplighter + Dowser + Seer together with
##   personal public_roles knowledge. tools/fixture_seeds.gd deals initial worlds only and does not
##   produce multi-role reading_doubt + testimony_only own_counting states without simulating full
##   games. Real-deal coverage is exercised by the 5-seed golden captures and verify_shortcuts runs
##   on seeds 54875 (5,510 batched swaps) and 692 (2,250 batched swaps).
extends SceneTree

const CaseEval = preload("res://workshop/case_eval.gd")
const Caches = preload("res://workshop/caches.gd")
const Solver = preload("res://workshop/solver.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error("FAIL: " + label)


# Deliberately synthetic kernel view (see header exception note): exercises exact C#/GDScript
# parity across counting-card and Lamplighter flag combinations without full-game simulation.
func _base_view(extra: Dictionary = {}) -> Dictionary:
	var homes: Dictionary = {"a": "hill", "b": "docks", "c": "market", "d": "square", "e": "market", "f": "square", "g": "docks"}
	var people: Array = []
	for id in homes:
		people.append({"id": id, "name": id, "home": homes[id], "alive": true, "work": ""})
	var v: Dictionary = {
		"people": people,
		"evil_count": 2,
		"day": 3,
		"live_activity": true,
		"world_options": {"roles": true, "identities": true, "modifiers": ["marked"]},
		"script_town": ["dowser", "surveyor", "lamplighter", "seer", "archivist", "warden", "medium"],
		"script_minions": ["poisoner"],
		"script_demons": ["demon"],
		"timeline": {"events": [], "deaths": {}, "death_ticks": {}, "executions": {}},
	}
	for k in extra:
		v[k] = extra[k]
	return v


func _report(id: String, src: String, role: String, night: int, data: Dictionary, extra: Dictionary = {}) -> Dictionary:
	var c: Dictionary = {
		"id": id, "fact_id": id, "kind": "report", "source": src,
		"subject": src, "subjects": [src], "night": night, "role": role, "data": data,
		"observed_at": {"day": night, "phase": "night"},
		"hearing_weight": 1.0, "base_hearing_weight": 1.0,
	}
	for k in extra:
		c[k] = extra[k]
	return c


func _run_case(label: String, view: Dictionary, cards: Array, knowledge: Dictionary, doubts: Dictionary, min_batched: int) -> void:
	Caches.clear_all()
	CaseEval.verify_shortcuts = true
	CaseEval.shortcut_mismatches = 0
	CaseEval.batch_swaps = {"batched": 0, "routed_out": 0, "with_route_reports": 0}
	var case_data: Dictionary = {"cards": cards, "conclusion": {"type": "evil", "target": "b"}}
	var cc: Dictionary = CaseEval.compile(view, cards, case_data, [])
	var fits: PackedFloat64Array = CaseEval._class_fits(view, cc, cards, knowledge)
	var listener: Dictionary = {"id": str(knowledge.get("self", "a")), "knowledge": knowledge, "reading_doubt": doubts}
	var parts: Array = []
	var out: PackedFloat64Array = CaseEval._doubted_role_fits(view, cc, cards, knowledge, fits, listener, parts)
	check(out.size() == cc.team.size(), "%s: output size matches classes" % label)
	check(CaseEval.shortcut_mismatches == 0, "%s: zero shortcut mismatches (got %d)" % [label, CaseEval.shortcut_mismatches])
	check(int(CaseEval.batch_swaps.batched) >= min_batched, "%s: batched >= %d (got %d, routed_out=%d)" % [label, min_batched, int(CaseEval.batch_swaps.batched), int(CaseEval.batch_swaps.routed_out)])
	CaseEval.verify_shortcuts = false


func _init() -> void:
	var v: Dictionary = _base_view()

	# 1. Marked-count (Dowser + Surveyor) + Seer doubted reports all batched together.
	var c1: Array = [
		_report("dow1", "c", "dowser", 1, {"group": ["a", "b"], "yes": true, "block": "market"}),
		_report("sur1", "d", "surveyor", 1, {"block": "market", "same": false}),
		_report("see1", "e", "seer", 1, {"pair": ["b", "f"], "yes": true}),
	]
	_run_case(
		"dowser+surveyor+seer neutral",
		v, c1, {"self": "a", "own_role": "archivist", "own_outings": {}},
		{"dow1": 0.25, "sur1": 0.2, "see1": 0.15},
		3
	)

	# 2. Listener holds its own counting card (both live and testimony_only variants) + other doubted cards.
	var c2: Array = [
		_report("dow_self", "a", "dowser", 1, {"group": ["b", "c"], "yes": true, "block": "market"}),
		_report("sur_other", "d", "surveyor", 1, {"count": 2}),
		_report("see_other", "e", "seer", 1, {"pair": ["b", "g"], "yes": true}),
	]
	_run_case(
		"own_counting live + others",
		v, c2, {"self": "a", "own_role": "dowser", "own_outings": {}},
		{"dow_self": 0.1, "sur_other": 0.3, "see_other": 0.2},
		3
	)

	var c2t: Array = [
		_report("dow_self_t", "a", "dowser", 1, {"group": ["b", "c"], "yes": true, "block": "market"}, {"testimony_only": true}),
		_report("dow_other", "d", "dowser", 1, {"group": ["e", "f"], "yes": false, "block": "market"}),
		_report("see_other", "e", "seer", 1, {"pair": ["b", "g"], "yes": true}),
	]
	var v_del: Dictionary = _base_view({"world_options": {"roles": true, "identities": true, "modifiers": ["marked", "delusional"]}})
	_run_case(
		"own_counting testimony_only (delusional) + others",
		v_del, c2t, {"self": "a", "own_role": "dowser", "own_outings": {}},
		{"dow_other": 0.3, "see_other": 0.2},
		2
	)

	# 3. Lamplighter doubted reports alongside Dowser and Seer (with personal role knowledge).
	var c3: Array = [
		_report("lamp1", "c", "lamplighter", 1, {"count": 1}),
		_report("lamp2", "d", "lamplighter", 2, {"count": 2}),
		_report("dow1", "e", "dowser", 1, {"group": ["a", "b"], "yes": true, "block": "market"}),
		_report("see1", "f", "seer", 1, {"pair": ["b", "g"], "yes": false}),
	]
	_run_case(
		"lamplighter+dowser+seer personal",
		v, c3, {"self": "a", "own_role": "archivist", "own_outings": {}, "public_roles": {"b": "warden"}},
		{"lamp1": 0.25, "lamp2": 0.2, "dow1": 0.15, "see1": 0.3},
		2
	)

	print("\nTOTAL: %d/%d checks passed" % [checks - fails, checks])
	quit(0 if fails == 0 else 1)
