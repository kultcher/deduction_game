## A good NPC's sighting of themselves on a night they know they spent at home is evidence
## about whoever told it (docs/belief_model.md, Nov 12; Reasoner.direct_checks).
##   - A plain sighting or a Medium's relay is kept in the weighing, not rejected; a Night
##     Watch list is still set aside (Reasoner.direct_checks says why).
##   - Resolve real nights, then deliver the planter's story or the Medium bluff directly.
##     Played relay delivery remains in test_relay_bluff_games and test_own_night_knowledge.
extends SceneTree
const SightingCase = preload("res://tools/fixtures/sighting_case.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const Reasoner = preload("res://workshop/reasoner.gd")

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


func _scenario(kind: String) -> void:
	var found := SightingCase.build(kind, check)
	if found.is_empty():
		return
	var teller = found.teller
	var listener = found.listener
	var relay := kind != "street"
	var label: String = found.label
	var match_card: Callable = found.match_card
	var firsthand := Seeds.recast_firsthand.bind(teller.id)
	var eff := Seeds.cards_effect(found.g, listener.id, [teller.id], match_card, firsthand if relay else Callable())
	print("Effect ", eff)
	if eff.get("dropped", 0) != 1 or not eff.item_with.has(teller.id):
		check(false, label + " expected one weighed night-one sighting")
		return
	var prior := float(eff.item_without.get(teller.id, 0.0))
	var lift := float(eff.item_with[teller.id]) - prior
	print("Night lift: %+.6f log-odds" % lift)
	check(lift > 0, label + " raises suspicion within night one")
	if relay:
		check(eff.without[teller.id] >= 0.0 and eff.with[teller.id] > eff.without[teller.id], label + " raises overall suspicion")
		# Lantern, #911: without Poisoner or Delusional, the relay has no extra honest
		# explanation. Revisit if the judge ever weighs a lie by the dead source itself.
		check(eff.item_recast.has(teller.id) and lift >= float(eff.item_recast[teller.id]) - prior - 0.000001,
			label + " relayer answers for the sighting like a firsthand teller")
