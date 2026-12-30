## The judge's half of the Gainsayer (experimental; Michael, Dec 24; docs/roles/gainsayer.md):
##   - "X isn't the Demon", from a good teller, lowers the chance X is the Demon, and says nothing of X being a Minion.
##   - "Nobody is S" lowers the chance the burden in play is S, except where the teller is the Delusional one.
##   - The Minion fact cuts no town by itself: towns don't hold which Minion roles were dealt. It clashes with a reading that finds that Minion.
##     and with someone's word that they met the Changeling in their own face, as "nobody is S" does with a claim to S (playtest 76676).
##   - It's about the start of the case, so a Scion that rises later makes nothing false.
## The view is a real listener's, at a real meeting; the readings are set on top, from the real holder, about the living.
##   godot --headless --path . --script res://tools/test_gainsayer_judge.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Solver = preload("res://workshop/solver.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Caches = preload("res://workshop/caches.gd")
const History = preload("res://workshop/live_history.gd")
const Roles = preload("res://workshop/role_constraints.gd")
const Test = preload("res://tools/test_gainsayer.gd")
const Connections = preload("res://workshop/connections.gd")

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
	# Nor anyone a rumour the listener has heard names: a real rumour that someone may be Ill-Omened backs their claim to be, whatever the
	# Gainsayer says (the Storyteller chooses whom a rumour names, Michael, Dec 26).
	var rumoured: Array = []
	for c in view.cards:
		if str(c.get("role", "")) == "rumormonger":
			rumoured.append_array(c.get("data", {}).get("pair", []))
	var others: Array = view.people.filter(func(p): return p.alive and p.id != f.gs and p.id != f.l and not p.id in rumoured)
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
	_search_agrees(view, f.gs, x, y, secrets, report)
	_scion(view, x, y, report)
	_archivist(view, f, x, y, report)
	_excuses(view, plan.prepared.listener, f, x, report)


## The Workshop's search asks the same question in GDScript, town by town (Solver._report_holds): it must find every town the
## judge's table does and no other (the review of #1460: it had no case for this gift, so it let every town through).
func _search_agrees(view: Dictionary, gs: String, x: String, y: String, secrets: Array, report: Callable) -> void:
	var towns: Array = Solver.universe(view)
	for spec in [[x, "", ""], ["", str(secrets[0]), ""], ["", str(secrets[1]), ""], [y, str(secrets[1]), "poisoner"]]:
		Caches.clear_all()
		var c: Dictionary = report.call("p", spec[0], spec[1], spec[2])
		var table: PackedByteArray = Solver.report_table(view, c)
		var apart: int = range(towns.size()).filter(func(i): return (table[i] == 1) != Solver._report_holds(view, towns[i], c, {})).size()
		check(table.count(0) > 0 and apart == 0, "the search and the judge agree on %s: %d towns ruled out of %d, %d apart" % [spec, table.count(0), towns.size(), apart])


## A Scion counts until it rises: "the Scion isn't the Demon" was true when it was learned, and stays so.
func _scion(view: Dictionary, x: String, y: String, report: Callable) -> void:
	var xi: int = Solver.person_index(view, x)
	var yi: int = Solver.person_index(view, y)
	var both := func(t): return int(t.demon) == xi and int(t.evil) & (1 << yi) != 0
	var alone := func(t): return int(t.demon) == xi and int(t.evil) & (1 << yi) == 0
	var count := func(scion: bool, which: Callable) -> int:
		Caches.clear_all()
		var v: Dictionary = view.duplicate(true)
		v["script_minions"] = ["poisoner", "changeling"] + (["scion"] if scion else [])
		v.timeline = History.from_events([{"kind": "execution", "subjects": [y], "at": {"day": 1, "phase": "evening"}, "by": ""}])
		var towns: Array = Solver.universe(v)   # after the hanging: the one hanged isn't the Demon in any (Solver.not_demon)
		var c: Dictionary = report.call("sc", x, "", "")
		var table: PackedByteArray = Solver.report_table(v, c)
		check(range(towns.size()).all(func(i): return (table[i] == 1) == Solver._report_holds(v, towns[i], c, {})), "the search agrees after a hanging, %s a Scion on the script" % ("with" if scion else "without"))
		return range(towns.size()).filter(func(i): return table[i] == 1 and which.call(towns[i])).size()
	check(count.call(true, both) > 0, "the one named may have risen since, where the soul hanged was evil")
	check(count.call(true, alone) == 0, "not where they were good")
	check(count.call(false, both) == 0, "nor with no Scion on the script")


## An Archivist who found the Minion it excludes can't be right too. Either may be lying, or have had a broken gift.
func _archivist(view: Dictionary, f: Dictionary, x: String, y: String, report: Callable) -> void:
	var ids: Array = view.people.map(func(p): return str(p.id))
	var a: String = ids.filter(func(p): return not p in [f.gs, f.l, x, y])[0]
	var found: Dictionary = {"id": "ar", "fact_id": "ar", "kind": "report", "source": a, "role": "archivist", "data": {"pair": [x, y], "role": "poisoner"}, "night": 0,
		"observed_at": {"day": 0, "phase": "night"}, "reported_at": {"day": 1, "phase": "evening"}, "text": "ar"}
	var towns: Array = Solver.universe(view)
	var gi: int = 1 << ids.find(f.gs)
	var ai: int = 1 << ids.find(a)
	var pair: int = (1 << ids.find(x)) | (1 << ids.find(y))
	var fits := func(minion: String, who: Callable) -> int:
		Caches.clear_all()
		var w: PackedFloat64Array = Roles.fits_weights(view, towns, [found, report.call("ex", "", "", minion)], {}, {}, true)
		return range(towns.size()).filter(func(i): return w[i] > 0.0 and who.call(towns[i])).size()
	# Both good and sound, and neither of the pair Marked (who may register as the Minion found).
	var honest := func(t): return int(t.evil) & (gi | ai) == 0 and str(t.modifier) != "delusional" and (int(t.marked) < 0 or (1 << int(t.marked)) & pair == 0) and int(t.get("converted", -1)) < 0
	check(fits.call("changeling", honest) > 0 and fits.call("poisoner", honest) == 0, "an honest Archivist who found the Poisoner and an honest Gainsayer who ruled it out don't fit together")
	check(fits.call("poisoner", func(t): return int(t.evil) & gi != 0) > 0 and fits.call("poisoner", func(t): return int(t.evil) & ai != 0) > 0, "either may be lying")
	check(fits.call("poisoner", func(t): return str(t.modifier) == "delusional" and int(t.holders) & gi != 0 and int(t.evil) & ai == 0) > 0, "or the Gainsayer Delusional")
	check(fits.call("poisoner", func(t): return int(t.evil) & (gi | ai) == 0 and int(t.marked) >= 0 and (1 << int(t.marked)) & pair != 0) > 0, "or a Marked soul may have looked like one")


## Someone reported out says it was a Changeling in their face, or claims a burden, and the Gainsayer has said there's no such
## thing (Michael, Dec 27; playtest 76676): the excuse tells against whoever gives it. Read apart it never did.
func _excuses(view: Dictionary, listener: Dictionary, f: Dictionary, x: String, report: Callable) -> void:
	var towns: Array = Solver.universe(view)
	var gi: int = 1 << Solver.person_index(view, f.gs)
	var xi: int = 1 << Solver.person_index(view, x)
	var face: Dictionary = {"id": "of", "fact_id": "of", "kind": "own_face", "source": x, "subject": x, "subjects": [x], "night": 1, "block": "docks", "role": "", "data": {},
		"hearing_weight": 0.5, "observed_at": {"day": 1, "phase": "night"}, "reported_at": {"day": 2, "phase": "evening"}, "text": "of"}
	var omen: Dictionary = {"id": "io", "fact_id": "io", "kind": "secret_claim", "source": x, "subject": x, "subjects": [x], "role": "", "data": {"secret_kind": "ill_omened"},
		"observed_at": {"day": 1, "phase": "evening"}, "text": "io"}
	var no_face: Dictionary = report.call("nf", "", "", "changeling")
	var fits := func(cards: Array, who: Callable) -> int:
		Caches.clear_all()
		var w: PackedFloat64Array = Roles.fits_weights(view, towns, cards, {}, {}, true)
		return range(towns.size()).filter(func(i): return w[i] > 0.0 and who.call(towns[i])).size()
	var honest := func(t): return int(t.evil) & (gi | xi) == 0 and str(t.modifier) != "delusional" and int(t.get("converted", -1)) < 0
	check(fits.call([face, no_face], honest) == 0, "an honest soul who met the Changeling and an honest Gainsayer who ruled it out don't fit together")
	check(fits.call([face, report.call("po", "", "", "poisoner")], honest) > 0 and fits.call([face], honest) > 0, "they do where it ruled out another Minion, or said nothing")
	check(fits.call([face, no_face], func(t): return int(t.evil) & gi != 0 and int(t.evil) & xi == 0) > 0 and fits.call([face, no_face], func(t): return int(t.evil) & xi != 0 and int(t.evil) & gi == 0) > 0, "either may be lying")
	check(fits.call([face, no_face], func(t): return str(t.modifier) == "delusional" and int(t.holders) & gi != 0 and int(t.evil) & xi == 0) > 0, "or the Gainsayer Delusional")
	var quoted: Dictionary = face.duplicate(true)
	quoted["quoted"] = true
	check(fits.call([quoted, no_face], honest) > 0, "a quoted word asserts nothing")
	# What a listener comes to believe, each card weighed in its own group.
	var believed := func(cards: Array) -> Dictionary:
		Caches.clear_all()
		var v: Dictionary = view.duplicate(true)
		v.cards = view.cards.filter(func(c): return str(c.get("source", "")) not in cards.map(func(k): return str(k.source))) + cards
		v["live_activity"] = true
		v["script_minions"] = ["poisoner", "changeling"]
		return Connections.refresh(v, Solver.empty_case(), listener, v.cards.filter(func(c): return not c.get("context_only", false)).map(func(c): return str(c.id))).posterior
	# Other readings: an Archivist who finds the Poisoner, a Rumormonger who places a burden, and a Registrar's answer on what x claims.
	var ids: Array = view.people.map(func(p): return str(p.id))
	# Evil souls bluffing those gifts, as they could: one finds or claims, the other says they hold the register.
	var evil: Array = f.g.w.living().filter(func(n): return n.is_evil()).map(func(n): return n.id)
	check(evil.size() >= 2, "two evil souls to bluff them")
	if evil.size() < 2:
		return
	var bluffs: String = evil[0]
	var clerk: String = evil[1]
	var rest: Array = ids.filter(func(p): return not p in [bluffs, clerk, f.gs, listener.id])
	var reads := func(id: String, who: String, role: String, data: Dictionary) -> Dictionary:
		return {"id": id, "fact_id": id, "kind": "report", "source": who, "role": role, "data": data, "night": 0,
			"observed_at": {"day": 0, "phase": "night"}, "reported_at": {"day": 1, "phase": "evening"}, "text": id}
	var found: Dictionary = reads.call("ar", bluffs, "archivist", {"pair": [rest[0], rest[1]], "role": "poisoner"})
	var placed: Dictionary = reads.call("ru", bluffs, "rumormonger", {"pair": [rest[0], rest[1]], "secret": "ill_omened"})
	var claims: Dictionary = {"id": "cl", "fact_id": "cl", "kind": "claim", "source": bluffs, "subject": bluffs, "subjects": [bluffs], "role": "warden", "data": {}, "observed_at": {"day": 1, "phase": "evening"}, "text": "cl"}
	var register := func(id: String, roles: Array) -> Dictionary: return reads.call(id, clerk, "registrar", {"roles": roles, "target": bluffs, "yes": false})
	for pair in [[found, report.call("np", "", "", "poisoner"), no_face, "finding the Poisoner"], [placed, report.call("nb", "", "ill_omened", ""), report.call("om", "", "delusional", ""), "placing the Ill-Omened"],
			[claims, register.call("rw", ["warden", "clerk", "seer"]), register.call("rv", ["veteran", "clerk", "seer"]), "claiming the Warden, which the register denies them"],
			[face, no_face, report.call("ot", "", "", "poisoner"), "a Changeling in their face"], [omen, report.call("nb", "", "ill_omened", ""), report.call("om", "", "delusional", ""), "being Ill-Omened"]]:
		var says: String = str(pair[0].source)
		var denies: String = str(pair[1].source)
		var clash: Dictionary = believed.call([pair[0], pair[1]])
		var calm: Dictionary = believed.call([pair[0], pair[2]])
		print("  %s: the one who says it %.3f ruled out, %.3f not; the one who ruled it out %.3f, %.3f" % [pair[3], clash[says], calm[says], clash[denies], calm[denies]])
		check(clash[says] > calm[says] + 0.02, "%s, once ruled out, tells against whoever says it" % pair[3])
		check(clash[denies] > calm[denies], "and a little against whoever ruled it out, who may be the liar")
