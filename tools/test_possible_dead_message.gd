extends SceneTree
## A made-up message from the dead, evil's or a broken Medium's, is one that person could have learned while they lived
## (Michael, Dec 27; playtest 54667: a Gravedigger killed on the first night "learned" what someone hanged the next day had been).
## Every gift a Medium can relay is tried on every soul the Demon took in a few dealt games.

const C = preload("res://sim/content.gd")
const Evil = preload("res://sim/evil.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const DRAWS: int = 25
const GAMES: int = 7

var checks: int = 0
var broken: Dictionary = {}    # what a broken Medium said, by kind
var bad_broken: Array = []
var fails: int = 0


func _check(ok: bool, what: String) -> void:
	checks += 1
	if ok:
		print("  ok: ", what)
	else:
		fails += 1
		printerr("  FAIL: ", what)


## The town's own record of the day, written out here so that the test doesn't lean on the code it checks.
func _place(w, n, day: int, ph: int) -> String:
	var loc: String = str(n.history.get(w.time_key(day, ph), ""))
	return loc if C.LOCATIONS.has(loc) else ""


## What's impossible about the reading, or "".
func _wrong(w, dd, e: Dictionary) -> String:
	var role: String = str(e.role)
	var def = C.role_def(role)
	var day: int = int(e.day)
	var ph: int = int(e.get("phase", C.NIGHT))
	var d: Dictionary = e.data
	# The Demon takes them at night, after that night's readings.
	if day > int(dd.death_day):
		return "a reading from after their death"
	if not def.is_valid_gift_time({"day": day, "phase": ["morning", "afternoon", "evening", "night"][ph]}):
		return "a gift that doesn't work then (day %d, part %d)" % [day, ph]
	if d.has("executed") and int(w.by_id[d.executed].death_day) != day:
		return "a hanging on another day (hanged on day %d, read on night %d)" % [w.by_id[d.executed].death_day, day]
	if role == "coroner" and d.has("align") and int(w.by_id[d.target].death_day) != day - 1:
		return "a list about someone who hadn't died the day before"
	if d.has("nominee") and not w.public_log.any(func(p): return str(p.get("kind", "")) == "nomination" and int(p.day) == day and str(p.by) == d.nominator and d.nominee in p.subjects):
		return "a nomination nobody made that day"
	if role in ["dowser", "diviner"]:
		if _place(w, dd, day, ph) == "" or w.loc_block(_place(w, dd, day, ph)) != d.block:
			return "a street they weren't on"
		for id in d.group:
			if _place(w, w.by_id[id], day, ph) == "" or w.loc_block(_place(w, w.by_id[id], day, ph)) != d.block:
				return "%s, who wasn't in the crowd" % id
	if role == "augur" and _place(w, dd, day, int(d.phase)) != d.loc:
		return "a place they weren't at"
	return ""


## A broken Medium's messages about `dd`: as dealt, as a Monitor, who sees nobody from their window, and when the Demon was hidden every night (both
## injected). Each must be false, and possible.
func _broken(w, dd, targets: Array) -> void:
	var med = w.living_good()[0]
	var MD = C.role_def("medium")
	var was: Array = [dd.role, w.dark_nights, dd.claimed_role]
	for how in ["as dealt", "a Monitor", "in the dark"]:
		dd.role = "monitor" if how == "a Monitor" else was[0]
		w.dark_nights = {0: {"marked": false}, 1: {"marked": false}, 2: {"marked": false}, 3: {"marked": false}} if how == "in the dark" else was[1]
		for k in DRAWS:
			w.evil_plan["medium_frames"] = 0
			dd.claimed_role = ["dowser", "diviner", "seer", "surveyor", "archivist", "gravedigger"][k % 6]
			for it in [MD._broken_item(w, med, dd, w.storyteller), MD.medium_item(w, med, dd, true, load("res://sim/mind.gd"))]:
				if it.is_empty():
					continue
				broken[str(it.type)] = int(broken.get(str(it.type), 0)) + 1
				var bad: String = ""
				if not it.get("lie", false):
					bad = "a true message"
				elif it.type == "sighting":
					var h: String = str(dd.history.get(w.time_key(int(it.night), C.NIGHT), "home"))
					var out: bool = h.begins_with("night:")
					if it.block != (h.substr(6) if out else dd.home_block) or (not out and dd.role == "monitor") or int(it.night) > int(dd.death_day):
						bad = "a sighting they couldn't have had"
					elif str(w.by_id[it.who].history.get(w.time_key(int(it.night), C.NIGHT), "home")).begins_with("night:"):
						bad = "a sighting of someone really out"
				elif it.type == "reading":
					bad = _wrong(w, dd, it.entry)
					var d: Dictionary = it.entry.data
					var evil: int = d.get("group", []).filter(func(id): return w.by_id[id].is_evil()).size()
					if it.entry.role == "dowser" and int(d.count) == evil:
						bad = "a true count"
				if bad != "":
					bad_broken.append("%s, %s: %s" % [how, bad, it])
	# One who could have seen nobody and distrusted everyone living (injected): no distrust to make up, so nothing is named.
	dd.role = "monitor"
	var hist: Dictionary = dd.history
	dd.history = {}   # and never out themselves
	var susp: Dictionary = dd.suspicion
	dd.suspicion = {}
	for m in w.living():
		dd.suspicion[m.id] = 0.6
	var none: Dictionary = MD.medium_item(w, med, dd, true, load("res://sim/mind.gd"))
	if none.type != "nothing":
		bad_broken.append("distrusting everyone: %s" % str(none))
	dd.suspicion = susp
	dd.history = hist
	dd.role = was[0]
	w.dark_nights = was[1]
	dd.claimed_role = was[2]


func _initialize() -> void:
	var made: Dictionary = {}      # gift -> readings made up
	var wrong: Dictionary = {}     # gift -> the first impossible one
	var sights: int = 0
	var bad_sights: Array = []
	var later_hanging: int = 0
	var gifts: Array = C.ROLES.keys().filter(func(r): return str(C.ROLES[r].get("align", "")) == "good" and C.has_readings(r))
	for i in GAMES:
		var g = FixtureSeeds.play_to_meeting(FixtureSeeds.SEEDS_FROM + i, 3)
		if g == null or g.w == null:
			continue
		var w = g.w
		var teller = w.evil_team().filter(func(n): return n.alive)[0]
		var hanged: Array = w.npcs.filter(func(n): return not n.alive and n.death_cause == "executed")
		for dd in w.npcs.filter(func(n): return not n.alive and n.death_cause == "demon"):
			if hanged.any(func(h): return int(h.death_day) > int(dd.death_day)):
				later_hanging += 1
			# Any of the living may be the one framed: who stands where is what makes a reading possible.
			var targets: Array = w.living_good().map(func(n): return n.id)
			# Claims of each gift in turn, set directly: a deal has only a few of them, and evil only goes by the claim.
			var was: Array = [dd.claimed_role, dd.claim_public]
			dd.claim_public = true
			for role in gifts:
				dd.claimed_role = role
				for k in DRAWS:
					var r: Dictionary = Evil._fake_dead_reading(w, teller, dd, role, targets[k % targets.size()], maxi(0, int(dd.death_day) - 1))
					if r.is_empty():
						continue
					made[role] = int(made.get(role, 0)) + 1
					var why: String = _wrong(w, dd, r.entry)
					if why != "" and not wrong.has(role):
						wrong[role] = "%s: %s" % [why, r.entry.text]
			dd.claimed_role = "seer"
			for k in DRAWS * 2:
				w.evil_plan["medium_frames"] = 0
				var it: Dictionary = Evil._fake_medium_item(w, teller, dd, targets[k % targets.size()]).get("item", {})
				if str(it.get("type", "")) == "sighting":
					sights += 1
					# Evil goes by what the town knows of where they were.
					var known: Dictionary = load("res://sim/take_back.gd").seen_out(w, dd)
					if it.block != str(known.get(int(it.night), dd.home_block)) or int(it.night) > int(dd.death_day):
						bad_sights.append(it)
			_broken(w, dd, targets)
			dd.claimed_role = was[0]
			dd.claim_public = was[1]
	print("  readings made up: ", made)
	_check(later_hanging > 0, "some of the dead were killed before a hanging they couldn't have read (%d)" % later_hanging)
	for role in gifts:
		_check(not wrong.has(role), "the late %s: every made-up reading could have been learned (%d)%s" % [C.role_name(role), int(made.get(role, 0)), "; " + str(wrong[role]) if wrong.has(role) else ""])
	for role in ["seer", "archivist", "monitor", "psychologist", "confessor", "registrar", "coroner", "gravedigger", "dowser", "diviner", "augur", "nightwatch"]:
		_check(int(made.get(role, 0)) > 0, "the late %s still has made-up readings" % C.role_name(role))
	_check(sights > 0 and bad_sights.is_empty(), "every made-up sighting is on the street the town would put the dead on, before they died (%d)%s" % [sights, "" if bad_sights.is_empty() else "; " + str(bad_sights[0])])
	_check(int(broken.get("sighting", 0)) > 0 and int(broken.get("reading", 0)) > 0 and int(broken.get("suspicion", 0)) > 0 and bad_broken.is_empty(),
		"a broken Medium's messages are all false, and all possible (%s)%s" % [str(broken), "" if bad_broken.is_empty() else "; %d weren't: %s" % [bad_broken.size(), bad_broken[0]]])
	print("test_possible_dead_message: %d/%d passed" % [checks - fails, checks])
	quit(1 if fails > 0 else 0)
