## Passing on hides the source (Michael, Nov 28): the belief model's side. One relayer's unnamed
## accounts stay separate items, since they may come from different readers; and one passed on
## in private counts in full (its ledger weight carries the hearsay discount), while one told
## at the meeting stays at RELAY_WEIGHT.
##   godot --headless --path . --script res://tools/test_anonymous_relay_model.gd
extends SceneTree
const GamePresentation = preload("res://game/game_presentation.gd")
const Game = preload("res://game/game.gd")
const Shared = preload("res://workshop/shared_ledger.gd")
const Assess = preload("res://workshop/live_assessment.gd")
const Connections = preload("res://workshop/connections.gd")
const C = preload("res://sim/content.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	var g = Game.new()
	g.new_case(692, 10)
	g.w.dlog.detailed = false
	var goods: Array = g.w.living_good()
	var listener = goods[0]
	var original = goods[1]
	var teller = goods[2]
	var seen = goods[3]
	var snapshot: Dictionary = GamePresentation.workshop_snapshot(g, [], listener.id)
	# A reading passed on in private keeps its hearsay weight in the ledger and counts in full
	# here; one told at the meeting stays at RELAY_WEIGHT (Michael, Nov 28: hearsay unchanged).
	var rd: Dictionary = Shared.Evidence.normalize_card({"kind": "info", "source": original.id, "role": "surveyor", "day": 0, "phase": 3, "data": {"count": 2}, "text": "", "anonymous": true, "via": teller.id, "hearing": "private"})
	var rcard: Dictionary = Assess.testimony_card(rd, snapshot)
	check(str(rd.source) == "" and rcard.get("private_relay", false) and rcard.get("testimony_only", false) and str(rcard.source) == teller.id,
		"a privately passed-on reading is the relayer's account, marked private")
	var md: Dictionary = Shared.Evidence.normalize_card({"kind": "info", "source": original.id, "role": "surveyor", "day": 0, "phase": 3, "data": {"count": 2}, "text": "", "anonymous": true, "via": teller.id})
	check(not Assess.testimony_card(md, snapshot).get("private_relay", false), "one told at the meeting isn't")
	# Reliability: full for the private one, even when the listener doubts the relayer's own
	# gift that night; RELAY_WEIGHT for the meeting one (Codex on #599).
	var mcard: Dictionary = Assess.testimony_card(md, snapshot)
	var snap_d: Dictionary = snapshot.duplicate(true)
	snap_d.listener["source_doubt"] = {"%s:0" % teller.id: 0.9}
	var rel: Dictionary = Assess._listener(snap_d, [rcard, mcard]).reading_reliability
	check(absf(float(rel.get(rcard.id, -1.0)) - 1.0) < 1e-9 and absf(float(rel.get(mcard.id, -1.0)) - Assess.C.RELAY_WEIGHT) < 1e-9,
		"doubt of the relayer's own gift leaves its accounts alone: private %.3f, meeting %.3f" % [float(rel.get(rcard.id, -1.0)), float(rel.get(mcard.id, -1.0))])
	# A teller discredited outright (":*": caught lying, proved evil) discredits its accounts:
	# at the listener and in the doubt pass, a sighting's hearing weight with them (Nov 28).
	var snap_x: Dictionary = snapshot.duplicate(true)
	snap_x.listener["source_doubt"] = {"%s:*" % teller.id: 1.0}
	var rel_x: Dictionary = Assess._listener(snap_x, [rcard, mcard]).reading_reliability
	check(float(rel_x.get(rcard.id, -1.0)) == 1.0 and float(rel_x.get(mcard.id, -1.0)) == Assess.C.RELAY_WEIGHT, "the listener's preparation carries no teller doubt (the doubt pass applies it once)")
	var rplan: Dictionary = {"input": {"listener": {"source_doubt": {"%s:*" % teller.id: 0.5}}},
		"prepared": {"listener": {"suspicion": {}, "reading_reliability": {rcard.id: 0.3}}, "view": {"cards": [rcard]}}}
	var radj: Dictionary = Shared._doubt_adjusted(rplan, {}, {"%s:*" % teller.id: 0.5}, {})
	check(absf(float(radj.listener.reading_reliability[rcard.id]) - 0.15) < 1e-9, "a half-discredited teller halves its account once, route cap and all (%.3f)" % float(radj.listener.reading_reliability[rcard.id]))
	var radj1: Dictionary = Shared._doubt_adjusted(rplan, {}, {"%s:*" % teller.id: 1.0}, {})
	check(float(radj1.listener.reading_reliability[rcard.id]) == 0.0, "a teller caught lying counts for nothing in its accounts")
	var sight: Dictionary = {"id": "s_anon", "kind": "sighting", "source": teller.id, "testimony_only": true, "hearing_weight": 0.4, "observed_at": {"day": 1, "phase": "night"}}
	var plan: Dictionary = {"input": {"listener": {"source_doubt": {}}},
		"prepared": {"listener": {"suspicion": {}, "reading_reliability": {}}, "view": {"cards": [sight]}}}
	var adj: Dictionary = Shared._doubt_adjusted(plan, {}, {"%s:*" % teller.id: 1.0}, {})
	var adj_n: Dictionary = Shared._doubt_adjusted(plan, {}, {"%s:1" % teller.id: 0.9}, {})
	var priv_s: Dictionary = {"id": "s_priv", "kind": "sighting", "source": teller.id, "testimony_only": true, "private_relay": true, "observed_at": {"day": 1, "phase": "night"}}
	var pplan: Dictionary = {"input": {"listener": {"source_doubt": {}}},
		"prepared": {"listener": {"suspicion": {}, "reading_reliability": {}}, "view": {"cards": [priv_s]}}}
	check(float(Shared._doubt_adjusted(pplan, {}, {"%s:*" % teller.id: 1.0}, {}).view.cards[0].get("hearing_weight", -1.0)) == 0.0,
		"a privately passed-on sighting (no hearing weight of its own) falls with a discredited teller too")
	var honest_adj: Dictionary = Shared._doubt_adjusted(plan, {}, {"%s:*" % teller.id: 0.6}, {}, {"%s:*" % teller.id: 0.6})
	check(float(honest_adj.view.cards[0].hearing_weight) == 0.4, "an honest-error doubt on all the teller's nights (its own gift turned) leaves its accounts alone")
	# A caught lie stays a caught lie under a stronger honest doubt: derive keeps the dishonest
	# share apart (Codex on #607). Merged doubt 0.8, honest 0.8, dishonest 0.55.
	var both: Dictionary = Shared._doubt_adjusted(plan, {}, {"%s:*" % teller.id: 0.8}, {}, {"%s:*" % teller.id: 0.8}, {"%s:*" % teller.id: 0.55})
	check(absf(float(both.view.cards[0].hearing_weight) - 0.4 * 0.45) < 1e-9, "a caught lie under a stronger honest doubt still discounts the teller's accounts (%.3f)" % float(both.view.cards[0].hearing_weight))
	var Doubt = load("res://workshop/source_doubt.gd")
	check(Doubt.derive({"ready": false}, {}, {"%s:*" % teller.id: 1.0}).get("dishonest", {}).get("%s:*" % teller.id, 0.0) == 1.0,
		"the game's own caught lies (seeded doubt) are dishonesty")
	# A sound Gravedigger account doesn't mark its teller a liar (Codex on #607): only an
	# impossible one (no such hanging, or a proved Revenant named otherwise) does.
	var gd_people: Array = []
	for gid in ["l", "x", "a", "b", "c", "d", "e"]:
		gd_people.append({"id": gid, "name": gid, "home": "square"})
	var gd_card: Dictionary = {"id": "gd", "kind": "report", "source": "x", "role": "gravedigger", "night": 1, "observed_at": {"day": 2, "phase": "morning"}, "data": {"executed": "a", "role": "baker"}}
	var gd_plan: Dictionary = {"ready": true, "input": {"public_events": []}, "owned": {}, "owners": {},
		"prepared": {"view": {"people": gd_people, "cards": [gd_card], "evil_count": 2},
			"listener": {"id": "l", "knowledge": {"self": "l"}, "suspicion": {}, "npc_trust": {}}}}
	var gd_doubt: Dictionary = Doubt.derive(gd_plan)
	check(float(gd_doubt.get("dishonest", {}).get("x:*", 0.0)) == 0.0 and float(gd_doubt.get("pre_eval", {}).get("x:*", 0.0)) == 0.0,
		"a sound Gravedigger account leaves its teller undoubted (dishonest %.2f)" % float(gd_doubt.get("dishonest", {}).get("x:*", 0.0)))
	# A teller caught in a false alibi, then shown good by a trusted Gravedigger: the sincerity
	# cleanup clears its dishonesty with its general doubt (Codex on #607).
	var good_role: String = ""
	for rk in C.ROLES:
		if C.ROLES[rk]["align"] == "good":
			good_role = str(rk)
			break
	var caught_cards: Array = [
		{"id": "seen", "kind": "sighting", "source": "l", "subject": "x", "subjects": ["x"], "night": 1, "block": "docks", "observed_at": {"day": 1, "phase": "night"}},
		{"id": "home", "kind": "alibi", "source": "x", "subject": "x", "subjects": ["x"], "night": 1, "block": "square", "observed_at": {"day": 1, "phase": "night"}, "data": {}}]
	var caught_plan: Dictionary = gd_plan.duplicate(true)
	caught_plan.prepared.view.cards = caught_cards
	var caught_only: Dictionary = Doubt.derive(caught_plan)
	var cleared_plan: Dictionary = gd_plan.duplicate(true)
	cleared_plan.prepared.view.cards = caught_cards + [{"id": "gd2", "kind": "report", "source": "a", "role": "gravedigger", "night": 1, "observed_at": {"day": 2, "phase": "morning"}, "data": {"executed": "x", "role": good_role}}]
	cleared_plan.prepared.listener.npc_trust = {"a": 1.0}
	var cleared: Dictionary = Doubt.derive(cleared_plan)
	check(float(caught_only.get("dishonest", {}).get("x:*", 0.0)) > 0.0 and not cleared.get("dishonest", {}).has("x:*") and not cleared.get("pre_eval", {}).has("x:*"),
		"a caught alibi is dishonesty (%.2f) until a trusted Gravedigger settles the teller good (%s)" % [float(caught_only.get("dishonest", {}).get("x:*", 0.0)), str(cleared.get("dishonest", {}).get("x:*", "cleared"))])
	# A discredited teller's passed-on meeting or evening account falls through its hearing
	# weight, which presence reads (Codex on #607).
	var meet_ok: bool = true
	for mk in ["location", "evening"]:
		var meet: Dictionary = {"id": "m_" + mk, "kind": mk, "source": teller.id, "testimony_only": true, "hearing_weight": 0.4, "observed_at": {"day": 1, "phase": "afternoon"}}
		var mplan: Dictionary = {"input": {"listener": {"source_doubt": {}}},
			"prepared": {"listener": {"suspicion": {}, "reading_reliability": {}}, "view": {"cards": [meet]}}}
		var madj: Dictionary = Shared._doubt_adjusted(mplan, {}, {"%s:*" % teller.id: 1.0}, {}, {}, {"%s:*" % teller.id: 1.0})
		meet_ok = meet_ok and float(madj.view.cards[0].get("hearing_weight", -1.0)) == 0.0
	check(meet_ok, "a discredited teller's passed-on meeting and evening accounts lose their hearing weight")
	check(float(adj.view.cards[0].hearing_weight) == 0.0 and float(adj_n.view.cards[0].hearing_weight) == 0.4,
		"an unnamed sighting falls with a discredited teller (%.2f), not with a night's gift doubt (%.2f)" % [float(adj.view.cards[0].hearing_weight), float(adj_n.view.cards[0].hearing_weight)])
	# One relayer's unnamed accounts of one gift stay separate items; its own readings group.
	var people: Array = snapshot.people
	var mk = func(id: String, testimony: bool, night: int) -> Dictionary:
		var c: Dictionary = {"id": id, "fact_id": id, "kind": "report", "source": teller.id, "role": "seer", "subject": "", "data": {"pair": [original.id, seen.id], "yes": night == 1},
			"night": night, "observed_at": {"day": night, "phase": "night"}}
		if testimony:
			c["testimony_only"] = true
		return c
	var by_id: Dictionary = {"t1": mk.call("t1", true, 1), "t2": mk.call("t2", true, 2), "o1": mk.call("o1", false, 1), "o2": mk.call("o2", false, 2)}
	var it_t: Array = Connections.items(by_id, ["t1", "t2"], people, "row")
	var it_o: Array = Connections.items(by_id, ["o1", "o2"], people, "row")
	check(it_t.size() == 2 and it_t.all(func(i): return i.kind == "card"), "two unnamed accounts from one relayer are two items (%s)" % [it_t.map(func(i): return i.key)])
	check(it_o.size() == 1 and str(it_o[0].key).begins_with("teller:"), "the relayer's own readings of one gift are still judged together")
	_test_relayed_seer_weights_cs_parity()
	print("Anonymous relay model: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)

func _test_relayed_seer_weights_cs_parity() -> void:
	var CaseEval = preload("res://workshop/case_eval.gd")
	var Solver = preload("res://workshop/solver.gd")
	var people: Array = []
	for pid in ["a", "b", "c", "d", "e", "f", "g"]:
		people.append({"id": pid, "name": pid, "home": "square"})
	var view: Dictionary = {
		"people": people,
		"evil_count": 2,
		"live": true,
		"modifiers": ["marked", "delusional"],
		"chronology": {"curse": {"executed": "g", "alive": ["a", "b", "c", "d", "e", "f"], "yes_voters": ["b", "c"], "from": 4, "until": 8}},
	}
	var universe: Array = Solver.universe(view)
	var u_key: String = Solver._universe_key(view)
	var u_handle: int = SolverBackend.get_universe_handle(u_key, universe)
	var rel_cards: Array = [
		{"id": "rs1", "kind": "report", "source": "a", "role": "seer", "testimony_only": true,
			"data": {"pair": ["e", "f"], "yes": true}, "observed_at": {"day": 0, "phase": "night"},
			"reported_at": {"day": 0, "phase": "evening"}},
		{"id": "rs2", "kind": "report", "source": "b", "role": "seer", "testimony_only": true,
			"data": {"pair": ["e", "f"], "yes": false}, "observed_at": {"day": 0, "phase": "night"},
			"reported_at": {"day": 1, "phase": "morning"}},
	]
	var ids: Array = Solver.person_ids(view)
	var all_mask: int = (1 << ids.size()) - 1
	var ref: PackedFloat64Array = PackedFloat64Array()
	ref.resize(universe.size())
	var saw_one := false
	var saw_err := false
	var saw_mid := false
	for wi in range(universe.size()):
		var w_rep: Dictionary = universe[wi]
		var rel_readings: Array = []
		for rc in rel_cards:
			if Solver.source_valid(view, w_rep, rc):
				var p_mask: int = 0
				for person in rc.data.get("pair", []):
					var idx: int = ids.find(person)
					if idx >= 0:
						p_mask |= 1 << idx
				rel_readings.append({"yes": bool(rc.data.yes), "pair": p_mask, "ping": p_mask, "reason": ""})
		var wv: float = 1.0
		if not rel_readings.is_empty():
			var rh_w: float = Solver.Roles._seer_rh_weight(all_mask & ~int(w_rep.evil), int(w_rep.get("demon", -1)), int(w_rep.marked), rel_readings)
			wv = rh_w if rh_w > 0.0 else CaseEval.DEFAULT_ERR
		ref[wi] = wv
		if is_equal_approx(wv, 1.0):
			saw_one = true
		elif is_equal_approx(wv, CaseEval.DEFAULT_ERR):
			saw_err = true
		elif wv > CaseEval.DEFAULT_ERR and wv < 1.0:
			saw_mid = true
	var cs_handle_full: PackedFloat64Array = CaseEval._relayed_seer_weights_cs(view, [], rel_cards, u_handle, PackedInt32Array())
	var cs_fallback: PackedFloat64Array = CaseEval._relayed_seer_weights_cs(view, universe, rel_cards, -1, PackedInt32Array())
	var sub_idx := PackedInt32Array([0, 7, 19, universe.size() - 1])
	var cs_sub: PackedFloat64Array = CaseEval._relayed_seer_weights_cs(view, [], rel_cards, u_handle, sub_idx)
	var max_diff: float = 0.0
	for wi in range(universe.size()):
		max_diff = maxf(max_diff, absf(ref[wi] - cs_handle_full[wi]))
		max_diff = maxf(max_diff, absf(ref[wi] - cs_fallback[wi]))
	for si in range(sub_idx.size()):
		max_diff = maxf(max_diff, absf(ref[sub_idx[si]] - cs_sub[si]))
	check(max_diff == 0.0 and saw_one and saw_err and saw_mid,
		"C# RelayedSeerWeights matches GDScript at 0 diff across %d worlds (fallback + handle + subset, max_diff=%.12g)" % [universe.size(), max_diff])
