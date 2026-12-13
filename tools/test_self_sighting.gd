## A good NPC's sighting of themselves on a night they know they spent at home is evidence
## about whoever told it (docs/belief_model.md, Nov 12; Reasoner.direct_checks).
##   - A plain sighting or a Medium's relay is kept in the weighing, not rejected; a Night
##     Watch list is still set aside (Reasoner.direct_checks says why).
##   - Resolve real nights, then deliver the planter's story or the Medium bluff directly.
##     test_connections_pairings still covers spontaneous delivery of both in played games.
extends SceneTree
const ScriptDef = preload("res://sim/script_def.gd")

const Seeds = preload("res://tools/fixture_seeds.gd")

const Social = preload("res://sim/social.gd")
const Reasoner = preload("res://workshop/reasoner.gd")
const Mind = preload("res://sim/mind.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	# direct_checks on a constructed case.
	var view: Dictionary = {"cards": [
		{"id": "seen", "kind": "sighting", "source": "c", "subject": "a", "subjects": ["a"], "night": 1, "block": "hill"},
		{"id": "relayed", "kind": "sighting", "source": "d", "subject": "a", "subjects": ["a"], "night": 1, "block": "hill",
			"relay_source": "m", "relay_observed_at": {"day": 2, "phase": "night"}},
		{"id": "nw", "kind": "report", "role": "nightwatch", "source": "e", "night": 1, "data": {"block": "hill", "seen": ["a"]}}]}
	var case_data: Dictionary = {"cards": ["seen", "relayed", "nw"], "conclusion": {"type": "evil", "target": "c", "at": "Original alignment"},
		"positions": {}, "answers": {}, "temporal_positions": []}
	var knowledge: Dictionary = {"self": "a", "good": ["a"], "own_outings": {"1": false}, "own_reports": []}
	var res: Dictionary = Reasoner.direct_checks(view, case_data, knowledge)
	check(not "seen" in res.rejected, "a sighting of me on a night I was home is kept")
	# Since #273, on a view the live movement model reads, a list that could be broken (a
	# Poisoner possible, as here) is kept and mixed as sound or broken as a whole
	# (LiveActivity._list_mix). Where it can't be mixed (no live movement model, or the mix
	# off) it is still set aside, and SourceDoubt voids its night.
	check("nw" in res.rejected, "a Night Watch's list naming me on a night I was home is set aside where nothing mixes it (no live movement model)")
	var live: Dictionary = view.duplicate(true)
	live["live_activity"] = true
	check(not "nw" in Reasoner.direct_checks(live, case_data, knowledge).rejected, "and kept where the live movement model weighs it as a whole (#273)")
	var SourceDoubt = preload("res://workshop/source_doubt.gd")
	var was_mix: bool = SourceDoubt.list_mix_enabled
	SourceDoubt.list_mix_enabled = false
	check("nw" in Reasoner.direct_checks(live, case_data, knowledge).rejected, "and set aside there too with the mix off")
	SourceDoubt.list_mix_enabled = was_mix
	check(not "relayed" in res.rejected, "a Medium's relay naming me on that night is kept (its relayer may be the liar)")
	check(res.objections.size() == 3, "all three still raise an objection for dialogue (%d)" % res.objections.size())
	knowledge.own_outings["1"] = true
	check(Reasoner.direct_checks(view, case_data, knowledge).objections.is_empty(), "no objection when I really was out")

	for kind in ["street", "relay", "relay_face"]:
		_scenario(kind)
	print("Self-sighting: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


# Search only for prerequisites, never for a favourable judgement. Skip day conversations
# and meetings. The world runs the real night actions, moves, kills and evil planning.
func _scenario(kind: String) -> void:
	var relay := kind != "street"
	var face := kind == "relay_face"
	var script_for_case := func():
		var sc = ScriptDef.default_script()
		sc.forced_bluffs = ["medium"] if relay else ["lamplighter", "warden"]
		if relay:
			# Isolate relayer accountability. No honest broken Medium route on this script.
			sc.minions.erase("poisoner")
			sc.secrets.erase("delusional")
			if not face:
				sc.minions.erase("changeling")
		return sc
	var problems: Array = script_for_case.call().check(7).errors
	if not problems.is_empty():
		check(false, "%s illegal script: %s" % [kind, problems])
		return
	var found := Seeds.search_deal(func(g): return _prepare(g.w, relay), 7, Seeds.SEEDS_FROM, 12, script_for_case)
	if found.is_empty():
		check(false, "%s setup exhausted 12 deals from %d" % [kind, Seeds.SEEDS_FROM])
		return
	var w = found.g.w
	var teller = found.teller
	var listener = found.listener
	var label := "%s seed %d (%d deals), %s to %s" % [kind, found.seed, found.seed - Seeds.SEEDS_FROM + 1, teller.id, listener.id]
	print(label)
	if relay:
		check(w.evil_plan.bluffs.get(teller.id) == "medium", label + " planned bluff")
		check(("changeling" in w.case_script.minions) == face, label + " script")
		# Inject only the hearing. The evil plan produced the actual entry on night two.
		Mind.apply_info(w, listener, teller, found.entry, Mind.heard_weight(listener, teller))
	else:
		# No meeting ran. Inject the planter's own planned claim so it can tell a
		# street story, then ask the same eligibility check the meeting uses.
		var bluff: String = w.evil_plan.bluffs.get(teller.id, "")
		if bluff == "" or Seeds.inject_claim(teller, bluff) != "" or not Seeds.Evil.street_story_fits(teller, found.entry):
			check(false, label + " illegal street story for " + bluff)
			return
		var report := Mind.sighting_report(w, teller, found.entry, 1)
		Social.deliver_public_sighting(w, teller, report.fact)
	var match_card := func(c):
		return c.kind == "sighting" and str(c.get("relay_source" if relay else "source", "")) == teller.id \
			and listener.id in c.get("subjects", [c.get("subject", "")]) and Seeds._night_of(c) == 1
	var firsthand := Seeds.recast_firsthand.bind(teller.id)
	var eff := Seeds.cards_effect(found.g, listener.id, [teller.id], match_card, firsthand if relay else Callable())
	print("Effect ", eff)
	if eff.get("dropped", 0) != 1 or not eff.item_with.has(teller.id):
		check(false, label + " expected one weighed night-one sighting")
		return
	var prior := float(eff.item_without.get(teller.id, 0.0))
	var lift := float(eff.item_with[teller.id]) - prior
	check(lift > 0, label + " raises suspicion within night one")
	if relay:
		check(eff.without[teller.id] >= 0.0 and eff.with[teller.id] > eff.without[teller.id], label + " raises overall suspicion")
		check(eff.item_recast.has(teller.id) and lift >= float(eff.item_recast[teller.id]) - prior - 0.000001,
			label + " relayer answers for the sighting like a firsthand teller")


func _prepare(w, relay: bool) -> Dictionary:
	for i in range(2 if relay else 1):
		w.resolve_night()
		if w.game_over:
			return {}
		w.start_new_day()
	if not relay:
		var sight: Dictionary = w.evil_plan.get("planter_sighting", {})
		if sight.get("how") == "street" and sight.day == 1:
			return _home_case(w, w.by_id[w.evil_plan.daily_planter], sight, sight)
	else:
		for n in w.evil_team():
			for e in n.info_log:
				if e.role == "medium" and e.get("fake", false) and e.day == 2:
					var item: Dictionary = e.data.item
					if item.type == "sighting" and item.night == 1:
						return _home_case(w, n, item, e)
	return {}


func _home_case(w, teller, sight: Dictionary, entry: Dictionary) -> Dictionary:
	var listener = w.by_id[sight.who]
	if not teller.is_evil() or not teller.alive or not listener.alive or listener.is_evil() or listener.home_block == sight.block:
		return {}
	if not str(listener.history.get(w.time_key(1, 3), "")).begins_with("home:") or Seeds.was_out(w, listener, 1):
		return {}
	return {"teller": teller, "listener": listener, "entry": entry}
