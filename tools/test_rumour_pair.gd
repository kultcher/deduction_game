extends SceneTree
## Whom a Rumormonger's true rumour names beside the burden's real holder (Michael, Dec 26; docs/design/storyteller.md). The Storyteller chooses
## who, by its lean; how often that's someone evil stays an even draw's, so a pair doesn't say too much about both. And evil named by a rumour
## the town has heard isn't put off claiming that burden by the Rumormonger: the rumour is behind it.
## A fixed cohort of deals (COHORT, seven people, a Rumormonger forced), each asked for its reading many times under each lean.

const C = preload("res://sim/content.gd")
const Burdens = preload("res://sim/burdens.gd")
const Tuning = preload("res://sim/tuning.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const FROM: int = 400000
const COHORT: int = 12
const DRAWS: int = 60

var checks: int = 0
var fails: int = 0


func _check(ok: bool, what: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1


func _script():
	var sc = ScriptDef.default_script()
	sc.forced = ["rumormonger"]
	return sc


func _initialize() -> void:
	var count: Dictionary = {}   # mode -> {n, evil, even: the chance of someone evil if anyone may be drawn, fit, could_fit}
	var bad: Array = []
	var last = null
	for s in range(FROM, FROM + COHORT):
		var g = load("res://game/game.gd").new()
		g.detailed_logging = false
		g.new_case(s, 7, _script())
		var w = g.w
		var n = w.living_with_role("rumormonger")
		if n == null or n.is_evil() or n.gift_broken() or w.storyteller == null:
			continue
		var def = C.role_def("rumormonger")
		for mode in ["evil", "good", "off"]:
			w.storyteller.mode = mode
			if mode != "off":
				w.storyteller.read_town(w)
			for i in DRAWS:
				var e: Dictionary = def.generate_reading(w, n, {}, load("res://sim/mind.gd"))
				var sk: String = str(e.data.secret)
				var holders: Array = e.data.pair.filter(func(id): return w.by_id[id].secret_mod == sk)
				if holders.is_empty() or n.id in e.data.pair or e.data.pair[0] == e.data.pair[1]:
					bad.append(e.data)
					continue
				var o = w.by_id[e.data.pair.filter(func(id): return id != holders[0])[0]]
				var pool: Array = w.npcs.filter(func(m): return m != n and m.id != holders[0])
				var c: Dictionary = count.get_or_add(mode, {"n": 0, "evil": 0, "even": 0.0, "fit": 0, "could": 0})
				c.n += 1
				c.evil += 1 if o.is_evil() else 0
				c.even += float(pool.filter(func(m): return m.is_evil()).size()) / pool.size()
				var alike: Array = pool.filter(func(m): return m.is_evil() == o.is_evil())
				var scores: Array = alike.map(func(m): return def.partner_score(w, m, sk))
				if scores.max() > scores.min():
					c.could += 1
					c.fit += 1 if def.partner_score(w, o, sk) == 1.0 else 0
		last = g
	_check(bad.is_empty(), "a true rumour always names the real holder and one other, never the Rumormonger (%s)" % str(bad.slice(0, 1)))
	for mode in count:
		var c: Dictionary = count[mode]
		_check(c.n >= 300 and absf(float(c.evil) / c.n - c.even / c.n) < 0.08, "%s: someone evil as often as an even draw (%.2f, even %.2f, of %d)" % [mode, float(c.evil) / c.n, c.even / c.n, c.n])
	var share := func(mode: String) -> float: return float(count[mode].fit) / maxf(1.0, count[mode].could)
	_check(count.evil.could > 50 and share.call("evil") > share.call("off") + 0.1 and share.call("good") < share.call("off") - 0.1,
		"leaning evil it names whoever the rumour helps evil by, leaning good someone else (%.2f, %.2f; left to chance %.2f)" % [share.call("evil"), share.call("good"), share.call("off")])
	_backed(last.w)
	print("test_rumour_pair: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


## Evil's chance to claim a burden, read from its own log of the draw.
func _p(w, n, day: int) -> float:
	w.day = day
	w.evil_plan.erase("burden_bluffs")
	Burdens.evil_burden_bluff(w, n, "marked", "test %d" % day)
	var th: Array = w.dlog.entries.filter(func(e): return str(e.get("type", "")) == "think" and str(e.get("actor", "")) == n.id and str(e.get("data", {}).get("topic", "")) == "burden_bluff")
	return float(th[-1].data.p) if not th.is_empty() else -1.0


func _backed(w) -> void:
	var rm = w.living_with_role("rumormonger")
	var n = w.evil_team()[0]
	var good = w.living_good().filter(func(m): return m != rm)
	w.case_script.secrets.append("marked")   # injected, with the rumours below, so the case is the one under test
	w.burden_claims = {}
	w.evil_plan["bluffs"][n.id] = "clerk"
	rm.info_log = []
	FixtureSeeds.inject_claim(rm, "rumormonger")
	w.public_claims.append({"who": rm.id, "role": "rumormonger", "day": 1})
	var damped: float = _p(w, n, 1)
	rm.info_log = [{"role": "rumormonger", "day": 0, "data": {"pair": [good[0].id, good[1].id], "secret": "marked"}, "shared": true, "text": "x"}]
	var others: float = _p(w, n, 1)
	rm.info_log = [{"role": "rumormonger", "day": 0, "data": {"pair": [good[0].id, n.id], "secret": "marked"}, "shared": true, "text": "x"}]
	var backed: float = _p(w, n, 1)
	rm.info_log[0]["shared"] = false
	var unheard: float = _p(w, n, 1)
	_check(damped > 0.0 and is_equal_approx(others, damped) and is_equal_approx(unheard, damped) and backed > damped * 1.2,
		"a Rumormonger puts evil off claiming a burden, unless its told rumour names that evil one (%.3f; others named %.3f, not told %.3f, named %.3f)" % [damped, others, unheard, backed])
