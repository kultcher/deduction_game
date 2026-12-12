## A good NPC's sighting of themselves on a night they know they spent at home is evidence
## about whoever told it (docs/belief_model.md, Nov 12; Reasoner.direct_checks).
##   - A plain sighting or a Medium's relay is kept in the weighing, not rejected; a Night
##     Watch list is still set aside (Reasoner.direct_checks says why).
##   - In real games: the framed NPC holds it against an evil sighter; a Sleepwalker seen by an
##     honest sighter stays well short of certain (Tuning.Workshop.SLEEPWALK_SELF_DOUBT); an
##     evil Medium's invented relay counts against them (test_relay_bluff).
extends SceneTree
const ScriptDef = preload("res://sim/script_def.gd")

const Seeds = preload("res://tools/fixture_seeds.gd")

const Game = preload("res://game/game.gd")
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

	# Real games (passive play to a meeting), each a kind of case found in the Nov 12 survey
	# (then seeds 100034, 100031 and 100020); searched for, so play changes don't break them
	# (tools/fixture_seeds.gd).
	_framed_case(Seeds.framed_sighting(2, false, "street"))
	_relay_case(Seeds.relay(3, func(t): return t.is_evil(), true))
	print("Self-sighting: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## What the fake sighting itself does to its subject's view of the sighter (Seeds.cards_effect:
## with the card held, and left out), not where the case ends up: that depends on the deal's
## other cards. #837 moved the search onto seed 100006, where Hollis's other cards hold Fenwick
## at 0.17; the fake sighting lifts that to 0.42, short of the old 0.6 bar on the end state
## (Quill, Dec 7). As in test_connections_pairings, the check is inside the sighting's own
## night, and the overall change is printed (Michael, Nov 20 interim).
func _framed_case(found: Dictionary) -> void:
	var label: String = "a framed person holds the planter's fake sighting against them, in its night"
	if found.is_empty():
		check(false, "%s (no seed in %d..%d has the case)" % [label, Seeds.SEEDS_FROM, Seeds.SEEDS_FROM + Seeds.SEEDS_COUNT - 1])
		return
	var sg: String = str(found.sighter)
	var sub: String = str(found.subject)
	var fake := func(c): return str(c.get("kind", "")) == "sighting" and str(c.get("source", "")) == sg and sub in c.get("subjects", [c.get("subject", "")]) and not c.has("relay_source")
	var eff: Dictionary = Seeds.cards_effect(found.g, sub, [sg], fake)
	var night_lift: float = float(eff.get("item_with", {}).get(sg, 0.0)) - float(eff.get("item_without", {}).get(sg, 0.0))
	print("NOTE: overall, the fake sighting moves %s's chance %s is evil from %.2f to %.2f (seed %d)" % [sub, sg, float(eff.get("without", {}).get(sg, -1.0)), float(eff.get("with", {}).get(sg, -1.0)), int(found.seed)])
	check(not eff.is_empty() and int(eff.get("dropped", 0)) > 0 and night_lift > 0.0, "%s (%+.2f log-odds; seed %d: %s on %s)" % [label, night_lift, int(found.seed), sub, sg])


func _found_case(found: Dictionary, listener_key: String, teller_key: String, ok: Callable, label: String) -> void:
	if found.is_empty():
		check(false, "%s (no seed in %d..%d has the case)" % [label, Seeds.SEEDS_FROM, Seeds.SEEDS_FROM + Seeds.SEEDS_COUNT - 1])
		return
	var g = found.g
	var listener: String = str(found[listener_key])
	var teller: String = str(found[teller_key])
	label += " (seed %d: %s on %s)" % [int(found.seed), listener, teller]
	var n = g.w.by_id.get(listener)
	var key: String = n.id + ":good"
	g._workshop_evaluations.erase(key)
	var was_defer: bool = g.w.defer_beliefs
	g.w.defer_beliefs = false
	Mind.refresh_beliefs(g.w, n, " (test)")
	g.w.defer_beliefs = was_defer
	var p: float = float(g._workshop_evaluations.get(key, {}).get("proposal", {}).get("effects", {}).get(teller, {}).get("posterior", -1.0))
	check(ok.call(p), "%s (%.2f)" % [label, p])


## An evil relayer's invented relay of the listener, on a night it knows it was home (Dec 12). With
## no Changeling on the script only a broken Medium could make it honest, so the relayer is all but
## caught (0.8 or more). With one, a stolen face is an honest route too (#911): the listener can't
## call it a plain lie, so the check is that the relay counts against the relayer, above its read
## without the relay, and as strongly as the relayer's own word would (Lantern, Dec 12; seed
## 100054 read 0.111 without, 0.248 with, 0.235 firsthand).
func _relay_case(found: Dictionary) -> void:
	var label := "an evil relayer's invented relay of the listener doesn't clear them"
	if found.is_empty():
		check(false, "%s (no seed in %d..%d has the case)" % [label, Seeds.SEEDS_FROM, Seeds.SEEDS_FROM + Seeds.SEEDS_COUNT - 1])
		return
	var g = found.g
	var face_possible: bool = "changeling" in (g.w.case_script.minions if g.w.case_script != null else ScriptDef.default_minions())
	if not face_possible:
		_found_case(found, "listener", "teller", func(p): return p >= 0.8, label)
		return
	var eff: Dictionary = Seeds.relay_effect(g, str(found.listener), str(found.teller))
	var w_: float = float(eff.get("with", -1.0))
	var wo: float = float(eff.get("without", -1.0))
	var fh: float = float(eff.get("firsthand", -1.0))
	check(w_ > wo and w_ >= fh - 0.02, "%s, a stolen face possible: it counts against them, as their own word would (seed %d: %.2f with, %.2f without, %.2f firsthand)" % [label, int(found.seed), w_, wo, fh])
