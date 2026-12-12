## A reading that misnames the listener's role is a known lie only when the listener can tell
## (Michael, Dec 8, on #880): a Clerk's "one of you and B is the X", told to someone who isn't
## the X, is false only if they also know B isn't the X, here by their own Gravedigger reading of
## the hanged B. Otherwise it's information pointing at B.
##   godot --headless --path . --script res://tools/test_known_lie_role.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Mind = preload("res://sim/mind.gd")
const LieGuilt = preload("res://sim/lie_guilt.gd")
const C = preload("res://sim/content.gd")

var checks: int = 0
var fails: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error("FAIL: " + label)

func _init() -> void:
	_main()
	print("Known lie by role: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)

## Plays a deal with a good Gravedigger, as the town would with no player, until it has read a
## hanged good soul's role, rightly, by the third day: {g, gd, b, role}, or {}.
func _gravedigger_read(g) -> Dictionary:
	var w = g.w
	if not w.npcs.any(func(n): return n.role == "gravedigger" and not n.is_evil()):
		return {}
	var guard: int = 0
	while g.state != "over" and guard < 600 and w.day <= 3:
		guard += 1
		if g.state == "day":
			for n in w.living_good():
				if n.role != "gravedigger":
					continue
				for e in n.info_log:
					var r: String = str(e.get("data", {}).get("role", ""))
					# Its reading must be right: one its broken gift got wrong is one its own judge may
					# rightly doubt (seed 100029 on main after #963: Hollis read as the Martyr was the
					# Medium, and a claim matching the wrong reading came out 0.78 false).
					var ex = w.by_id.get(str(e.get("data", {}).get("executed", "")))
					if str(e.get("role", "")) == "gravedigger" and e.get("data", {}).has("executed") and r != "" and C.ROLES.get(r, {}).get("align", "good") == "good" \
							and ex != null and str(ex.role) == r:
						return {"gd": n.id, "b": str(e.data.executed), "role": r}
		var cmd: String = "look"
		match g.state:
			"approach": cmd = "decline"
			"day": cmd = "wait"
			"talk": cmd = "bye"
			"meeting": cmd = "done" if g.town_quiet else "wait"
			"nomination": cmd = "vote no" if w.meeting.pending.get("proceeded", false) else "hear"
			"night": cmd = "sleep"
		g.command(cmd)
	return {}

func _main() -> void:
	var found: Dictionary = Seeds.search_deal(func(g): return _gravedigger_read(g), 10, Seeds.SEEDS_FROM, 2 * Seeds.SEEDS_COUNT)
	check(not found.is_empty(), "found a good Gravedigger who has read a hanged good soul's role")
	if found.is_empty():
		return
	var w = found.g.w
	var gd = w.by_id[found.gd]
	var teller = w.living_good().filter(func(m): return m != gd)[0]
	var wrong: String = ["seer", "warden", "clerk", "lamplighter", "archivist", "dowser"].filter(func(r): return r != found.role and r != gd.role)[0]
	Mind.flush_beliefs(w)
	var lie: Dictionary = LieGuilt.reading_false(w, gd, teller.id, {"day": 0, "phase": 3, "role": "clerk", "data": {"pair": [gd.id, found.b], "role": wrong}, "text": "test"})
	check(not lie.is_empty() and float(lie.p_false) >= 0.99, "a Clerk naming me and %s (read as the %s) as the %s: a known lie (%s)" % [found.b, found.role, wrong, lie])
	var true_r: Dictionary = LieGuilt.reading_false(w, gd, teller.id, {"day": 0, "phase": 3, "role": "clerk", "data": {"pair": [gd.id, found.b], "role": found.role}, "text": "test"})
	check(not true_r.is_empty() and float(true_r.p_false) < 0.5, "the same pair named as the %s, which my reading says B was: not a lie (%s)" % [found.role, true_r])
	# Information, not a lie, where nothing tells me who the other is: a living soul I've no
	# reading of, named with a role that isn't mine.
	var other = w.living().filter(func(m): return m != gd and m != teller and m.id != found.b)[0]
	var open: Dictionary = LieGuilt.reading_false(w, gd, teller.id, {"day": 0, "phase": 3, "role": "clerk", "data": {"pair": [gd.id, other.id], "role": wrong}, "text": "test"})
	check(not open.is_empty() and float(open.p_false) < 0.9, "naming me and someone I know nothing of, with a role not mine: points at them, not proven false (%s)" % [open])
	# Own readings that can't all be true (a poisoned gift: here a second reading of B as the
	# Gravedigger, which the listener itself is) don't make an unrelated reading false (Codex on #883).
	var pair2: Array = w.living().filter(func(m): return m != gd and m != teller).slice(0, 2).map(func(m): return m.id)
	var before_bad: Dictionary = LieGuilt.reading_false(w, gd, teller.id, {"day": 0, "phase": 3, "role": "clerk", "data": {"pair": pair2, "role": wrong}, "text": "test"})
	gd.info_log.append({"day": w.day - 1, "phase": 3, "role": "gravedigger", "shared": false, "true": false, "data": {"executed": found.b, "role": "gravedigger"}, "text": "test: a broken reading"})
	Mind.update_from_own_info(w)
	Mind.flush_beliefs(w)
	var after_bad: Dictionary = LieGuilt.reading_false(w, gd, teller.id, {"day": 0, "phase": 3, "role": "clerk", "data": {"pair": pair2, "role": wrong}, "text": "test"})
	check(not after_bad.is_empty() and float(after_bad.p_false) < 0.99, "my own readings clash (one was broken): another's reading about others isn't thereby false (%s; %s before)" % [after_bad, before_bad])
