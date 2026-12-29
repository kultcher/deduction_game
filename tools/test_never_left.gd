## "I saw them go in, and I never saw them come out", said of someone who has told of a walk that night (Michael, Dec 24:
## "Suspecting both seems ideal"). An evil witness may have heard the walk claimed and picked this lie because of it, so the
## walker and the witness share the suspicion (LiveActivity._answered_walks). Before, the walker took all of it and the
## witness looked better for the lie.
## How it falls between the two turns on what the listener already thought of them, so the shares are checked on average over the
## first four towns of ten that fit (a fixed cohort from FixtureSeeds.SEEDS_FROM, chosen by setup alone; never empty).
## The view is a real listener's, at a real meeting, with everything the two had said taken out; the walk and the witness's word
## are set on top. The judge reads only the cards, so whether the walk was real isn't its to know.
##   godot --headless --path . --script res://tools/test_never_left.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Solver = preload("res://workshop/solver.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Factors = preload("res://workshop/live_activity_factors.gd")
const Caches = preload("res://workshop/caches.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	_run()
	print("Never left: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


const TOWNS := 4

func _run() -> void:
	# Setup only: a living Night Watch, a neighbour, and a good listener with a judged view.
	var sc := func():
		var s = ScriptDef.default_script()
		s.forced = ["nightwatch"]
		return s
	var pick := func(g):
		var nw = g.w.living_with_role("nightwatch")
		if nw == null:
			return {}
		for m in g.w.living():
			if m == nw or m.home_block != nw.home_block:
				continue
			for l in g.w.living_good():
				if l != nw and l != m and g._workshop_plans.get(l.id + ":good", {}).has("prepared"):
					return {"nw": nw.id, "wit": m.id, "l": l.id}
		return {}
	var from: int = Seeds.SEEDS_FROM
	var rows: Array = []
	for _i in range(TOWNS):
		var f: Dictionary = Seeds.search(2, pick, 10, from, Seeds.SEEDS_FROM + 30 - from, sc)
		if f.is_empty():
			break
		from = int(f.seed) + 1
		rows.append(_town(f, rows.is_empty()))
	check(rows.size() == TOWNS, "%d towns with a living Night Watch, a neighbour and a listener" % rows.size())
	if rows.is_empty():
		return
	var mean := func(k: int) -> float: return rows.reduce(func(a, r): return a + float(r[k]), 0.0) / float(rows.size())
	print("  on average: the walker %.3f -> %.3f, the witness %.3f -> %.3f" % range(4).map(func(k): return mean.call(k)))
	check(mean.call(1) > mean.call(0) + 0.05, "the line still counts against the one who told of a walk")
	check(mean.call(3) > mean.call(2) + 0.05, "and against the witness, who may have made it up")


## [the walker before, after, the witness before, after]
func _town(f: Dictionary, detail: bool) -> Array:
	var plan: Dictionary = f.g._workshop_plans[f.l + ":good"]
	var home: String = str(f.g.w.by_id[f.nw].home_block)
	var away: String = "docks" if home != "docks" else "hill"
	var mine: Array = [f.nw, f.wit]
	var base: Array = plan.prepared.view.cards.filter(func(c): return not str(c.get("source", "")) in mine and int(c.get("night", -1)) != 1 and not mine.any(func(x): return x in c.get("subjects", [])))
	var card := func(id: String, told: String, d: Dictionary) -> Dictionary:
		var c: Dictionary = {"id": id, "fact_id": id, "night": 1, "observed_at": {"day": 1, "phase": "night"}, "reported_at": {"day": 2, "phase": told}, "text": id, "data": {}}
		c.merge(d, true)
		return c
	var list := func(told: String) -> Dictionary: return card.call("list", told, {"kind": "report", "source": f.nw, "role": "nightwatch", "data": {"block": away, "who": f.wit, "out": false}})
	var stay: Dictionary = card.call("stay", "afternoon", {"kind": "alibi", "source": f.wit, "subject": f.nw, "subjects": [f.nw], "block": home})
	var chance := func(extra: Array, who: String, around: Array = base, keep: bool = false) -> float:
		if not keep:
			Caches.clear_all()
		var v: Dictionary = plan.prepared.view.duplicate(true)
		v.cards = around + extra
		v["live_activity"] = true
		var q: Dictionary = Solver.empty_case()
		q.cards = v.cards.map(func(c): return c.id)
		q.conclusion = {"type": "evil", "target": who, "at": v.get("alignment_epoch", "")}
		return float(CaseEval.evaluate(v, q, plan.prepared.listener).get("posterior", -1.0))
	var heard: Dictionary = list.call("morning")
	var walk: Array = [chance.call([heard], f.nw), chance.call([heard], f.wit)]
	var said: Array = [chance.call([heard, stay], f.nw), chance.call([heard, stay], f.wit)]
	print("  seed %d: the walker %.3f -> %.3f, the witness %.3f -> %.3f" % [f.seed, walk[0], said[0], walk[1], said[1]])
	var row: Array = [walk[0], said[0], walk[1], said[1]]
	if not detail:
		return row

	# The witness spoke first, so it wasn't answering a claim: as before.
	var later: Dictionary = list.call("evening")
	var first: Array = [chance.call([later, stay], f.nw), chance.call([later, stay], f.wit)]
	check(first[0] > said[0] and first[1] < said[1], "said before the walk was told, it isn't taken for an answer to it (%.3f, %.3f)" % first)

	# The same cards told in the other order aren't answered from the first reading's caches (review of #1442). Without the cards
	# passed on unnamed, whose times are keyed anyway.
	var named: Array = base.filter(func(c): return not c.get("testimony_only", false))
	chance.call([], f.nw, named)
	var kept: Array = [chance.call([heard, stay], f.nw, named, true), chance.call([later, stay], f.nw, named, true)]
	check(absf(kept[1] - chance.call([later, stay], f.nw, named)) < 1e-12 and kept[1] > kept[0], "who spoke first counts with the caches kept (%.3f, %.3f)" % kept)

	# What counts as an answer.
	var ans := func(cards: Array) -> Dictionary:
		var into: Dictionary = {}
		Factors._answered_walks(cards, into)
		return into
	var key: String = "%s:%s" % [f.nw, f.wit]
	check(ans.call([heard, stay]) == {key: ["list"]}, "the night's account is set aside in pricing the lie")
	var claim: Dictionary = card.call("claim", "morning", {"kind": "claim", "source": f.nw, "role": "nightwatch", "night": -1})
	check(ans.call([claim, stay]).is_empty(), "a claimed gift alone tells of no walk that night")
	check(ans.call([claim, heard, stay]) == {key: ["claim", "list"]}, "with the night's account, the claim goes too")
	var other: Dictionary = list.call("morning")
	other.night = 0
	check(ans.call([other, stay]).is_empty(), "nor does another night's walk")
	other.id = "other"
	check(ans.call([other, heard, stay]) == {key: ["other", "list"]}, "beside that night's account, the other nights' go too: they claim the same gift")
	var owned: Dictionary = card.call("owned", "morning", {"kind": "sighting", "source": f.nw, "subject": f.nw, "subjects": [f.nw], "block": away, "admitted": true})
	check(ans.call([owned, stay]) == {key: ["owned"]}, "an outing they owned to counts as well")
	var relayed: Dictionary = stay.duplicate(true)
	relayed["relay_source"] = f.l
	check(ans.call([heard, relayed]).is_empty(), "a Medium's word from the dead isn't one")
	return row
