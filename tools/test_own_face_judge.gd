## "I saw my own face" in the judge (Michael, Dec 22): the Changeling, met wearing the witness's face.
##   - that night's one face was the witness's: a sighting of them then stops telling against them,
##     and everyone else seen that night was likelier really there;
##   - on other nights a Changeling is certain, so a sighting tells a little less, but not one of the teller;
##   - someone else's word makes the teller's face at most OWN_FACE_EXCUSE_MAX times likelier than usual to
##     have been the one worn, so a report of them still counts (Michael, Dec 23);
##   - all of it only as far as the teller is believed, and nothing off a Changeling script, on a
##     night the Sexton tolled, or from the claim by itself.
## The cards are set by hand on a bare town: the judge's rule is under test, not a game's deal.
##   godot --headless --path . --script res://tools/test_own_face_judge.gd
extends SceneTree

const Solver = preload("res://workshop/solver.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Caches = preload("res://workshop/caches.gd")
const Live = preload("res://workshop/live_activity.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const Bridge = preload("res://game/workshop_bridge.gd")
const Evidence = preload("res://workshop/live_evidence.gd")
const Connections = preload("res://workshop/connections.gd")
const Mind = preload("res://sim/mind.gd")
const Tuning = preload("res://sim/tuning.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1


func _view(cards: Array, minions: Array = ["changeling", "poisoner", "revenant", "scion"]) -> Dictionary:
	var people: Array = []
	var homes: Dictionary = {"a": "hill", "b": "docks", "c": "market", "d": "square", "e": "market", "f": "square", "g": "docks"}
	for id in homes:
		people.append({"id": id, "name": id, "home": homes[id], "alive": true, "work": ""})
	return {"people": people, "cards": cards, "evil_count": 2, "day": 4, "alignment_epoch": "Original alignment", "live_activity": true,
		"world_options": {"roles": true, "identities": true, "modifiers": ["marked"]}, "script_minions": minions,
		"timeline": {"events": [], "deaths": {}, "death_ticks": {}, "executions": {}}}


func _card(id: String, kind: String, source: String, who: String, night: int, block: String, heard: float = 1.0) -> Dictionary:
	return {"id": id, "fact_id": id, "kind": kind, "source": source, "subject": who, "subjects": [who], "night": night, "block": block,
		"role": "", "data": {}, "observed_at": {"day": night, "phase": "night"}, "hearing_weight": heard, "base_hearing_weight": heard}


## The odds the cards put on `who` being evil.
func _lr(cards: Array, who: String, minions: Array = ["changeling", "poisoner", "revenant", "scion"], fresh: bool = true) -> float:
	if fresh:
		Caches.clear_all()
	var cd: Dictionary = Solver.empty_case()
	cd.cards = cards.map(func(c): return c.id)
	cd.conclusion = {"type": "evil", "target": who, "at": "Original alignment"}
	return float(CaseEval.evaluate(_view(cards, minions), cd).lr)


func _init() -> void:
	# g, from the docks, saw d there on night 1 and c on the hill; b saw c on the docks on night 2.
	var seen_d: Dictionary = _card("sd", "sighting", "g", "d", 1, "docks")
	var home_d: Dictionary = _card("hd", "alibi", "d", "d", 1, "square")
	var seen_c: Dictionary = _card("sc", "sighting", "a", "c", 1, "hill")
	var home_c: Dictionary = _card("hc", "alibi", "c", "c", 1, "market")
	var seen_c2: Dictionary = _card("sc2", "sighting", "b", "c", 2, "docks")
	var home_c2: Dictionary = _card("hc2", "alibi", "c", "c", 2, "market")
	var own: Dictionary = _card("of", "own_face", "d", "d", 1, "docks")
	var half: Dictionary = _card("of", "own_face", "d", "d", 1, "docks", 0.5)

	var d0: float = _lr([seen_d, home_d], "d")
	var d1: float = _lr([seen_d, home_d, own], "d")
	var dh: float = _lr([seen_d, home_d, half], "d")
	print("d, seen and saying home: x%.2f; with their own face told x%.2f, half believed x%.2f" % [d0, d1, dh])
	check(d0 > 2.0 and log(d1) < 0.25 * log(d0), "a sighting of the one whose face was worn hardly tells against them")
	check(d1 >= 1.0, "but the claim earns its teller no credit: a liar gains an excuse, not trust")
	check(dh < d0 and dh > d1, "half believed, it's between the two")
	# Heard from someone else it's held to a few times the usual allowance, however well believed (Michael, Dec 23).
	var trusted: Dictionary = _card("of", "own_face", "d", "d", 1, "docks", 0.95)
	var dt: float = _lr([seen_d, home_d, trusted], "d")
	var usual: float = Live.view_face_chance(_view([]), 1, "d")
	var told_fc: float = Live.view_face_chance(_view([trusted]), 1, "d")
	print("d, told by someone trusted: x%.2f; the chance it was their face %.3f, usually %.3f" % [dt, told_fc, usual])
	check(is_equal_approx(told_fc, Tuning.Workshop.OWN_FACE_EXCUSE_MAX * usual), "a trusted teller's face is at most three times as likely as usual to be the one worn")
	check(log(dt) > 0.25 * log(d0) and dt < d0, "so a report of them still tells against them, though less")
	check(is_equal_approx(_lr([seen_d, home_d, _card("of", "own_face", "d", "d", 1, "docks", 0.0)], "d"), d0), "and someone nobody believes gains nothing")
	# It answers for that night alone: what was seen of its teller on another night stands.
	var seen_d2: Dictionary = _card("sd2", "sighting", "b", "d", 2, "docks")
	var home_d2: Dictionary = _card("hd2", "alibi", "d", "d", 2, "square")
	check(is_equal_approx(_lr([seen_d2, home_d2], "d"), _lr([seen_d2, home_d2, trusted], "d")), "a report of its teller on another night counts as it did")
	check(is_equal_approx(Live.view_face_chance(_view([trusted]), 2, "d"), Live.view_face_chance(_view([]), 2, "d")), "asked directly too")
	var c0: float = _lr([seen_c, home_c], "c")
	var c1: float = _lr([seen_c, home_c, own], "c")
	print("c, seen the same night: x%.2f; with d's own face told x%.2f" % [c0, c1])
	check(c1 > c0 * 1.2, "anyone else seen that night was likelier really there")
	var n0: float = _lr([seen_c2, home_c2], "c")
	var n1: float = _lr([seen_c2, home_c2, own], "c")
	print("c, seen another night: x%.2f; with d's own face told x%.2f" % [n0, n1])
	check(n1 < n0 and n1 > 1.0, "on another night a sighting tells a little less, not nothing")
	check(is_equal_approx(_lr([own], "d"), 1.0) and is_equal_approx(_lr([own], "c"), 1.0), "by itself the claim says nothing of its teller or anyone else")
	# A Night Watch reported on its own watch: the sighting backs its word, face or no face (Beadle,
	# seed 813025). Reported off it, the face explains the clash.
	var watch: Dictionary = {"id": "nw", "fact_id": "nw", "kind": "report", "role": "nightwatch", "source": "d", "night": 1, "data": {"block": "docks", "who": "b", "out": false}, "observed_at": {"day": 1, "phase": "night"}, "hearing_weight": 0.8}
	var off_watch: Dictionary = _card("so", "sighting", "a", "d", 1, "hill")
	var w0: float = _lr([watch, seen_d], "d")
	var w1: float = _lr([watch, seen_d, own], "d")
	var o0: float = _lr([watch, off_watch], "d")
	var o1: float = _lr([watch, off_watch, own], "d")
	print("a Night Watch seen on its watch: x%.2f, with its own face told x%.2f; seen elsewhere x%.2f, told x%.2f" % [w0, w1, o0, o1])
	check(w0 < 0.7 and w1 < 0.7, "seen where it says it was, telling of the face doesn't cost it that support")
	check(o0 > 2.0 and log(o1) < 0.5 * log(o0), "seen elsewhere, the face explains it")
	# Off a Changeling script, and on a night the bell tolled.
	var none: Array = ["poisoner", "revenant", "scion"]
	check(is_equal_approx(_lr([seen_d, home_d], "d", none), _lr([seen_d, home_d, own], "d", none)), "with no Changeling on the script it changes nothing")
	var toll: Dictionary = {"id": "tl", "fact_id": "tl", "kind": "report", "role": "sexton", "source": "f", "night": 1, "data": {"night": 1}, "observed_at": {"day": 1, "phase": "night"}}
	check(is_equal_approx(_lr([seen_d, home_d, toll], "d"), _lr([seen_d, home_d, toll, own], "d")), "nor on a night the Sexton tolled")
	# Answers kept from one hearing aren't used for another.
	_lr([seen_d, home_d, own], "d")
	check(is_equal_approx(_lr([seen_d, home_d, half], "d", ["changeling", "poisoner", "revenant", "scion"], false), dh), "a kept answer isn't used once the teller is believed less")
	# The rule-only estimate the rest of the game asks (SourceDoubt, trust) agrees.
	check(Live.view_face_chance(_view([own]), 1, "d") > 0.99 and Live.view_face_chance(_view([own]), 1, "c") < 0.01, "asked directly, that night's face was d's and nobody else's")
	# A claim about a night no face was worn says nothing of the other nights, asked directly as in the model (Codex on #1340).
	var clean: float = Live.view_face_chance(_view([]), 2, "c")
	check(Live.view_face_chance(_view([own]), 2, "c") > clean * 1.2, "told of night 1, a stolen face is likelier on night 2 too")
	check(is_equal_approx(Live.view_face_chance(_view([own, toll]), 2, "c"), clean), "but not when the Sexton tolled on night 1")
	check(is_equal_approx(_lr([seen_c2, home_c2, own, toll], "c"), _lr([seen_c2, home_c2, toll], "c")), "nor in the movement model")
	var late_own: Dictionary = _card("of3", "own_face", "d", "d", 3, "docks")
	var known_dead: Dictionary = _view([late_own])
	known_dead["faces_end"] = 3
	check(is_equal_approx(Live.view_face_chance(known_dead, 2, "c"), clean), "nor when it's about a night the Changeling was known dead")
	# Before the Demon's type is known each night is weighed apart: the claim is context for the others.
	var by_id: Dictionary = {}
	for c in [seen_d, seen_c2, own]:
		by_id[c.id] = c
	for it in Connections.items(by_id, by_id.keys(), ["a", "b", "c", "d", "e", "f", "g"], "none"):
		check("of" in it.ids or "of" in it.ctx, "%s is read with the claim" % it.key)
	# Hanged on day 2 and known for the Changeling: no stolen face from that night on (Michael, Dec 22).
	var grave: Dictionary = {"id": "gd", "fact_id": "gd", "kind": "report", "role": "gravedigger", "source": "b", "night": 2, "data": {"executed": "f", "role": "changeling"}, "observed_at": {"day": 2, "phase": "night"}}
	var ends := func(me: String, victim_day: int = 2, role: String = "changeling", proven: String = "", via: String = "b") -> int:
		var g2: Dictionary = grave.duplicate(true)
		g2["provenance"] = {"original_source": "b", "via": via}
		g2.data["role"] = role
		var v: Dictionary = _view([g2])
		v.timeline.deaths["f"] = victim_day
		if proven != "":
			v.timeline.events.append({"kind": "demon_death", "at": {"day": 1, "phase": "night"}, "subjects": [proven]})
		Live.mark_faces_end(v, me)
		return int(v.get("faces_end", -1))
	check(ends.call("b") == 2, "the one who read it knows: no faces from the night of the hanging")
	check(ends.call("c") == -1, "someone who only heard it doesn't really know")
	check(ends.call("c", 2, "changeling", "b") == 2, "unless the reader has since been proven innocent")
	check(ends.call("c", 2, "changeling", "b", "e") == -1, "but not when someone else passed it on")
	check(ends.call("b", 2, "poisoner") == -1, "a hanged Poisoner ends nothing")
	# "Make it softer" (Michael, Dec 23): only as far as the reading is believed.
	var left := func(me: String, proven: String = "", minions: Array = [], burdens: Array = []) -> float:
		var g3: Dictionary = grave.duplicate(true)
		g3["provenance"] = {"original_source": "b", "via": "b"}
		var v: Dictionary = _view([g3])
		if not minions.is_empty():
			v["script_minions"] = minions
		v.world_options["modifiers"] = burdens
		v.timeline.deaths["f"] = 2
		if proven == "victim":
			v.timeline.events.append({"kind": "demon_death", "at": {"day": 1, "phase": "night"}, "subjects": ["b"]})
		elif proven == "martyr":
			v.timeline.events.append({"kind": "martyr", "at": {"day": 1, "phase": "evening"}, "subjects": ["g", "b"], "by": "g"})
		Live.mark_faces_end(v, me)
		return Live.faces_left(v, 2) if v.has("faces_end") else -1.0
	var safe: Array = ["changeling", "scion"]
	check(is_equal_approx(left.call("b", "", safe), 0.0), "its own reading, with nothing that could have turned it: no faces at all")
	var turned: float = left.call("b")
	check(turned > 0.0 and turned < 0.5, "with a Poisoner about, as far as its gift may have been poisoned (%.3f)" % turned)
	check(left.call("b", "", safe, ["marked", "delusional"]) > 0.0, "or, with the Delusional on the script, never right")
	check(is_equal_approx(left.call("c", "victim", safe), 0.05), "a Demon's victim's: the usual 5% that they're evil")
	check(is_equal_approx(left.call("c", "martyr", safe), 0.0), "someone a Martyr died for has no such doubt")
	check(is_equal_approx(left.call("c", "", safe), -1.0), "an ordinary Gravedigger's still doesn't count")
	var later: Dictionary = _view([seen_c2, home_c2])
	later["faces_end"] = 2
	var lr_of := func(v: Dictionary) -> float:
		var cd: Dictionary = Solver.empty_case()
		cd.cards = v.cards.map(func(c): return c.id)
		cd.conclusion = {"type": "evil", "target": "c", "at": "Original alignment"}
		return float(CaseEval.evaluate(v, cd).lr)
	Caches.clear_all()
	var open_lr: float = lr_of.call(_view([seen_c2, home_c2]))
	var over_lr: float = lr_of.call(later)
	print("c, seen the night after the hanging: x%.2f; the Changeling known dead x%.2f" % [open_lr, over_lr])
	check(over_lr > open_lr * 1.2, "a sighting then counts in full, whichever was judged first")
	var soft: Dictionary = later.duplicate(true)
	soft["faces_after"] = 0.3
	Caches.clear_all()
	var soft_lr: float = lr_of.call(soft)
	check(soft_lr > open_lr and soft_lr < over_lr, "and in between, as far as that's in doubt (x%.2f)" % soft_lr)
	check(is_equal_approx(Live.view_face_chance(soft, 2, "c"), 0.3 * Live.view_face_chance(_view([seen_c2, home_c2]), 2, "c")), "asked directly, the same")
	later["faces_end"] = 3
	check(is_equal_approx(lr_of.call(later), open_lr), "a night before it still allows for a stolen face")
	# The witness's own memory reaches its judge as the card its words make; a made-up one never does.
	var f: Dictionary = Seeds.search_deal(func(g): return {"id": g.w.living_good()[0].id})
	var n = f.g.w.by_id[f.id]
	f.g.w.day = 1
	var mine := func() -> Array:
		var got: Dictionary = Bridge.capture(f.g, [], n.id)
		return got.evidence.filter(func(e): return e.kind == "own_face" and e.id in got.private_evidence)
	n.beliefs.append({"kind": "own_face", "who": n.id, "block": n.home_block, "day": 0, "phase": 3, "how": "window"})
	var told: Dictionary = Evidence.normalize_card({"kind": "own_face", "source": n.id, "subject": [n.id], "block": n.home_block, "day": 0, "phase": 3, "text": "told"})
	check(mine.call().size() == 1 and mine.call()[0].id == told.id, "the witness's memory is the same card its spoken words make")
	n.beliefs[-1]["fake"] = true
	check(mine.call().is_empty(), "a made-up one never reaches the judge")
	# Told to the town (as MindPodium._town_hears delivers it), a listener believes it as far as it trusts the teller.
	var g = f.g
	var l = g.w.living_good().filter(func(o): return o.id != n.id)[0]
	var believed := func(trust: float) -> float:
		l.npc_trust[n.id] = trust
		Mind.ledger_hear(g.w, l, "podium:%s:%s" % [n.id, told.id], [], 0.5 + 0.5 * trust, [n.id, -1, "report"],
			{"kind": "tell", "podium": "own_face", "text": "told", "workshop_card": told, "workshop_teller": n.id, "workshop_public": true})
		l.ledger["podium:%s:%s" % [n.id, told.id]].weight = 0.5 + 0.5 * trust
		Mind.refresh_beliefs(g.w, l, "test")
		Mind.flush_beliefs(g.w)
		var cards: Array = g._workshop_plans[l.id + ":good"].prepared.view.cards.filter(func(c): return c.kind == "own_face")
		check(cards.size() == 1 and is_equal_approx(float(cards[0].base_hearing_weight), minf(trust, 0.999)), "and its base is that belief before any doubt of the teller")
		return float(cards[0].hearing_weight) if cards.size() == 1 else -1.0
	for t in [0.0, 0.4, 1.0]:
		var b: float = believed.call(t)
		print("trust %.1f: believed %.3f" % [t, b])
		check(absf(b - t) < 0.002 and b < 1.0, "trusted at %.1f, believed as far" % t)
	# Once a Sexton's toll that night is heard, the claim counts for nothing wherever it's read, even among
	# cards that leave the toll out: the nights judged apart, a case's own, one card at a time (Codex on #1340).
	var plan_of := func(me) -> Dictionary: return g._workshop_plans[me.id + ":good"].prepared.view
	# About the second night, since no bell tolls on the first; an evil bluffer's word for it is enough.
	g.w.day = 2
	var told_2: Dictionary = Evidence.normalize_card({"kind": "own_face", "source": n.id, "subject": [n.id], "block": n.home_block, "day": 1, "phase": 3, "text": "told"})
	Mind.ledger_hear(g.w, l, "podium:%s:%s" % [n.id, told_2.id], [], 0.9, [n.id, -1, "report"],
		{"kind": "tell", "podium": "own_face", "text": "told", "workshop_card": told_2, "workshop_teller": n.id, "workshop_public": true})
	var liar = g.w.living().filter(func(o): return o.is_evil())[0]
	liar.claimed_role = "sexton"
	var claim_2 := func() -> Array:
		Mind.refresh_beliefs(g.w, l, "test")
		Mind.flush_beliefs(g.w)
		return plan_of.call(l).cards.filter(func(c): return c.kind == "own_face" and int(c.night) == 1)
	var before_toll: Array = claim_2.call()
	check(before_toll.size() == 1 and not Live.own_faces(before_toll).nights.is_empty(), "before any toll is heard, the claim counts")
	Mind.apply_info(g.w, l, liar, {"role": "sexton", "day": 1, "fake": true, "data": {"night": 1}, "text": "I tolled the bell."}, 0.5)
	var after_toll: Array = claim_2.call()
	check(plan_of.call(l).cards.any(func(c): return str(c.get("role", "")) == "sexton" and c.kind == "report"), "the listener holds the toll")
	check(after_toll.size() == 1 and float(after_toll[0].hearing_weight) == 0.0 and Live.own_faces(after_toll).nights.is_empty(), "read without the toll beside it, the claim still says nothing")
	print("Own face in the judge: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
