## The Confessor's summons, the sim side (docs/design/confessor_rework.md; Michael, Nov 22 and 28):
##   - each night it summons one living person, never the same one two nights running;
##   - they meet at the summoned's workplace (CONFESSOR_SUMMON_WORKPLACE of the time) or one of its
##     two haunts; both walk there, and the reading names the place;
##   - the summoned goes in a trance: it believes it stayed home (its own record says home) and
##     remembers no one it passed;
##   - an evil soul summoned still does its own night's work after: its path runs home, the
##     summons, its errand;
##   - a walk with a route of its own (the Lamplighter's lamp route, the Sexton's toll) keeps all of
##     it, as one walker (Codex on #642).
##   godot --headless --path . --script res://tools/test_confessor_summons.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Mind = preload("res://sim/mind.gd")

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

## A deal with a good Confessor, healthy, on day `d`.
func _world(sd: int, d: int = 1):
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(sd, 10)
	var w = g.w
	w.day = d
	var goods: Array = w.living_good()
	for x in w.npcs:
		if x.role == "confessor":
			x.role = "clerk"
	var cf = goods[0]
	cf.role = "confessor"
	cf.alignment = "good"
	cf.poisoned = false
	cf.secret_mod = ""
	cf.info_log = []
	return {"g": g, "w": w, "cf": cf}

func _init() -> void:
	_not_twice_running()
	_place_split()
	_night_walk()
	_evil_still_acts()
	_own_routes_kept()
	print("Confessor summons: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _not_twice_running() -> void:
	var ok := true
	var cases := 0
	for sd in range(8000, 8030):
		var s: Dictionary = _world(sd)
		var rdef = C.role_def("confessor")
		var a: String = rdef.pick_targets(s.w, s.cf, Mind)
		var b: String = rdef.pick_targets(s.w, s.cf, Mind)
		cases += 1
		ok = ok and a != "" and b != "" and a != b
	_check(cases >= 20 and ok, "never the same person two nights running")

func _place_split() -> void:
	var work := 0
	var haunt := 0
	var total := 0
	for sd in range(8100, 8160):
		var s: Dictionary = _world(sd)
		for t in s.w.living():
			if t == s.cf or not C.LOCATIONS.has(str(t.work)) or t.haunts.is_empty():
				continue
			var loc: String = C.role_def("confessor").summons_place(s.w, t)
			total += 1
			if loc == str(t.work):
				work += 1
			elif loc in t.haunts:
				haunt += 1
	var p: float = float(work) / maxf(1.0, float(total))
	print("summons at the workplace: %d of %d (%.2f); at a haunt %d" % [work, total, p, haunt])
	_check(total >= 200 and work + haunt == total and absf(p - Tuning.Roles.CONFESSOR_SUMMON_WORKPLACE) < 0.06, "the workplace a third of the time, a haunt otherwise")

func _night_walk() -> void:
	var cases := 0
	var walked := true
	var reading := true
	var trance := true
	var blind := true
	var no_glimpse := true
	var first_glimpse := ""
	var excused := true
	var blamed := 0
	var unblamed := 0
	var trance_cases := 0
	for sd in range(8200, 8240):
		var s: Dictionary = _world(sd, 2)
		var w = s.w
		w.resolve_night()
		if w.confessor_loc == "" or not s.cf.alive:
			continue
		var t_id: String = str(s.cf.confessor_last)
		if t_id == "" or not w.by_id.has(t_id):
			continue
		var t = w.by_id[t_id]
		if t.is_evil():
			continue
		cases += 1
		var blk: String = C.loc_block(w.confessor_loc)
		# The Confessor meets the one it called; it holds no sighting of them besides (playtest 84166).
		no_glimpse = no_glimpse and not s.cf.beliefs.any(func(b): return b.get("kind", "") == "saw" and str(b.get("who", "")) == t_id and int(b.get("day", -1)) == w.day and int(b.get("phase", -1)) == C.NIGHT)
		if not no_glimpse and first_glimpse == "":
			first_glimpse = "seed %d: %s" % [sd, str(s.cf.beliefs.filter(func(b): return str(b.get("who", "")) == t_id and int(b.get("day", -1)) == w.day))]
		# A sighting of them that night, from a Confessor who has told of calling them, is no lie to them. The same
		# words before it has told are judged as anyone's. The reading and the claim are placed directly.
		if blamed + unblamed < 5:  # the judge is asked each time, so a few cases are enough
			var LG = preload("res://sim/lie_guilt.gd")
			var saying := {"kind": "sighting", "night": w.day, "block": blk}
			if LG.guilt(w, t, s.cf.id, saying) > 0.0:
				blamed += 1
			else:
				unblamed += 1
			s.cf.claim_public = true
			s.cf.claimed_role = "confessor"
			s.cf.info_log.append({"role": "confessor", "day": w.day, "data": {"target": t_id, "good": true}, "text": "", "shared": true})
			excused = excused and LG.guilt(w, t, s.cf.id, saying) == -1.0 and not LG.told_summons(w, s.cf, t_id, w.day)
			s.cf.info_log.pop_back()
			s.cf.claim_public = false
			s.cf.claimed_role = ""
		var cw: Array = w.night_walkers.filter(func(wk): return wk["id"] == s.cf.id)
		var tw: Array = w.night_walkers.filter(func(wk): return wk["id"] == t.id)
		walked = walked and not cw.is_empty() and cw[0]["block"] == blk and not tw.is_empty() and blk in tw[0]["path"]
		var e: Array = s.cf.info_log.filter(func(x): return x.get("role", "") == "confessor" and int(x.get("day", -1)) == 2)
		reading = reading and not e.is_empty() and str(e[0].get("data", {}).get("loc", "")) == w.confessor_loc and C.loc_name(w.confessor_loc) in str(e[0].get("text", ""))
		# Out for nothing else, it believes it stayed home, and saw no one. (A night-walker summoned,
		# such as a Night Watch, still goes on to its own errand, and remembers that.)
		if tw.size() == 1 and str(tw[0]["why"]).begins_with("summoned by the Confessor"):
			trance_cases += 1
			trance = trance and str(t.history.get(w.time_key(2, C.NIGHT), "")) == "home:" + t.home_block and t.summoned_nights.has(2)
			blind = blind and not t.beliefs.any(func(b): return b.get("kind", "") == "saw" and int(b.get("day", -1)) == 2 and b.get("phase", -1) == C.NIGHT)
	_check(cases >= 10 and walked, "the Confessor and the one it summons walk to the meeting place's block")
	_check(reading, "the reading names the place (data.loc, and its text)")
	_check(trance_cases >= 5 and trance, "the summoned believes it stayed home: its own record says home (%d cases)" % trance_cases)
	_check(blind, "in a trance, it saw no one that night")
	_check(no_glimpse, "the Confessor holds no sighting of the one it called %s" % first_glimpse)
	_check(blamed > 0 and excused, "a sighting of them from a Confessor who has told of the summons is no lie to them (%d would have been doubted before it told)" % blamed)

func _evil_still_acts() -> void:
	var cases := 0
	var ok := true
	for sd in range(8300, 8400):
		var s: Dictionary = _world(sd, 2)
		var w = s.w
		var d = w.demon()
		# Force the summons onto the Demon tonight, whatever the pick would have been.
		s.cf.confessor_last = ""
		w.resolve_night()
		if s.cf.confessor_last != d.id:
			continue
		var dw: Array = w.night_walkers.filter(func(wk): return wk["id"] == d.id)
		if dw.is_empty() or w.confessor_loc == "":
			continue
		cases += 1
		var blk: String = C.loc_block(w.confessor_loc)
		var path: Array = dw[0]["path"]
		ok = ok and blk in path and path[-1] == d.night_block and d.summoned_nights.has(2) and str(d.history.get(w.time_key(2, C.NIGHT), "")).begins_with("night:")
	print("Demon summoned and out on its own errand: %d cases" % cases)
	_check(cases >= 2 and ok, "an evil soul summoned still does its own night's work: home, the summons, its errand")

## Codex on #642: a summoned Lamplighter keeps its whole lamp route, and a summoned Sexton on a toll
## night is one walker, not two (a Lamplighter or Night Watch counting walkers counts it once).
func _own_routes_kept() -> void:
	var lamp_cases := 0
	var sx_cases := 0
	var ok := true
	for sd in range(8400, 8420):
		for which in ["lamplighter", "sexton"]:
			var s: Dictionary = _world(sd, 2)
			var w = s.w
			var others: Array = w.living_good().filter(func(x): return x != s.cf)
			if others.is_empty():
				continue
			var t = others[0]
			for x in w.npcs:
				if x != t and x.role == which:
					x.role = "clerk"
			t.role = which
			t.poisoned = false
			var lamp = t if which == "lamplighter" else null
			if which == "sexton":
				w.sexton_tolled_night = w.day
			w._night_movement("", "", null, "", null, "", null, "", lamp, s.cf, t.id, null, false)
			if w.confessor_loc == "":
				continue
			var blk: String = C.loc_block(w.confessor_loc)
			var tw: Array = w.night_walkers.filter(func(wk): return wk["id"] == t.id)
			var path: Array = tw[0]["path"] if tw.size() == 1 else []
			var all_blocks: bool = C.BLOCKS.keys().all(func(b): return b in path)
			ok = ok and tw.size() == 1 and blk in path and all_blocks and t.summoned_nights.has(2)
			if which == "lamplighter":
				lamp_cases += 1
			else:
				sx_cases += 1
	_check(lamp_cases >= 10 and sx_cases >= 10 and ok, "a summoned Lamplighter or tolling Sexton keeps its whole route, as one walker (%d, %d cases)" % [lamp_cases, sx_cases])
