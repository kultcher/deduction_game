## Pure aggregate fixtures deliberately exercise exact ties and reversals without
## depending on a deal. test_influence_record exercises the actual scoring path.
extends SceneTree

const Attr = preload("res://game/influence_attribution.gd")
const Record = preload("res://game/influence_record.gd")
var failed := 0


func check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		failed += 1


func ballot(name: String, votes: int, rows: Dictionary) -> Dictionary:
	return {"nominee": name, "count": votes, "threshold": 3, "eligible": rows.keys(),
		"player_yes": false, "evil": true, "comparisons": rows}


func _init() -> void:
	var routes := {
		"two cases": ["case:1", "case:2"],
		"group": ["case:direct:3", "testimony:workshop:tell:direct:3:a"],
		"gossip": ["share:relayed-case:1>a"],
		"confirmed": ["case:1", "reading:info:seer"],
		"own": ["learned", "share:relayed-case:1>a"],
		"public": ["public"], "unknown": [], "unfamiliar": ["other"]
	}
	check(Attr.Evidence.exclusive(routes) == ["two cases", "group", "gossip"],
		"player routes count together, independent or unknown routes keep the fact")
	routes.gossip.append("testimony:heard:report")
	check("gossip" not in Attr.Evidence.exclusive(routes), "later independent testimony keeps a relayed card")
	var word := Attr.Evidence.Shared.player_word_id("a", "marked")
	var original := ["reading", "sighting"]
	check(Attr.Evidence.facts_match(original, [word], original)
		and Attr.Evidence.facts_match(original, [word, "sighting"], ["reading"]),
		"synthetic Marked words are removed separately from ledger facts")
	check(not Attr.Evidence.facts_match(original, [word], ["reading"])
		and not Attr.Evidence.facts_match(original, ["sighting"], [word])
		and not Attr.Evidence.facts_match(original, [word], ["reading", "reading"]),
		"missing, substituted and duplicate facts still invalidate the comparison")
	var w := {"day": 1}
	var log := Record.new()
	var yes := {"known": true, "changed": true, "actual": true, "without": false, "margin": -0.025, "neutral_margin": 0.01}
	var no := {"known": true, "changed": true, "actual": false, "without": true, "margin": 0.08, "neutral_margin": 0.08}
	log.add(w, "ballot", ballot("a", 3, {"x": yes}))
	log.resolution(w, "a", {})
	var result := log.summarize()
	check(result.votes.size() == 1 and result.votes[0].correct and not result.votes[0].with_player
		and result.votes[0].band == "tipped" and result.votes[0].source == "belief", "case can sway a vote against the player's later hand")
	check(result.decisive.actual == "a" and result.decisive.alternative == "", "supplied the last vote")
	w.day = 2
	log.add(w, "ballot", ballot("b", 2, {"x": no}))
	log.resolution(w, "", {})
	result = log.summarize()
	check(result.votes[1].band == "held_back" and result.votes[1].source == "hand" and not result.votes[1].correct
		and result.decisive.alternative == "b", "latest decisive intervention spared evil")
	check(Attr.recount([ballot("a", 4, {"x": yes}), ballot("b", 3, {})]) == "", "recount can tie")
	check(Attr.recount([ballot("a", 4, {"x": yes}), ballot("b", 3, {}), ballot("c", 4, {})]) == "c",
		"a later hand must beat the earlier tie")
	log.add(w, "ballot", ballot("c", 3, {"x": yes, "y": {"known": false}}))
	log.resolution(w, "c", {})
	check(log.summarize().unknown == 1 and log.summarize().decisive.alternative == "b", "unknown voter suppresses decisive credit")
	log.add(w, "ballot", ballot("c", 3, {"x": yes}))
	log.resolution(w, "c", {"martyr": "d", "saved": "c"})
	check(log.summarize().decisive.alternative == "b", "no execution credit for a substituted hanging")
	log = Record.new()
	var move := {"subject": "a", "listener": "x", "before": 0.3, "after": 0.24, "evil": false, "claim": "good"}
	log.add(w, "presentation", move)
	move.after = 0.1
	log.add(w, "answer", {"listener": "x", "moves": [move]})
	move.after = 0.32
	log.add(w, "presentation", move)
	w.day = 3
	move.after = 0.42
	log.add(w, "presentation", move)
	result = log.summarize()
	check(result.people == 1 and result.movements.size() == 2 and result.movements[0].source == "answer"
		and result.movements[0].band == "won_over" and result.movements[0].correct,
		"largest absolute move per listener, subject and day, including a private defence")
	check(result.movements[1].backfired and not result.movements[1].correct, "backfire preserves actual direction")
	w.day = 4
	log.add(w, "answer", {"listener": "x", "moves": [move], "disclosed": true})
	check(log.summarize().movements.size() == 2, "combined disclosure cannot generate an answer-only claim")
	var cx := {"baseline": {"a": 0.5, "b": 0.5}, "prior": {"a": 0.5, "b": 0.5},
		"items": [{"cards": ["x"], "lean": {"a": 0.6}}], "core": {"lean": {}, "proved": {}},
		"withheld": {"lean": {}}, "spared": {"lean": {}}, "cases": {"entries": [
		{"presenter": "player", "lean": {"a": 0.7}}, {"presenter": "npc", "lean": {"b": 0.1}}]}}
	var state := {"day": 1, "cases": [{"presenter": "player", "cards": ["x"], "lift_cat": "strong"}],
		"words": {"a": {"day": 1, "push": 0.5}}}
	var reduced := Attr.posterior(cx, state, {"trust": 1.0}, true)
	var full := Attr.posterior(cx, state, {"trust": 1.0}, false)
	var only_words := Attr.posterior(cx, {"day": 1, "words": state.words}, {"trust": 1.0}, false)
	var only_lift := Attr.posterior(cx, {"day": 1, "cases": state.cases}, {}, false)
	var only_push := Attr.posterior(cx, {}, {}, false)
	check(only_words.a > only_push.a and only_lift.a > only_push.a and only_push.a > reduced.a,
		"word, badge lift and stored push each have an independent effect")
	check(full.a > reduced.a and reduced.a > 0.5, "removing case and answer preserves the original evidence")
	cx.cases.entries.pop_front()
	check(Attr.posterior(cx, {}, {}, false) == reduced, "NPC case push survives the comparison")
	quit(1 if failed else 0)
