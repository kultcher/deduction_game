## Which role evil's Monitor and Gravedigger bluffs name (Michael, Dec 28; docs/roles/monitor.md and gravedigger.md, Part 3):
##   - a bluffed Monitor names the gift of whoever claims to walk and would have crossed its street, but not evil's frame; a teammate's agreed bluff
##     too, before it's claimed, once the two have talked (Michael, Dec 30: option A);
##   - otherwise "nobody", or a Minion that isn't in play and fits the night, never a role at random;
##   - a bluffed Gravedigger names the Minion a reading has already tied to the hanged, rarely the Changeling, and guesses unclaimed gifts.
## Deals are found by cast and homes alone. What's injected is said beside it.
##   godot --headless --path . --script res://tools/test_false_minion.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const FalseMinion = preload("res://sim/false_minion.gd")
const Evil = preload("res://sim/evil.gd")

const MINIONS = ["poisoner", "changeling", "maniac", "revenant", "scion"]

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_claimed_walkers()
	_fits()
	_no_random_role()
	_hanged()
	print("False Minion: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _script(town: Array, minions: Array = MINIONS) -> Callable:
	return func():
		var sc = ScriptDef.default_script()
		for r in town:
			if not r in sc.town:
				sc.town = sc.town + [r]
		sc.minions = minions.duplicate()
		sc.demons = ["demon"]
		return sc

## Draws set by topic; anything else as the game drew it.
func _draws(w, by_topic: Dictionary) -> void:
	w.decision_draw_override = func(_d, _p, _who, topic, _t, _e, draw, _n): return by_topic.get(topic, draw)

func _frames(w, minion: String, demon: String) -> void:
	w.evil_plan["scapegoat"] = minion
	w.evil_plan["demon_frame"] = demon

func _said(w, n, s: String) -> Dictionary:
	var c: Dictionary = {}
	for i in 80:
		var d: Dictionary = C.role_def("monitor").generate_bluff_reading(w, n, w.evil_plan, s, w.demon(), []).entry.data
		var k: String = str(d.get("role", "")) if d.walked else "nobody"
		c[k] = int(c.get(k, 0)) + 1
	return c

func _claimed_walkers() -> void:
	var f: Dictionary = Seeds.search_deal(func(g):
		var w = g.w
		var n = w.minion()
		var wd = w.living_with_role("warden")
		if n == null or wd == null or wd.is_evil() or wd.home_block != n.home_block or w.demon().home_block == n.home_block:
			return {}
		var others: Array = w.living_good().filter(func(m): return m != wd and m.home_block != n.home_block)
		return {"n": n, "wd": wd, "others": others} if others.size() >= 2 else {}, 10, Seeds.SEEDS_FROM, 200, _script(["monitor", "warden"]))
	check(not f.is_empty(), "a Warden living on a Minion's street (setup only)")
	if f.is_empty():
		return
	var w = f.g.w
	var n = f.n
	var wd = f.wd
	# Injected: the bluff, the frames, and the Warden's claim. No kill or sighting yet.
	w.day = 1
	w.phase = C.NIGHT
	w.evil_plan["bluffs"][n.id] = "monitor"
	n.beliefs = n.beliefs.filter(func(b): return str(b.get("kind", "")) != "saw")
	_frames(w, f.others[0].id, f.others[1].id)
	Seeds.inject_claim(wd, "warden")
	var c: Dictionary = _said(w, n, f.others[0].id)
	check(c.keys() == ["warden"], "someone on its street claims the Warden: it says a Warden passed (%s)" % str(c))
	_frames(w, wd.id, f.others[1].id)
	c = _said(w, n, f.others[0].id)
	check(int(c.get("nobody", 0)) > 0 and not c.has("warden"), "unless evil frames them (%s)" % str(c))
	_frames(w, f.others[0].id, f.others[1].id)
	var home: String = wd.home_block
	wd.home_block = f.others[0].home_block   # injected: the same Warden, living elsewhere
	c = _said(w, n, f.others[0].id)
	check(int(c.get("nobody", 0)) > 0 and not c.has("warden"), "nor when they live on another street: nobody knows yet whose door they kept (%s)" % str(c))
	wd.home_block = home
	wd.claim_public = false
	wd.claimed_role = ""
	# A teammate's bluff: once the two have talked it's named before it's claimed, since they've agreed it (Michael, Dec 30: "Go with option A", in
	# place of Dec 28's "only once it's claimed"). Injected: whether they've talked, then the claim.
	var d = w.demon()
	w.evil_plan["bluffs"][d.id] = "lamplighter"
	n.talked_with.erase(d.id)
	d.talked_with.erase(n.id)
	c = _said(w, n, f.others[0].id)
	check(not c.has("lamplighter"), "a teammate's Lamplighter bluff isn't named before it's claimed if the two haven't talked (%s)" % str(c))
	n.talked_with[d.id] = w.day
	d.talked_with[n.id] = w.day
	c = _said(w, n, f.others[0].id)
	check(c.keys() == ["lamplighter"], "once they have, it is, before any claim (%s)" % str(c))
	n.talked_with.erase(d.id)
	d.talked_with.erase(n.id)
	d.claimed_role = "lamplighter"
	d.claim_public = true
	c = _said(w, n, f.others[0].id)
	check(c.keys() == ["lamplighter"], "once it is, a Lamplighter passed (%s)" % str(c))

func _fits() -> void:
	var f: Dictionary = Seeds.search_deal(func(g):
		var w = g.w
		var held: Array = w.evil_team().map(func(m): return m.role)
		return {"n": w.minion()} if w.minion() != null and "scion" in held and not ["poisoner", "changeling", "maniac", "revenant"].any(func(r): return r in held) else {},
		7, Seeds.SEEDS_FROM, 200, _script(["monitor", "confessor"]))
	check(not f.is_empty(), "a town whose only Minion is the Scion (setup only)")
	if f.is_empty():
		return
	var w = f.g.w
	var n = f.n
	var blk: String = n.home_block
	var fits := func(night: int) -> Array:
		var out: Array = FalseMinion.for_night(w, n, blk, night)
		out.sort()
		return out
	w.day = 1
	_draws(w, {"false_changeling": 0.99, "false_homebody": 0.99})
	check(fits.call(1) == ["poisoner"], "most nights only the Poisoner fits (%s)" % str(fits.call(1)))
	# Injected: a body found on that street, then on another.
	w.scenes["test"] = {"day": 1, "block": blk}
	check(fits.call(1) == ["maniac", "poisoner"], "the Maniac too, when the kill was on that street (%s)" % str(fits.call(1)))
	w.scenes["test"]["block"] = "market" if blk != "market" else "docks"
	check(not "maniac" in fits.call(1), "not when it was elsewhere")
	w.scenes.erase("test")
	_draws(w, {"false_changeling": 0.0, "false_homebody": 0.99})
	check("changeling" in fits.call(1) and "changeling" in fits.call(2), "rarely, the Changeling")
	check(not "changeling" in fits.call(3), "after day 2, not without an unexpected sighting")
	# Told the town: someone good saw another good soul out. Injected: the telling's own mark.
	var goods: Array = w.living_good()
	goods[0].told_to["town|sighting:%s:%s:2:%d:%s" % [goods[0].id, goods[1].id, C.NIGHT, goods[1].home_block]] = true
	check("changeling" in fits.call(3), "after one, it may")
	Seeds.inject_claim(goods[1], "warden", true, "only whether their claimed gift walks matters here")
	check(not "changeling" in fits.call(3), "but not after a sighting of someone who claims a gift that walks")
	_draws(w, {"false_changeling": 0.99, "false_homebody": 0.0})
	check("revenant" in fits.call(1), "very rarely, one that stays home, with a Confessor about")
	check(not "scion" in fits.call(1), "never one that's in play")
	var town: Array = w.case_script.town
	w.case_script.town = town.filter(func(r): return r != "confessor")
	check(not "revenant" in fits.call(1), "not without a Confessor on the script")
	w.case_script.town = town
	w.evil_plan["bell_believed"] = 1
	check(fits.call(1).is_empty(), "none on a night it believes the bell kept Minions in")
	w.evil_plan.erase("bell_believed")
	w.decision_draw_override = Callable()
	check(absf(_share(w, n, "changeling") - 0.2) < 0.06, "the Changeling fits about 1 night in 5")
	check(_share(w, n, "revenant") < 0.1, "and one that stays home about 1 in 20")

func _share(w, n, r: String) -> float:
	var c := 0
	for i in 600:
		if r in FalseMinion.for_night(w, n, n.home_block, 1):
			c += 1
	return c / 600.0

func _no_random_role() -> void:
	var f: Dictionary = Seeds.search_deal(func(g): return {"n": g.w.minion()} if g.w.minion() != null else {}, 10, Seeds.SEEDS_FROM, 50, _script(["monitor"]))
	if f.is_empty():
		check(false, "a town of ten (setup only)")
		return
	var w = f.g.w
	var n = f.n
	w.day = 1
	w.phase = C.NIGHT
	w.evil_plan["bluffs"][n.id] = "monitor"
	n.beliefs = n.beliefs.filter(func(b): return str(b.get("kind", "")) != "saw")
	var held: Array = w.evil_team().map(func(m): return m.role)
	var c: Dictionary = _said(w, n, "")
	check(int(c.get("nobody", 0)) > 0 and c.keys().all(func(r): return r == "nobody" or (C.is_minion(r) and not r in held)), "with nobody to account for, only \"nobody\" or a Minion not in play (%s)" % str(c))

func _hanged() -> void:
	# A good Archivist whose first-night reading pairs someone good with someone, naming a Minion.
	var f: Dictionary = Seeds.search_deal(func(g):
		var w = g.w
		var a = w.living_with_role("archivist")
		if a == null or a.is_evil() or w.minion() == null:
			return {}
		for e in a.info_log:
			for id in e.get("data", {}).get("pair", []):
				if not w.by_id[id].is_evil() and C.is_minion(str(e.data.get("role", ""))):
					return {"a": a, "e": e, "ex": w.by_id[id], "n": w.minion()}
		return {}, 10, Seeds.SEEDS_FROM, 200, _script(["archivist", "gravedigger"]))
	check(not f.is_empty(), "an Archivist's reading that names someone good (setup only)")
	if f.is_empty():
		return
	var w = f.g.w
	var n = f.n
	var ex = f.ex
	var def = C.role_def("gravedigger")
	w.day = 2
	w.executed_today = ex.id   # injected: they hanged today, on a vote that left the town sure
	_draws(w, {"gravedigger_frame": 0.0, "false_changeling": 0.99})
	var told := func() -> Dictionary:
		var c: Dictionary = {}
		for i in 400:
			var r: String = str(def.generate_bluff_reading(w, n, w.evil_plan, "", w.demon(), []).entry.data.role)
			c[r] = int(c.get(r, 0)) + 1
		return c
	var c: Dictionary = told.call()
	check(c.keys().all(func(r): return C.is_minion(r)) and not c.has("changeling") and c.size() == MINIONS.size() - 1, "with no reading against them, any Minion but the Changeling (%s)" % str(c))
	check(int(c.get("revenant", 0)) > 60, "the Revenant as likely as any other (%d of 400)" % int(c.get("revenant", 0)))
	# Told to evil in private first, then taken back; then told to the town. Injected: the telling, and the taking back.
	f.a.talked_with[n.id] = w.day
	Evil.add_intel(w, n, "heard_reading", f.a.id, 0.0, "test", {"role": "archivist", "entry": f.e.duplicate(true), "hearer": n.id, "teller": f.a.id})
	c = told.call()
	check(c.keys() == [str(f.e.data.role)], "one it was told in private counts too (%s)" % str(c))
	f.e["disowned"] = true
	c = told.call()
	check(c.size() > 1, "but not once they've taken it back (%s)" % str(c))
	f.e.erase("disowned")
	for k in n.intel.keys():
		if str(n.intel[k].kind) == "heard_reading":
			n.intel.erase(k)
	Evil.note_told_town(w, f.a.id, f.e)
	c = told.call()
	check(c.keys() == [str(f.e.data.role)], "once the town has heard one, the Minion it named (%s)" % str(c))
	# A gift to guess: nobody has claimed it. Injected: two claims, and no frame.
	_draws(w, {"gravedigger_frame": 0.99})
	var claimed: Array = []
	for m in w.living_good().filter(func(x): return x != ex).slice(0, 3):
		Seeds.inject_claim(m, m.role)
		claimed.append(m.role)
	ex.claimed_role = ""
	ex.claim_public = false
	c = told.call()
	check(c.size() > 1 and not c.keys().any(func(r): return r in claimed or r in w.evil_plan["bluffs"].values() or C.is_minion(r)), "someone who claimed nothing: a gift nobody has claimed (%s; claimed: %s)" % [str(c), str(claimed)])
	w.decision_draw_override = Callable()
