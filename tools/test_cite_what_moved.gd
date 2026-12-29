## People can say what moved them most (Michael, Dec 28: "Build and measure"; playtest 69657, where Finnegan couldn't cite the reading that had turned them
## against Greta). For each suspect they can draw on the clues that weighed most as well as what they attend to, but give reasons from no more cards than
## they attend to.
## Checked over a fixed cohort: 7-person towns 100000 to 100007, played passively to the day-2 meeting. Each good soul's reasons are worked out twice from
## the same belief, with ReasonAttribution.cite_what_moved on and off, so nothing but that differs.
## Expected: the limit holds, and what they attend to is left alone; the heaviest clue about a suspect is always one they can draw on; nobody with
## something to say is left with nothing (playtest 90566, Day 4); and in some town someone gives their heaviest clue who couldn't before.
##   godot --headless --path . --script res://tools/test_cite_what_moved.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const RA = preload("res://workshop/reason_attribution.gd")
const Reasoner = preload("res://workshop/reasoner.gd")
const TOWNS = 8

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	var minds := 0
	var accusations := 0
	var stated := {true: 0, false: 0}
	var only_with := 0
	var over: Array = []
	var touched: Array = []
	var missing: Array = []
	var silenced: Array = []
	for s in range(Seeds.SEEDS_FROM, Seeds.SEEDS_FROM + TOWNS):
		var g = Seeds.play_to_meeting(s, 2)
		if g == null:
			continue
		for n in g.w.living_good():
			g.w.workshop_refresh.call(n)
			var ins: Array = g._workshop_reason_ctx.get(n.id + ":good", {}).get("rctx", {}).get("inputs", [])
			if ins.size() < 10 or not ins[9].get("result", {}).has("items"):
				continue
			minds += 1
			var before: Array = ins[2].map(func(c): return c.id)
			var considered: Array = n.workshop_state.get("reasoning", {}).get("considered", []).duplicate()
			var said := {}
			for on in [true, false]:
				RA.cite_what_moved = on
				said[on] = RA.attribute_refresh(ins[0], ins[1], ins[2], ins[3], ins[4], ins[5], ins[6], ins[7], ins[8], ins[9])
			RA.cite_what_moved = true
			if ins[2].map(func(c): return c.id) != before or n.workshop_state.get("reasoning", {}).get("considered", []) != considered:
				touched.append("%d %s" % [s, n.id])
			var limited := func(cards: Array) -> Array:
				return cards.filter(func(c): return str(c.get("source", "")) != n.id and not c.get("player_word", false) and not Reasoner.common_knowledge(c))
			for t in said[false]:
				if not said[false][t].is_empty() and said[true].get(t, []).is_empty():
					silenced.append("%d %s on %s" % [s, n.id, t])
			for t in said[true]:
				var weights: Dictionary = RA._weights_on(ins[9].result, t)
				var list: Array = RA._citable(ins[0], ins[1], ins[2], ins[3], ins[9].result, t, n.id, ins[6].get("knowledge", {}).get("own_reports", []))
				var used := {}
				for r in said[true][t]:
					for id in [r.get("card_id", "")] + r.get("root_ids", []):
						if limited.call(ins[3]).any(func(c): return str(c.id) == str(id)):
							used[str(id)] = true
				if used.size() > limited.call(ins[2]).size():
					over.append("%d %s on %s: %d of %d" % [s, n.id, t, used.size(), limited.call(ins[2]).size()])
				var about: Array = limited.call(ins[3]).filter(func(c): return str(c.kind) in ["report", "claim", "sighting", "trace"] and not c.get("quoted", false) \
					and float(weights.get(c.id, 0.0)) > 0.0 and (t in RA._mentions(c) or str(c.get("source", "")) == t))
				if about.is_empty():
					continue
				about.sort_custom(func(a, b): return weights[a.id] > weights[b.id] if not is_equal_approx(weights[a.id], weights[b.id]) else str(a.id) < str(b.id))
				accusations += 1
				var top: String = about[0].id
				if limited.call(ins[2]).size() >= 4 and not list.any(func(c): return c.id == top):
					missing.append("%d %s on %s" % [s, n.id, t])
				var has := {}
				for on in [true, false]:
					has[on] = said[on].get(t, []).any(func(r): return str(r.get("card_id", "")) == top or top in r.get("root_ids", []))
					stated[on] += int(has[on])
				only_with += int(has[true] and not has[false])
	print("  %d minds, %d accusations with a clue about the suspect: the heaviest stated %d times, %d without the list; %d only with it" % [minds, accusations, stated[true], stated[false], only_with])
	check(minds > 0 and accusations > 0, "good souls who suspect someone on a clue about them (%d)" % accusations)
	check(over.is_empty(), "nobody gives reasons from more cards than they attend to %s" % str(over.slice(0, 3)))
	check(silenced.is_empty(), "nobody with something to say is left with nothing %s" % str(silenced.slice(0, 3)))
	check(touched.is_empty(), "what they attend to is left as it was %s" % str(touched.slice(0, 3)))
	check(missing.is_empty(), "the heaviest clue about a suspect is one they can draw on %s" % str(missing.slice(0, 3)))
	check(stated[true] >= stated[false] and only_with > 0, "and some say it who couldn't before")
	print("Cite what moved: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
