## The Augur's night and its evenings (Michael, Dec 23; docs/roles/augur.md, Part 3 #3 and #5 to #7).
##   - with an Augur on the script the Poisoner strikes, then the Augur learns, then the Demon chooses, so
##     tonight's poison breaks the reading and last night's doesn't; the Sexton's bell keeps it whole;
##   - without one, the Demon still chooses first;
##   - the Demon leans away from whoever was just poisoned, but not from a suspected Veteran poisoned for it;
##   - a Hot in the evening is learned by the Demon, whose suspects take in that evening;
##   - a nominee points at the others in the building after a Hot only.
## Each case is a real night (World.resolve_night) on a deal found by its setup; the poison's target is fixed
## through the scripted-night hook, as the tutorial's is.
##   godot --headless --path . --script res://tools/test_augur_night_order.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Evil = preload("res://sim/evil.gd")
const Mind = preload("res://sim/mind.gd")
const MindDefence = preload("res://sim/mind_defence.gd")
const Tuning = preload("res://sim/tuning.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_order()
	_bell()
	_lean()
	_evening_hot()
	_group()
	print("Augur night order: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## A day-2 nightfall on a deal with a good Augur who isn't Delusional, a Poisoner and an ordinary Demon.
## `on_script` false: the same deal, the Augur off the script (and another gift in its hands).
func _night(on_script: bool = true, extra: Array = []) -> Dictionary:
	var script := func():
		var sc = ScriptDef.default_script()
		sc.town = sc.town.filter(func(r): return r != "seer") + ["augur"] + extra.filter(func(r): return not (r in sc.town))
		sc.forced = ["augur", "poisoner"] + extra
		return sc
	var f: Dictionary = FixtureSeeds.search_deal(func(g):
		var a = g.w.living_with_role("augur")
		if a == null or a.is_evil() or a.secret_mod == "delusional" or g.w.living_with_role("poisoner") == null or str(g.w.demon().role) != "demon":
			return {}
		if not ("sexton" in extra) and g.w.living_with_role("sexton") != null:
			return {}   # its bell would stop the Poisoner
		return {"a": a}, 10, FixtureSeeds.SEEDS_FROM, 60, script)
	if f.is_empty():
		check(false, "a deal with an Augur, a Poisoner and a Demon")
		return {}
	var w = f.g.w
	w.day = 2
	w.phase = C.EVENING
	for m in w.npcs:
		m.secret_mod = "" if m.secret_mod in ["marked", "ill_omened"] else m.secret_mod
		m.history[w.time_key(2, C.MORNING)] = "wharf"
		m.history[w.time_key(2, C.AFTERNOON)] = "wharf"
		m.history[w.time_key(2, C.EVENING)] = "home:" + m.home_block
	f.a.work_phases = [C.MORNING]
	f.a.history[w.time_key(2, C.AFTERNOON)] = "chapel"
	if not on_script:
		w.case_script.town.erase("augur")
	f["w"] = w
	return f

## Where in the log the first entry of this kind falls, from `from`.
func _at(w, from: int, ok: Callable) -> int:
	for i in range(from, w.dlog.entries.size()):
		if ok.call(w.dlog.entries[i]):
			return i
	return -1

func _reading(a) -> Dictionary:
	for e in a.info_log:
		if str(e.get("role", "")) == "augur" and int(e.get("day", -1)) == 2:
			return e
	return {}

func _poison(w, id: String) -> void:
	w.scripted["poison"] = {"2": id}

func _order() -> void:
	var f: Dictionary = _night()
	if f.is_empty():
		return
	var w = f.w
	var is_poison := func(e): return e.type == "poison"
	var is_kill := func(e): return e.type == "think" and str(e.get("data", {}).get("topic", "")) == "kill_choice"
	var is_read := func(e): return e.type == "info" and e.actor == f.a.id
	_poison(w, f.a.id)
	var from: int = w.dlog.entries.size()
	w.resolve_night()
	var p: int = _at(w, from, is_poison)
	var r: int = _at(w, from, is_read)
	var k: int = _at(w, from, is_kill)
	check(p >= 0 and p < r and r < k, "the Poisoner strikes, the Augur learns, then the Demon chooses (%d, %d, %d)" % [p, r, k])
	var e: Dictionary = _reading(f.a)
	check(str(e.get("why", "")) == "poisoned", "tonight's poison breaks the reading (%s)" % str(e.get("why", "")))
	check(int(e.get("phase", -1)) == C.EVENING, "it stays dated to the day it read")
	# Poisoned last night and not tonight: the gift works.
	var g: Dictionary = _night()
	g.a.poisoned = true
	_poison(g.w, g.w.living_good().filter(func(m): return m != g.a)[0].id)
	g.w.resolve_night()
	var e2: Dictionary = _reading(g.a)
	check(not e2.is_empty() and bool(e2.get("true", false)) and str(e2.data.level) == "cold", "last night's poison has worn off: it reads true (%s)" % str(e2.get("data", {})))
	# Off the script, as before: the Demon first.
	var o: Dictionary = _night(false)
	_poison(o.w, o.a.id)
	from = o.w.dlog.entries.size()
	o.w.resolve_night()
	check(_at(o.w, from, is_kill) >= 0 and _at(o.w, from, is_kill) < _at(o.w, from, is_poison), "with no Augur on the script the Demon chooses first")

func _bell() -> void:
	var f: Dictionary = _night(true, ["sexton"])
	if f.is_empty():
		return
	var w = f.w
	_poison(w, f.a.id)
	w.sexton_suppression_night = w.day   # tolled at the start of tonight (Sexton.try_toll)
	check(w.is_minion_suppressed(), "the bell holds tonight")
	w.resolve_night()
	var e: Dictionary = _reading(f.a)
	check(not e.is_empty() and bool(e.get("true", false)) and str(e.data.level) == "cold", "the bell stops the Poisoner, so the reading stands (%s)" % str(e.get("data", {})))

func _lean() -> void:
	var f: Dictionary = _night()
	if f.is_empty():
		return
	var w = f.w
	w.phase = C.NIGHT
	var d = w.demon()
	var n = w.living_good().filter(func(m): return m != f.a and not Evil.believed_veteran(w, m))[0]
	check(not Evil.kill_parts(w, d, n, false).has("just_poisoned"), "not poisoned tonight: no lean")
	Evil.note_poisoned(w, n.id)
	check(is_equal_approx(float(Evil.kill_parts(w, d, n, false).get("just_poisoned", 0.0)), Tuning.Evil.KILL_JUST_POISONED), "just poisoned: the Demon leans away")
	check(not Evil.kill_parts(w, d, n, false, false).has("just_poisoned"), "a Hexer by day has no such reason")
	# A claimed Veteran, the only one worth going for: the Poisoner breaks its gift first, unasked.
	var v = w.living_good().filter(func(m): return m != f.a and m != n)[0]
	v.role = "veteran"   # injected: the deal may hold none
	FixtureSeeds.inject_claim(v, "veteran")
	# Injected: everyone else was just poisoned, so the Veteran is the one the Demon would go for.
	for m in w.living_good():
		if m != v:
			Evil.note_poisoned(w, m.id)
	check(Evil._veteran_to_break(w) == v.id, "the Poisoner breaks their gift first, unasked")
	# A Hexer's victim is drawn from its hexed place, never chosen: nothing to settle, unless a Maniac hunts for it
	# (Codex on #1404). Injected: the Demon's and a Minion's roles.
	var was: String = d.role
	d.role = "daykiller"
	check(Evil._veteran_to_break(w) == "", "but not for a Hexer, which doesn't choose whom it kills")
	var mn = w.evil_team().filter(func(m): return m != d)[0]
	var mn_was: String = mn.role
	mn.role = "maniac"
	check(Evil._veteran_to_break(w) == v.id, "unless a Maniac hunts in its place")
	mn.role = mn_was
	d.role = was
	var before: Dictionary = Evil.kill_parts(w, d, v, false)
	Evil.note_poisoned(w, v.id)
	var after: Dictionary = Evil.kill_parts(w, d, v, false)
	check(before.has("veteran_first_attack_wasted") and after.has("veteran_with_poison") and not after.has("just_poisoned"), "a suspected Veteran is worth attacking once poisoned tonight, and isn't leaned away from")

func _evening_hot() -> void:
	var f: Dictionary = _night()
	if f.is_empty():
		return
	var w = f.w
	var d = w.demon()
	var other = w.living_good().filter(func(m): return m != f.a)[0]
	f.a.history[w.time_key(2, C.AFTERNOON)] = "home:" + f.a.home_block
	for m in [f.a, d, other]:
		m.history[w.time_key(2, C.EVENING)] = "tavern"
	for ph in [C.MORNING, C.AFTERNOON]:
		d.history[w.time_key(2, ph)] = "home:" + d.home_block   # nobody met it earlier in the day
	_poison(w, other.id)
	w.resolve_night()
	var e: Dictionary = _reading(f.a)
	check(str(e.get("data", {}).get("level", "")) == "hot" and int(e.data.phase) == C.EVENING, "it reads the evening, the first free part it spent out (%s)" % str(e.get("text", "")))
	check("evening" in str(e.get("text", "")), "and says so")
	var crowd: Array = w.evil_plan.get("augur_crowd", [])
	check(crowd.size() == 2 and f.a.id in crowd and other.id in crowd, "the Demon suspects whom it shared the evening with (%s)" % str(crowd))

func _group() -> void:
	var f: Dictionary = _night()
	if f.is_empty():
		return
	var hot := {"role": "augur", "day": 2, "data": {"level": "hot", "phase": C.MORNING, "loc": "wharf"}}
	var warm: Dictionary = hot.duplicate(true)
	warm.data.level = "warm"
	check(MindDefence._reading_group(f.w, hot, f.a.id).size() >= 2 and MindDefence._reading_group(f.w, warm, f.a.id).is_empty(), "a Hot points at the others who were there; a Warm points at nobody")
