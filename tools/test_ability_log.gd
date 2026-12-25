## The game's own record of which abilities chose whom (sim/ability_log.gd; the Coroner, Michael, Dec 25):
## checked against the dev log night by night, then case by case.
##   godot --headless --path . --script res://tools/test_ability_log.gd
extends SceneTree
const Seeds = preload("res://tools/fixture_seeds.gd")
const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const AbilityLog = preload("res://sim/ability_log.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

## The default script with `forced` dealt; `demon`, when given, in place of its Demon.
static func dealt_from(forced: Array, demon: String = ""):
	var s = ScriptDef.default_script()
	s.name = "Ability record test"
	for r in forced:
		var side: Array = s.minions if C.is_minion(r) else s.town
		if not r in side:
			side.append(r)
	if demon != "":
		s.demons = [demon]
	s.forced = forced
	return s

## What the dev log says each ability did, as "role:who:day": an account written apart from the record.
static func logged(w) -> Array:
	var out: Array = []
	for e in w.dlog.entries:
		var d: Dictionary = e.get("data", {})
		var row = func(role: String, who: String) -> void: out.append("%s:%s:%d" % [role, who, int(e["day"])])
		match str(e["type"]):
			"protect":
				if e["actor"] != "player":
					row.call("warden", e["target"])
			"poison": row.call("poisoner", e["target"])
			"changeling_tour":
				if e["target"] != "":
					row.call("changeling", e["target"])
			"info":
				if d.get("why", "") in ["poisoned", "delusional"] or str(d.get("role", "")) == "confessor":
					continue
				var data: Dictionary = d.get("data", {})
				match str(d.get("role", "")):
					"seer", "archivist", "clerk", "rumormonger":
						for id in data["pair"]: row.call(d["role"], id)
					"chronicler":
						for id in data["trio"]: row.call("chronicler", id)
					"registrar":
						if data.has("target"): row.call("registrar", data["target"])
	out.sort()
	return out

static func recorded(w, leave_out: Array) -> Array:
	var out: Array = []
	for r in w.ability_log:
		if r.works and not r.role in leave_out:
			for id in r.who:
				out.append("%s:%s:%d" % [r.role, id, int(r.day)])
	out.sort()
	return out

## The attacks of a finished stretch of play, from the dev log: "who:day".
static func attacks_logged(w) -> Array:
	var out: Array = []
	for e in w.dlog.entries:
		var by_visit: bool = str(e["type"]) == "kill" and w.breath_visitors.has(e["target"])  # written down on the visit
		if str(e["type"]) in ["kill", "kill_failed", "breath"] and not by_visit:
			out.append("%s:%d" % [e["target"], int(e["day"])])
	out.sort()
	return out

const KILLERS: Array = ["demon", "daykiller", "breathstealer", "vindictus", "maniac"]

static func attacks_recorded(w) -> Array:
	var out: Array = []
	for r in w.ability_log:
		if r.role in KILLERS:
			out.append("%s:%d" % [r.who[0], int(r.day)])
	out.sort()
	return out

func _run() -> void:
	# --- a fixed cohort: one seven-person deal of each kind, four nights each. The nights are the game's own, run one
	# after another without the days between (whole days take minutes); a Hexer's hex, laid by day, is injected.
	var seen: Dictionary = {}
	var nights: int = 0
	var stopped: int = 0
	for deal in [[["seer", "clerk", "rumormonger", "archivist"], ""], [["warden", "registrar", "chronicler", "confessor"], ""],
			[["warden", "maniac", "changeling"], ""], [["seer"], "daykiller"], [["warden"], "breathstealer"]]:
		var differ: Array = []
		for seed_v in [1]:
			var g = Seeds.Game.new()
			g.detailed_logging = false
			g.new_case(seed_v, 7, dealt_from(deal[0], deal[1]))
			var w = g.w
			for i in range(3):
				w.day += 1
				var dk = w.demon()
				if dk.role == "daykiller":
					dk.hex_day = w.day
					dk.hex_loc = w.living_good()[0].work
				if i == 1:  # an attack that's stopped: whom it goes for, and the ward at their door, are injected
					w.player_ward = w.living_good()[0].id
					w.scripted = {"kills": {str(w.day): w.player_ward}}
				w.resolve_night()
				w.scripted = {}
			nights += w.day + 1
			stopped += w.dlog.entries.filter(func(e): return e["type"] == "kill_failed").size()
			for r in w.ability_log:
				seen[r.role] = int(seen.get(r.role, 0)) + 1
			if recorded(w, KILLERS + ["confessor"]) != logged(w) or attacks_recorded(w) != attacks_logged(w):
				differ.append(seed_v)
				print("  seed %d\n   record %s\n   log    %s\n   attacks %s v %s" % [seed_v, recorded(w, KILLERS + ["confessor"]), logged(w), attacks_recorded(w), attacks_logged(w)])
			# The Confessor by whom it summoned, remembered or not.
			for r in w.ability_log:
				if r.role == "confessor" and not w.by_id[r.who[0]].summoned_nights.has(int(r.day)):
					differ.append("confessor %d" % seed_v)
		check(differ.is_empty(), "%s %s: the record says what the game did (differs: %s)" % [deal[0], deal[1], differ])
	check(nights >= 15 and stopped > 0, "%d nights, with %d attacks stopped and still on the record" % [nights, stopped])
	print("  rows seen: %s" % seen)
	for r in ["seer", "archivist", "clerk", "rumormonger", "registrar", "chronicler", "confessor", "warden", "demon", "daykiller", "breathstealer", "maniac", "changeling", "poisoner"]:
		check(int(seen.get(r, 0)) > 0, "the %s is on the record" % r)
	for r in seen:
		check(r in AbilityLog.READS or r in KILLERS or r in ["confessor", "warden", "martyr", "poisoner", "changeling", "revenant"], "%s chooses people" % r)
	_cases()
	print("\n%d checks, %d failed" % [checks, fails])
	quit(1 if fails > 0 else 0)

## One at a time, in a real deal. Injected throughout: who is broken, who the bell stopped and whom each
## ability is turned on, set by hand so that each case is the one tested.
func _cases() -> void:
	var found: Dictionary = Seeds.search_deal(func(g):
		var w = g.w
		var ok: bool = ["seer", "poisoner", "confessor", "revenant", "martyr"].all(func(r): return w.living_with_role(r) != null)
		return {"ok": true} if ok and w.npcs.all(func(n): return n.secret_mod != "delusional") else {}, 10, 1, 60,
		func(): return dealt_from(["seer", "confessor", "martyr", "poisoner", "revenant"]))
	check(not found.is_empty(), "a town with a Seer, Confessor, Martyr, Poisoner and Revenant")
	if found.is_empty():
		return
	var w = found.g.w
	var seer = w.living_with_role("seer")
	var conf = w.living_with_role("confessor")
	var mart = w.living_with_role("martyr")
	var pois = w.living_with_role("poisoner")
	var rev = w.living_with_role("revenant")
	var others: Array = w.living_good().filter(func(n): return not n in [seer, conf, mart])
	var a = others[0]
	var b = others[1]
	w.ability_log = []
	w.phase = C.NIGHT
	for n in w.npcs:
		n.poisoned = false
	var last := func() -> Dictionary: return w.ability_log[-1] if not w.ability_log.is_empty() else {}

	w._add_info(seer, {"data": {"pair": [a.id, b.id], "yes": false}, "text": "test"})
	check(AbilityLog.roles_on(w, a.id) == ["seer"] and AbilityLog.roles_on(w, b.id) == ["seer"], "a Seer's reading chose both it looked at")
	w._add_info(seer, {"data": {"pair": [a.id, b.id], "yes": false}, "text": "test"})
	check(AbilityLog.roles_on(w, a.id) == ["seer"], "twice is still one Seer on the list")

	w.ability_log = []
	seer.poisoned = true
	w._add_info(seer, {"data": {"pair": [a.id, b.id], "yes": false}, "text": "test"})
	seer.poisoned = false
	check(last.call().get("why", "") == "poisoned" and AbilityLog.roles_on(w, a.id).is_empty(), "a poisoned reading is kept, and doesn't count, though its holder has since recovered")

	w.ability_log = []
	var was_seer: String = seer.role
	seer.role = "gainsayer"
	w._add_info(seer, {"data": {"minion": "scion", "secret": "", "person": a.id}, "text": "test"})
	w._add_info(seer, {"data": {"minion": "", "secret": "marked", "person": ""}, "text": "test"})
	seer.role = was_seer
	check(AbilityLog.roles_on(w, a.id) == ["gainsayer"] and w.ability_log.size() == 1, "a Gainsayer chose whom it was told of; a burden it tells later chose nobody")

	w.ability_log = []
	conf.confessor_last = a.id
	w._add_info(conf, {"data": {"forgot": true}, "text": "test"})
	check(AbilityLog.roles_on(w, a.id) == ["confessor"], "a Confessor that forgets still summoned them")

	w.ability_log = []
	w._land_poison(pois, a.id)
	check(AbilityLog.roles_on(w, a.id) == ["poisoner"], "whom the Poisoner poisoned")
	a.poisoned = false
	w.ability_log = []
	w.sexton_suppression_night = w.day
	w._land_poison(pois, a.id)
	w.sexton_suppression_night = -1
	check(not a.poisoned and last.call().get("why", "") == "bell" and AbilityLog.roles_on(w, a.id).is_empty(), "one the bell stopped is kept, and doesn't count")

	w.ability_log = []
	C.role_def("revenant").trigger_curse(w, rev, {"yes": [a.id]}, load("res://sim/mind.gd"))
	check(AbilityLog.roles_on(w, a.id) == ["revenant"], "whom the curse turned")

	# A Scion that rose: its kills are the Demon's, and those before are not.
	w.ability_log = []
	var was: String = rev.role
	rev.role = "scion"
	C.role_def("scion").promote_to_demon(w, rev)
	AbilityLog.note(w, rev, [b.id])
	check(AbilityLog.roles_on(w, b.id) == [str(w.demon().role)], "a risen Scion is written down as the Demon it became")
	rev.role = was

	# Death: a night the Demon killed them counts in full; a hanging ends it before that night.
	w.ability_log = []
	w.phase = C.EVENING
	AbilityLog.note(w, mart, [b.id])
	w.phase = C.NIGHT
	AbilityLog.note(w, seer, [b.id])
	b.alive = false
	b.death_day = w.day
	b.death_cause = "demon"
	check(AbilityLog.roles_on(w, b.id) == ["martyr", "seer"], "killed that night: everything that night counts")
	b.death_cause = "executed"
	check(AbilityLog.roles_on(w, b.id) == ["martyr"], "hanged that day: the Martyr's offer counts, the night after doesn't")
	w.day += 1
	AbilityLog.note(w, conf, [b.id])
	b.death_cause = "demon"
	check(AbilityLog.roles_on(w, b.id) == ["martyr", "seer"], "nothing after their death does")
	check(AbilityLog.roles_on(w, seer.id).is_empty(), "chosen by nobody: an empty list")
