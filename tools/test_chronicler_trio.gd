extends SceneTree
## Whom a working Chronicler's reading names (Michael, Dec 28; docs/roles/chronicler.md). The Storyteller chooses the Minion and the ordinary
## person by its lean: leaning evil, a Minion who could claim a Burden as well, beside the ordinary person the town suspects most; leaning good,
## the other way round. The Burden's holder is there whatever it chooses.
## Real deals of ten with a Chronicler forced, put at night 2. Placed: the town's suspicions, and what a Minion has claimed.

const C = preload("res://sim/content.gd")
const Mind = preload("res://sim/mind.gd")
const Burdens = preload("res://sim/burdens.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const DRAWS: int = 200

var checks: int = 0
var fails: int = 0


func _check(ok: bool, what: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1


func _script():
	var sc = ScriptDef.default_script()
	sc.town.append("chronicler")
	sc.forced = ["chronicler"]
	return sc


func _lean(w, mode: String) -> void:
	w.storyteller.mode = mode
	if mode != "off":
		w.storyteller.lean = mode


## {id: how many of DRAWS trios name them}, and whether every one was true.
func _named(w, n) -> Dictionary:
	var def = C.role_def("chronicler")
	var pools: Dictionary = def._case_start_pools(w, n)
	var out: Dictionary = {"true": true}
	for i in DRAWS:
		var e: Dictionary = def.generate_reading(w, n, {}, Mind)
		out["true"] = out["true"] and e["true"] and def._fits(e.data.trio, pools) and e.data.trio.size() == 3
		for id in e.data.trio:
			out[id] = int(out.get(id, 0)) + 1
	return out


func _initialize() -> void:
	var f: Dictionary = FixtureSeeds.search_deal(func(g):
		var n = g.w.living_with_role("chronicler")
		if n == null or n.is_evil() or n.gift_broken() or g.w.storyteller == null:
			return {}
		var pools: Dictionary = C.role_def("chronicler")._case_start_pools(g.w, n)
		var plain: Array = pools.townsfolk.filter(func(m): return m.role != "martyr")
		return {"n": n, "minions": pools.minions, "plain": plain, "holder": pools.secrets[0]} if pools.minions.size() >= 2 and plain.size() >= 4 and not pools.secrets.is_empty() else {}, 10, FixtureSeeds.SEEDS_FROM, 200, _script)
	_check(not f.is_empty(), "(fixture) a Chronicler, two Minions, a Burden's holder and four ordinary people")
	if f.is_empty():
		quit(1)
		return
	var w = f.g.w
	var n = f.n
	var def = C.role_def("chronicler")
	w.day = 2
	# Placed: the town suspects the first ordinary person most, and trusts the last; the first Minion says it's Marked.
	var top = f.plain[0]
	var low = f.plain[-1]
	for g in w.living_good():
		for m in w.npcs:
			g.suspicion[m.id] = 0.9 if m == top else 0.02 if m == low else 0.4
	var claimer = f.minions[0]
	var quiet = f.minions[1]
	w.burden_claims = {"marked": [claimer.id], "marked:public": [claimer.id]}
	var by: Dictionary = {}
	for mode in ["evil", "good", "neutral", "off"]:
		_lean(w, mode)
		by[mode] = _named(w, n)
		_check(by[mode]["true"] and by[mode].get(f.holder.id, 0) == DRAWS, "%s: always one of each, the Burden's real holder among them" % mode)
	_check(by.evil.get(top.id, 0) == DRAWS and by.evil.get(claimer.id, 0) == DRAWS, "leaning evil: the Minion claiming a Burden, beside the town's top suspect")
	_check(by.good.get(low.id, 0) == DRAWS and by.good.get(claimer.id, 0) == 0, "leaning good: the other Minion, beside the one it trusts most")
	for mode in ["neutral", "off"]:
		var each: Array = f.plain.map(func(m): return int(by[mode].get(m.id, 0)))
		_check(each.min() > 0 and each.max() < DRAWS * 0.6 and by[mode].get(quiet.id, 0) > DRAWS * 0.3 and by[mode].get(claimer.id, 0) > DRAWS * 0.3, "%s: anyone, by an even draw (%s)" % [mode, each])

	# With nobody claiming, a Minion who still could comes before one who can't.
	w.burden_claims = {}
	w.case_script.secrets = ["marked"]   # placed, so there's one Burden to claim
	w.evil_plan["bluffs"][claimer.id] = "clerk"
	w.evil_plan["bluffs"][quiet.id] = "clerk"
	var before: int = w.dlog.entries.size()
	_check(def.minion_score(w, claimer) == 1.0 and Burdens.could_claim(w, claimer, "marked"), "a living Minion could say it's Marked")
	claimer.alive = false
	_check(def.minion_score(w, claimer) == 0.0, "a dead one couldn't")
	_lean(w, "evil")
	_check(w.dlog.entries.size() == before, "and asking leaves nothing in the log")
	_check(_named(w, n).get(quiet.id, 0) == DRAWS, "leaning evil, the one who could is named")
	claimer.alive = true
	w.burden_claims = {"marked": [f.holder.id], "marked:public": [f.holder.id]}
	_check(not Burdens.could_claim(w, claimer, "marked"), "nor could anyone once it's claimed before the town")
	w.burden_claims = {}

	# The world's own dice run on as they would have.
	var state: int = w.rng.state
	_lean(w, "off")
	def.generate_reading(w, n, {}, Mind)
	var after_off: int = w.rng.state
	w.rng.state = state
	_lean(w, "evil")
	def.generate_reading(w, n, {}, Mind)
	_check(w.rng.state == after_off, "the world's own dice are left as they'd have been without the choice")
	print("test_chronicler_trio: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
