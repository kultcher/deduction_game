## Whose hearth a Medium visits, and what it learns there, are the Storyteller's choices (Michael, Dec 29; docs/roles/medium.md, Part 1): the most useful
## thing left, or leaning evil something true that misleads. Never a sighting the dead told the town, and "they were home" only when nothing better is left.
## A broken one puts a good person who was home out on a night, someone suspected first.
##   godot --headless --path . --script res://tools/test_medium_picks.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Evil = preload("res://sim/evil.gd")
const Mind = preload("res://sim/mind.gd")
const LiveEvidence = preload("res://workshop/live_evidence.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const C = preload("res://sim/content.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	_run()
	print("The Medium's picks: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


func _saw(who, night: int) -> Dictionary:
	return {"kind": "saw", "who": who.id, "block": who.home_block, "day": night, "phase": C.NIGHT, "how": "window", "text": ""}


## Killed by the Demon on `day`, knowing nothing but what's given, with their gift told to the town already. Injected, to look at the choice alone.
func _kill(m, day: int, sightings: Array = [], readings: Array = []) -> void:
	m.alive = false
	m.death_cause = "demon"
	m.death_day = day
	m.beliefs = sightings
	m.info_log = readings
	m.warden_log = {}
	m.told_to = {}
	m.claimed_role = m.role
	m.claim_public = true
	for id in m.suspicion:
		m.suspicion[id] = 0.0


func _lean(w, lean: String) -> void:
	w.storyteller.mode = lean
	w.storyteller.lean = lean


## Their real gift, or a Burden they never told, once nothing better is left (Michael, Dec 29 and 30; row 5). The Burdens are given by hand; the
## words are Michael's (Dec 31).
func _untold(w, med, a, b, c, evil, hears: Callable) -> void:
	var rd = C.role_def("medium")
	var nm: Callable = func(id): return w.by_id[id].name
	var said := func(it: Dictionary) -> Array: return [rd.medium_text(w, a, it), rd.short_text({"dead": a.id, "item": it}, "", nm)]
	a.history.erase(w.time_key(1, C.NIGHT))   # home on their last night
	var at := "communing with the dead at %s's hearth, " % a.name
	_kill(a, 2, [_saw(c, 1)])
	a.claim_public = false
	a.claimed_role = ""
	check(hears.call(a).type == "sighting", "what they saw comes before their gift")
	var gift: Dictionary = hears.call(a)
	check(gift == {"type": "gift", "role": a.role, "lie": false}, "then the gift they never told (%s)" % gift)
	check(said.call(gift) == [at + "I learned their true gift: they were the %s" % C.role_name(a.role), "Late %s was the %s" % [a.name, C.role_name(a.role)]], "in Michael's words")
	check(hears.call(a).type == "home" and hears.call(a).type == "nothing", "then that they were home, and nothing more")
	# The town knows a gift from more than a claim.
	_kill(a, 2, [], [{"role": a.role, "day": 0, "shared": true, "text": "", "data": {}}])
	a.claim_public = false
	check(hears.call(a).type == "home", "a gift the town knows by what it showed them isn't news")
	_kill(a, 2)
	a.claimed_role = "seer" if a.role != "seer" else "clerk"
	check(hears.call(a).type == "gift", "one they lied about is")

	for x in [["marked", "Marked"], ["ill_omened", "Ill-Omened"], ["unrequited", ""]]:
		_kill(a, 2)
		a.secret_mod = x[0]
		a.burden_self_known = true
		a.beloved = c.id if x[0] == "unrequited" else ""
		var it: Dictionary = hears.call(a)
		var want: Array = [at + "I learned what they never told us: they were %s" % x[1], "Late %s was %s" % [a.name, x[1]]] if x[1] != "" else \
			[at + "I learned what they never told us: they were Unrequited, and it was %s they loved" % c.name, "Late %s loved %s (Unrequited)" % [a.name, c.name]]
		check(it.type == "burden" and it.secret == x[0] and str(it.get("beloved", "")) == a.beloved and said.call(it) == want, "a Burden they never told: %s" % said.call(it)[1])
		var kept: Dictionary = LiveEvidence.report_data("medium", {"dead": a.id, "item": it}).item
		check(kept.get("secret", "") == x[0] and str(kept.get("beloved", "")) == a.beloved, "and the board keeps what it says")
		check(hears.call(a).type == "home", "once")
		_kill(a, 2)
		a.secret_public = true
		check(hears.call(a).type == "home", "not one the town had heard of")
		a.secret_public = false
	_kill(a, 2)
	a.secret_mod = "delusional"
	a.burden_self_known = false
	check(hears.call(a).type == "home", "nor that they were Delusional, which they never knew")
	a.secret_mod = ""
	a.beloved = ""

	# Whose hearth, and which comes first.
	_kill(a, 1)
	_kill(b, 2)
	a.claim_public = false
	med.medium_visited = []
	check(rd.pick_targets(w, med, Mind) == a.id, "of two victims with nothing else to tell, the one whose gift isn't known")
	a.secret_mod = "marked"
	a.burden_self_known = true
	evil.claimed_role = a.role
	evil.claim_public = true
	check(hears.call(a).type == "gift", "a gift someone evil is claiming comes before a Burden")
	_kill(a, 1)
	a.claim_public = false
	_lean(w, "evil")
	check(hears.call(a).type == "burden", "and leaning evil, after it")
	_lean(w, "neutral")
	evil.claimed_role = ""
	evil.claim_public = false
	a.secret_mod = ""
	# Someone evil's hearth never gives either.
	_kill(evil, 2)
	evil.claim_public = false
	check(not rd._known(w, evil).any(func(it): return it.type in ["gift", "burden"]), "an evil victim's hearth gives neither")
	evil.alive = true
	evil.death_cause = ""
	evil.death_day = -1
	evil.claimed_role = ""


## A reading the town heard after the death, from someone they'd told, isn't heard again as "what they never told us" (playtest 11604). Injected: the dead
## one's watch, and what the town was told of it.
func _heard_since(w, a, b, hears: Callable) -> void:
	var rd = C.role_def("medium")
	var watch := func(day: int, who: String) -> Dictionary: return {"role": "nightwatch", "day": day, "shared": false, "true": true, "text": "I watched.", "data": {"block": "square", "who": who, "out": false}}
	var told := func(e: Dictionary) -> Dictionary: return {"by": w.living_good()[0].id, "src": a.id, "entry": e.duplicate(true)}
	_kill(a, 2, [], [watch.call(0, b.id)])
	a.claim_public = false
	w.relayed_readings = [told.call(watch.call(0, b.id))]
	var role_was: String = a.role
	a.role = "nightwatch"
	check(hears.call(a).type == "home", "a reading somebody passed on to the town isn't heard again, nor the gift that came with it")
	_kill(a, 2, [], [watch.call(0, b.id), watch.call(1, b.id)])
	check(hears.call(a).entry.day == 1, "one from another night is")
	_kill(a, 2, [], [watch.call(0, b.id)])
	w.relayed_readings = [told.call(watch.call(0, w.living_good()[1].id))]
	check(w.living_good()[1].id != b.id and hears.call(a).type == "reading", "and the real one, where what the town heard was made up")
	_kill(a, 2, [], [watch.call(0, b.id)])
	w.relayed_readings = [told.call(watch.call(0, b.id)).merged({"src": b.id}, true)]
	check(hears.call(a).type == "reading", "or was somebody else's")
	w.relayed_readings = []
	a.role = role_was

	# It says when the dead one's reading was from, in the line and on the card (playtest 11604).
	var nm: Callable = func(id): return w.by_id[id].name
	var at := "communing with the dead at %s's hearth, I heard what they never told us: " % a.name
	var says := func(e: Dictionary) -> Array:
		var it: Dictionary = {"type": "reading", "entry": e, "lie": false}
		return [rd.medium_text(w, a, it), rd.short_text({"dead": a.id, "item": it}, "", nm)]
	var first: Array = says.call(watch.call(1, b.id))
	check(first[0] == at + "on the first night, they watched the Square, and didn't see %s out" % b.name and "(Night Watch, night 1)" in first[1], "which night they watched: %s | %s" % first)
	check(says.call(watch.call(0, b.id))[0] == at + "the night before you arrived, they watched the Square, and didn't see %s out" % b.name, "the one before the Demonologist came")
	var crowd: Dictionary = {"role": "dowser", "day": 1, "phase": C.EVENING, "text": "on the Square I sensed a Minion among %s and %s" % [a.name, b.name], "data": {"group": [a.id, b.id], "yes": true, "block": "square"}}
	var by_day: Array = says.call(crowd)
	check(by_day[0].begins_with(at + "on the first day, in the evening, on the Square they sensed a Minion") and "(Dowser, day 1)" in by_day[1], "or which part of which day: %s" % by_day[0])
	var aug: String = C.role_def("augur").reading_text({"level": "cold", "phase": C.MORNING, "loc": "mill"}, 1)
	check(says.call({"role": "augur", "day": 1, "phase": C.EVENING, "text": aug, "data": {"level": "cold", "phase": C.MORNING, "loc": "mill"}})[0].count("first day") == 1, "and not twice, where the reading says so itself (%s)" % aug)


## The town suspects `ids` and nobody else (injected).
func _suspect(w, ids: Array) -> void:
	for m in w.living_good():
		for x in w.npcs:
			m.suspicion[x.id] = 0.9 if x.id in ids else 0.1


func _run() -> void:
	var found: Dictionary = Seeds.search_deal(func(g):
		var w = g.w
		var med = w.living_with_role("medium")
		if med == null or med.is_evil() or med.secret_mod != "":
			return {}
		var good: Array = w.living_good().filter(func(m): return m != med and m.secret_mod == "" and m.role != "monitor")
		return {"med": med, "good": good} if good.size() >= 5 else {}, 10, Seeds.SEEDS_FROM, 200, func():
			var s = ScriptDef.default_script()
			s.forced = ["medium"]
			return s)
	check(not found.is_empty(), "a deal with a good Medium and five other good people (setup only)")
	if found.is_empty():
		return
	var w = found.g.w
	var med = found.med
	var rd = C.role_def("medium")
	var a = found.good[0]
	var b = found.good[1]
	var c = found.good[2]
	var sus = found.good[3]
	var evil = w.npcs.filter(func(m): return m.is_evil())[0]
	w.day = 3
	w.phase = C.NIGHT
	for m in w.npcs:
		m.claim_public = false
		m.claimed_role = ""
	var hears := func(dead) -> Dictionary: return rd.medium_item(w, med, dead, false, Mind)

	# What it learns: of two sightings, the evil one, though it's the later.
	_lean(w, "neutral")
	_suspect(w, [evil.id])
	_kill(a, 2, [_saw(c, 0), _saw(evil, 1)])
	check(hears.call(a).who == evil.id, "of two people they saw out, it learns of the evil one first")
	check(hears.call(a).who == c.id, "and of the other on a later visit")
	var home: Dictionary = hears.call(a)
	check(home.type == "home" and int(home.night) == 1 and not home.lie, "with nothing else left, that they were home on their last night")
	check(hears.call(a).type == "nothing", "and then nothing more")
	_kill(a, 2, [_saw(c, 0), _saw(evil, 1)])
	_lean(w, "evil")
	check(hears.call(a).who == c.id, "leaning evil, the good person they saw out: true, but it misleads")
	_lean(w, "neutral")

	# Never one they told the town.
	_kill(a, 2, [_saw(evil, 1), _saw(c, 1)])
	a.told_to[MindMeeting._town_sighting_key(a, a.beliefs[0])] = true
	check(hears.call(a).who == c.id, "a sighting they'd told the town isn't heard again")

	_heard_since(w, a, b, hears)

	# Home only when it's true.
	_kill(a, 2)
	a.history[w.time_key(1, C.NIGHT)] = "night:" + str(a.home_block)
	check(hears.call(a).type == "nothing", "nor that they were home, if they were out")

	_untold(w, med, a, b, c, evil, hears)

	# Whose hearth: the one with the most to tell, not the latest.
	_kill(a, 1, [_saw(evil, 0)])
	_kill(b, 2, [_saw(c, 1)])
	med.medium_visited = []
	check(rd.pick_targets(w, med, Mind) == a.id, "of two victims, the one who saw someone evil out, though the other died later")
	hears.call(a)
	check(rd.pick_targets(w, med, Mind) == b.id, "then the other")
	hears.call(b)
	check(rd.pick_targets(w, med, Mind) == b.id and hears.call(b).type == "home", "with both told, the latest, to learn that they were home")
	check(rd.pick_targets(w, med, Mind) == a.id and hears.call(a).type == "home", "then back to the other, for the same")
	check(rd.pick_targets(w, med, Mind) == b.id, "and with nothing left anywhere, the latest, as before")
	# Evil's bluff can't know what the dead knew: it names the latest, as before.
	_kill(a, 1, [_saw(evil, 0)])
	evil.medium_visited = []
	check(rd.pick_targets(w, evil, null, 3) == b.id, "evil's bluff names the latest victim, as before")

	# Broken: a good person who was home, suspected first.
	_kill(a, 2)
	_suspect(w, [sus.id])
	for m in w.npcs:
		for nd in range(0, 4):
			m.history.erase(w.time_key(nd, C.NIGHT))
	var lie: Dictionary = rd.medium_item(w, med, a, true, Mind)
	check(lie.type == "sighting" and lie.who == sus.id and lie.block == a.home_block and lie.lie, "broken: someone good the town suspects, seen out where the dead could have seen them, though they were home")
	sus.claimed_role = "warden"
	sus.claim_public = true
	lie = rd.medium_item(w, med, a, true, Mind)
	check(lie.who != sus.id and not w.by_id[lie.who].is_evil(), "not someone who claims a gift that walks, who wouldn't say they were home; another good person then")
