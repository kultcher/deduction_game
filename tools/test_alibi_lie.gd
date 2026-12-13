## Evil's alibi lie for its Demon (Michael, Dec 12; Evil.alibi_lies):
##   - a Minion home on its Demon's block, on a night the Demon went out, may make up seeing the
##     Demon go in and never come out: a fake window alibi, logged as a lie;
##   - the chance is its Insight times the pressure on the Demon (town_view): none at no pressure;
##   - never when its bluffed or claimed gift would have had it out that night, or blind at its
##     window (a Monitor), nor when it glimpsed the Demon out itself;
##   - never when the Demon stayed home, or the Minion went out.
##   godot --headless --path . --script res://tools/test_alibi_lie.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Evil = preload("res://sim/evil.gd")
const C = preload("res://sim/content.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

func _minion_on_demon_block(g) -> Dictionary:
	var d = g.w.demon()
	if d == null or not d.alive:
		return {}
	for m in g.w.living():
		if m.is_evil() and m != d and str(m.home_block) == str(d.home_block):
			return {"minion": m.id}
	return {}

## Set night `nd`: the Demon out, the Minion home; no glimpse of the Demon that night.
func _night(w, d, m, nd: int) -> void:
	d.history[w.time_key(nd, C.NIGHT)] = "night:market"
	m.history[w.time_key(nd, C.NIGHT)] = "home:" + str(m.home_block)
	m.beliefs = m.beliefs.filter(func(b): return not (str(b.get("who", "")) == d.id and int(b.get("day", -1)) == nd))

func _lied(m, d, nd: int) -> bool:
	return m.beliefs.any(func(b): return str(b.get("kind", "")) == "stayed_in" and str(b.get("who", "")) == d.id and int(b.get("day", -1)) == nd and b.get("fake", false))

func _init() -> void:
	var found: Dictionary = Seeds.search(1, _minion_on_demon_block, 10)
	check(not found.is_empty(), "a deal with a Minion living on its Demon's block")
	if found.is_empty():
		print("Alibi lie: %d checks, %d failures" % [checks, fails])
		quit(1)
		return
	var w = found.g.w
	var d = w.demon()
	var m = w.by_id[found.minion]
	print("seed %d: Minion %s shares %s with Demon %s" % [found.seed, m.id, d.home_block, d.id])
	var bluff_was: String = str(w.evil_plan["bluffs"].get(m.id, ""))
	w.evil_plan["bluffs"][m.id] = ""
	m.claimed_role = ""
	m.traits["insight"] = 1.0
	# No pressure on the Demon: never.
	var plog_was: Array = w.public_log.duplicate(true)
	w.public_log = w.public_log.filter(func(e): return not (d.id in e.get("subjects", [])))
	var calm := 0
	for nd in range(1, 21):
		_night(w, d, m, nd)
		Evil.alibi_lies(w, nd)
		calm += int(_lied(m, d, nd))
	check(Evil.town_view(w, d) <= 0.2 or calm < 20, "under little pressure it rarely lies (%d of 20 nights, pressure %.2f)" % [calm, Evil.town_view(w, d)])
	# Heavy pressure: the town accuses the Demon again and again.
	var goods: Array = w.living_good()
	for i in range(6):
		w.public_event("accusation", [d.id], goods[i % goods.size()].id)
	var heat: float = Evil.town_view(w, d)
	var hot := 0
	var logged := true
	for nd in range(21, 41):
		_night(w, d, m, nd)
		Evil.alibi_lies(w, nd)
		if _lied(m, d, nd):
			hot += 1
			logged = logged and w.dlog.entries.any(func(e): return str(e.get("type", "")) == "alibi_lie" and str(e.get("actor", "")) == m.id and int(e.get("data", {}).get("night", -1)) == nd)
	check(hot > calm and hot > 0, "under heavy pressure (%.2f) it lies more: %d of 20 nights" % [heat, hot])
	check(logged, "each made-up alibi is logged")
	# Insight 0: never.
	m.traits["insight"] = 0.0
	var dull := 0
	for nd in range(41, 61):
		_night(w, d, m, nd)
		Evil.alibi_lies(w, nd)
		dull += int(_lied(m, d, nd))
	check(dull == 0, "no Insight, no lie")
	m.traits["insight"] = 1.0
	# A walking bluff on a night it walks: never (Seneschal, Dec 12). Likewise a claimed one, and a Monitor.
	var walkers: Array = C.GOOD_ROLES.filter(func(r): return bool(C.ROLES.get(r, {}).get("night_walk", false)))
	var walk_role: String = walkers[0]
	var min_d: int = C.role_def(walk_role).min_gift_day if C.has_role_def(walk_role) else 0
	w.evil_plan["bluffs"][m.id] = walk_role
	var walked := 0
	for nd in range(maxi(61, min_d), maxi(61, min_d) + 20):
		_night(w, d, m, nd)
		Evil.alibi_lies(w, nd)
		walked += int(_lied(m, d, nd))
	check(walked == 0, "a Minion bluffing a walking gift (%s) never makes it up for a night that gift walks" % walk_role)
	w.evil_plan["bluffs"][m.id] = ""
	m.claimed_role = walk_role
	var claimed_n := 0
	for nd in range(101, 121):
		_night(w, d, m, nd)
		Evil.alibi_lies(w, nd)
		claimed_n += int(_lied(m, d, nd))
	check(claimed_n == 0, "nor one that has claimed a walking gift")
	m.claimed_role = ""
	w.evil_plan["bluffs"][m.id] = "monitor"
	var mon := 0
	for nd in range(121, 141):
		_night(w, d, m, nd)
		Evil.alibi_lies(w, nd)
		mon += int(_lied(m, d, nd))
	check(mon == 0, "nor a Monitor bluffer, blind at its window")
	w.evil_plan["bluffs"][m.id] = ""
	# Glimpsed the Demon out itself; the Demon home; the Minion out: never.
	var other := 0
	for nd in range(141, 161):
		_night(w, d, m, nd)
		m.beliefs.append({"kind": "saw", "who": d.id, "loc": "", "block": d.home_block, "day": nd, "phase": C.NIGHT, "how": "window", "detail": "leaving_home"})
		Evil.alibi_lies(w, nd)
		other += int(_lied(m, d, nd))
	for nd in range(161, 181):
		_night(w, d, m, nd)
		d.history[w.time_key(nd, C.NIGHT)] = "home:" + str(d.home_block)
		Evil.alibi_lies(w, nd)
		other += int(_lied(m, d, nd))
	for nd in range(181, 201):
		_night(w, d, m, nd)
		m.history[w.time_key(nd, C.NIGHT)] = "night:market"
		Evil.alibi_lies(w, nd)
		other += int(_lied(m, d, nd))
	check(other == 0, "never when it saw the Demon out, the Demon stayed home, or it went out itself")
	w.public_log = plog_was
	w.evil_plan["bluffs"][m.id] = bluff_was
	print("Alibi lie: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
