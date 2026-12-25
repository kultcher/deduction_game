## The judge's half of the Gainsayer (experimental; Michael, Dec 24; docs/roles/gainsayer.md):
##   - "X isn't the Demon", from a good teller, lowers the chance X is the Demon, and says nothing of X being a Minion.
##   - "Nobody is S" lowers the chance the burden in play is S, except where the teller is the Delusional one.
##   - The Minion fact cuts no town: towns don't hold which Minion roles were dealt.
## The view is a real listener's, at a real meeting; the readings are set on top, from the real holder, about the living.
##   godot --headless --path . --script res://tools/test_gainsayer_judge.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Solver = preload("res://workshop/solver.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Caches = preload("res://workshop/caches.gd")
const Test = preload("res://tools/test_gainsayer.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	_run()
	print("Gainsayer, the judge's half: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


func _run() -> void:
	# Setup only: a good Gainsayer alive at the first day's meeting, and another good soul with a judged view.
	var f: Dictionary = Seeds.search(1, func(g):
		var gs = g.w.living_with_role("gainsayer")
		if gs == null or gs.is_evil():
			return {}
		for l in g.w.living_good():
			var pl: Dictionary = g._workshop_plans.get(l.id + ":good", {})
			# A listener with no burden of their own, and nobody has claimed one yet, so they are still unsure which is in play.
			if l != gs and l.secret_mod == "" and pl.has("prepared") and not pl.prepared.view.cards.any(func(c): return str(c.get("kind", "")) == "secret_claim"):
				return {"gs": gs.id, "l": l.id}
		return {}, 7, Seeds.SEEDS_FROM, 30, Test.dealt_from)
	check(not f.is_empty(), "a deal with a living Gainsayer and a listener")
	if f.is_empty():
		return
	var plan: Dictionary = f.g._workshop_plans[f.l + ":good"]
	var view: Dictionary = plan.prepared.view.duplicate(true)
	var others: Array = view.people.filter(func(p): return p.alive and p.id != f.gs and p.id != f.l)
	var secrets: Array = f.g.w.case_script.secrets
	check(others.size() >= 2 and secrets.size() >= 2, "two others to name, and two burdens")
	if others.size() < 2 or secrets.size() < 2:
		return
	var x: String = others[0].id
	var y: String = others[1].id
	var report := func(id: String, person: String, secret: String, minion: String) -> Dictionary:
		return {"id": id, "fact_id": id, "kind": "report", "source": f.gs, "role": "gainsayer",
			"data": {"minion": minion, "secret": secret, "person": person}, "night": 0,
			"observed_at": {"day": 0, "phase": "night"}, "reported_at": {"day": 1, "phase": "evening"}, "text": id}
	var base: Array = view.cards.filter(func(c): return str(c.get("source", "")) != f.gs)
	var weigh := func(card: Dictionary) -> PackedFloat64Array:
		Caches.clear_all()
		var v: Dictionary = view.duplicate(true)
		v.cards = base + [card]
		v["live_activity"] = true
		var q: Dictionary = Solver.empty_case()
		q.cards = [card.id]
		q.conclusion = {"type": "evil", "target": x, "at": v.get("alignment_epoch", "")}
		CaseEval.capture_worlds = true
		CaseEval.captured = []
		CaseEval.evaluate(v, q, plan.prepared.listener)
		CaseEval.capture_worlds = false
		var out: PackedFloat64Array = CaseEval.captured[-1].worlds if not CaseEval.captured.is_empty() else PackedFloat64Array()
		CaseEval.captured = []
		return out
	var towns: Array = Solver.universe(view)
	check(not towns.is_empty() and towns[0].has("demon"), "towns say who the Demon is")
	if towns.is_empty() or not towns[0].has("demon"):
		return
	var xi: int = Solver.person_index(view, x)
	var tb: int = 1 << Solver.person_index(view, f.gs)
	var chance := func(w: PackedFloat64Array, hit: Callable) -> float:
		var all: float = 0.0
		var got: float = 0.0
		for i in range(mini(towns.size(), w.size())):
			# The teller good and sound: not evil, and not the Delusional one (a Delusional Gainsayer's reading is broken,
			# so "nobody is Delusional" rightly leaves the towns where the teller is).
			if int(towns[i].evil) & tb != 0 or (str(towns[i].modifier) == "delusional" and int(towns[i].holders) & tb != 0):
				continue
			all += w[i]
			got += w[i] if hit.call(towns[i]) else 0.0
		return got / all if all > 0.0 else -1.0
	var demon_x := func(t): return int(t.demon) == xi
	var minion_x := func(t): return int(t.evil) & (1 << xi) != 0 and int(t.demon) != xi
	# The person fact alone.
	var names_x: PackedFloat64Array = weigh.call(report.call("x", x, "", ""))
	var names_y: PackedFloat64Array = weigh.call(report.call("y", y, "", ""))
	check(names_x.size() == towns.size() and names_y.size() == towns.size(), "the judge weighed every town")
	print("  teller good and sound: X the Demon %.3f named, %.3f not; X a Minion %.3f, %.3f" %
		[chance.call(names_x, demon_x), chance.call(names_y, demon_x), chance.call(names_x, minion_x), chance.call(names_y, minion_x)])
	check(chance.call(names_x, demon_x) < 0.02 and chance.call(names_y, demon_x) > chance.call(names_x, demon_x), "from a good, sound teller, the person named is all but never the Demon")
	check(chance.call(names_x, minion_x) > 0.0, "but may still be a Minion")
	# The burden fact alone, on a burden the listener thinks possible but isn't sure of (a claimed burden can leave the
	# others with next to no weight, or make itself certain).
	var bare: PackedFloat64Array = weigh.call(report.call("b", y, "", ""))
	var open_s: Array = secrets.filter(func(sk): var c: float = chance.call(bare, func(t): return str(t.modifier) == str(sk)); return c > 0.02 and c < 0.98)
	check(not open_s.is_empty(), "a burden the listener is unsure of")
	if not open_s.is_empty():
		var s0: String = str(open_s[0])
		var is_s0 := func(t): return str(t.modifier) == s0
		var names_s: PackedFloat64Array = weigh.call(report.call("s", "", s0, ""))
		print("  teller good and sound: burden %s %.3f before, %.3f named" % [s0, chance.call(bare, is_s0), chance.call(names_s, is_s0)])
		check(chance.call(names_s, is_s0) < 0.02, "from a good, sound teller, the burden named is all but never the one in play")
	# The Minion fact alone: no town is cut by it.
	var minion_only: PackedFloat64Array = weigh.call(report.call("m", "", "", str(f.g.w.case_script.minions[0])))
	var plain: PackedFloat64Array = weigh.call(report.call("m2", "", "", str(f.g.w.case_script.minions[1])))
	check(minion_only.size() == plain.size() and range(minion_only.size()).all(func(i): return absf(minion_only[i] - plain[i]) < 1e-9), "the Minion fact cuts no town, whichever Minion it names")
