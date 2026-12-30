## A faint clue isn't given as if it were the cause (playtest 80217, note 7: Odette nominated Edda over a Clerk's reading when a Dowser's readings, which
## never name Edda, had done it). Where one of the judge's groups did more against someone than everything a person can name put together, they say it's
## everything taken together first, and the clue after it.
##   - the rule, on results built by hand: these are the shapes of a refresh's result, not a game's;
##   - in town, over a fixed cohort (10-person towns 100000 to 100005, played passively to the day-3 meeting): for every suspect a good soul gives reasons
##     about, the general line leads exactly where the rule says so. Looked at with the faint share at 1, so there are enough lists where it applies;
##     as in play, no reason that did a fifth of it or more is put second.
##   godot --headless --path . --script res://tools/test_outweighed_reason.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const RA = preload("res://workshop/reason_attribution.gd")
const Tuning = preload("res://sim/tuning.gd")
const TOWNS = 6
const LINE = "the reports considered together point toward them"

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	_rule()
	_in_town()
	print("A faint clue isn't given as the cause: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


func _item(key: String, cards: Array, on_edda: float, kind: String = "card") -> Dictionary:
	return {"key": key, "kind": kind, "cards": cards, "lean": {"edda": on_edda}}


func _rule() -> void:
	var clerk: Array = [{"card_id": "clerk", "root_ids": ["clerk"], "contrib": 0.05}]
	var result: Dictionary = {"items": [_item("d", ["dowser1", "dowser2"], 0.99), _item("c", ["clerk"], 0.23)], "core": {}}
	check(RA.outweighed_by(clerk, result, "edda") == ["dowser1", "dowser2"], "the readings that did it outweigh the faint one that names them")
	check(RA.outweighed_by([{"card_id": "dowser2", "root_ids": []}], result, "edda").is_empty(), "a reason that rests on them isn't outweighed")
	check(RA.outweighed_by(clerk, {"items": [_item("d", ["dowser1"], 0.2), _item("c", ["clerk"], 0.23)], "core": {}}, "edda").is_empty(), "nor is the strongest thing against them")
	check(RA.outweighed_by(clerk + [{"card_id": "seen", "root_ids": []}], {"items": [_item("d", ["dowser1"], 0.4), _item("c", ["clerk"], 0.23), _item("s", ["seen"], 0.23)], "core": {}}, "edda").is_empty(), "nor two reasons that together did more")
	check(RA.outweighed_by(clerk, {"items": [_item("d", ["dowser1"], -0.9), _item("c", ["clerk"], 0.23)], "core": {}}, "edda").is_empty(), "what speaks for them doesn't count")
	check(RA.outweighed_by(clerk, {"items": [_item("day", ["seen"], 0.9, "day"), _item("c", ["clerk"], 0.23)], "core": {}}, "edda").is_empty(), "a day's sightings are counted with their night")
	check(RA.outweighed_by(clerk, {"items": [_item("d", ["dowser1"], 0.5), _item("c", ["clerk"], 0.23)], "core": {"seed": [], "members": ["c"], "firsthand": [], "lean": {"edda": 0.4}}}, "edda").is_empty(), "a clue tied to what they know for themselves counts with it")
	var held: Array = [clerk[0].merged({"outweighed_by": ["dowser1", "dowser2"]})]
	var said: Dictionary = {"edda": held.duplicate(true)}
	RA.append_elimination_fallbacks(said, {"edda": 0.29}, {}, ["clerk"], {"cards": [{"id": "clerk", "kind": "report"}]}, "odette")
	check(said.edda.size() == 2 and said.edda[0].why_public == LINE and said.edda[1].card_id == "clerk", "they say it's everything together, then the clue")
	check(float(said.edda[0].contrib) > 0.05 and said.edda[0].root_ids == ["dowser1", "dowser2"], "it leads, and rests on what did it")
	said = {"edda": held.duplicate(true)}
	RA.append_elimination_fallbacks(said, {"edda": 0.2}, {}, ["clerk"], {"cards": [{"id": "clerk", "kind": "report"}]}, "odette")
	check(said.edda.size() == 1, "one that did a quarter of it isn't faint, so it still leads")
	said = {"edda": clerk.duplicate(true)}
	RA.append_elimination_fallbacks(said, {"edda": 0.4}, {}, ["clerk"], {"cards": [{"id": "clerk", "kind": "report"}]}, "odette")
	check(said.edda.size() == 1, "a clue nothing outweighs stands alone, as before")
	# What's left when two clues each settle it: how they carried themselves (seed 300007, Isobel on Desmond).
	var manner: Dictionary = {"card_id": "workshop:circ:x", "channel": "circumstantial", "contrib": 0.015}
	for clues in [0.4, 0.01]:
		said = {"edda": [manner.duplicate()]}
		RA.append_elimination_fallbacks(said, {"edda": clues}, {}, ["clerk"], {"cards": [{"id": "clerk", "kind": "report"}]}, "odette")
		check((said.edda[0].channel == "elimination") == (clues > 0.1) and said.edda[-1].channel == "circumstantial", "how they carried themselves %s" % ("comes after the clues that did more" if clues > 0.1 else "is the reason when the clues did little"))


func _in_town() -> void:
	var told := 0
	var led := 0
	var wrong: Array = []
	var pushed_back: Array = []
	for s in range(Seeds.SEEDS_FROM, Seeds.SEEDS_FROM + TOWNS):
		var g = Seeds.play_to_meeting(s, 3, 10)
		if g == null:
			continue
		for n in g.w.living_good():
			for share in [1.0, Tuning.Workshop.REASON_FAINT_SHARE]:
				RA.faint_share = share
				g.w.workshop_refresh.call(n)
				g.w.workshop_reasons.call(n)
				var result: Dictionary = g._workshop_evaluations.get(n.id + ":good", {}).get("proposal", {}).get("connections", {})
				for t in n.workshop_state.get("reasons", {}):
					var list: Array = n.workshop_state.reasons[t]
					var named: Array = list.filter(func(r): return not str(r.channel) in ["elimination", "circumstantial"])
					if named.is_empty():
						continue
					var first: bool = str(list[0].channel) == "elimination"
					if share < 1.0:
						if first and float(list[1].contrib) >= share * float(list[0].contrib):
							pushed_back.append("%d %s on %s" % [s, n.id, t])
						continue
					told += 1
					led += int(first)
					if first and RA.outweighed_by(named, result, t).is_empty():
						wrong.append("%d %s on %s" % [s, n.id, t])
	RA.faint_share = Tuning.Workshop.REASON_FAINT_SHARE
	print("  %d lists of reasons, %d led by the general line with the share at 1" % [told, led])
	check(told > 0 and led > 0 and led < told, "some lead with the general line, and some with a clue")
	check(wrong.is_empty(), "it leads only where something they can't name did more (%s)" % ", ".join(PackedStringArray(wrong.slice(0, 5))))
	check(pushed_back.is_empty(), "in play, only a faint reason comes second (%s)" % ", ".join(PackedStringArray(pushed_back.slice(0, 5))))
