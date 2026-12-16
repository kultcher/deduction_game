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

## A deal with a sober good Gravedigger, found with tools/fixture_seeds.gd by its setup alone
## (Michael, Dec 13: bounded, setup-only searches; the outcome comes from the game). Day 1's
## hanging of a good soul B is then fixed through the scripted-case route (sim/scripted_case.gd,
## as the tutorial uses: one nomination, and just enough yes votes), and the night's kill and
## poison are kept off the Gravedigger. Its own gift reads the hanged B on night 1: {g, gd, b, role}.
func _gravedigger_read() -> Dictionary:
	var pick := func(g):
		var w = g.w
		var gd = w.living_with_role("gravedigger")
		# A plain Demon (a delayed one's night-0 visit, or a Hexer's day kill, could take the
		# Gravedigger first) and no Martyr (it could hang in B's place). A Poisoner is kept off
		# the Gravedigger below; a broken gift by a secret is ruled out by the reading check.
		# A Gravedigger with no burden on its gift (a Delusional one reads wrong), and a B with no
		# burden either (a Marked soul reads as evil; a hanged Ill-Omened poisons). B isn't the Clerk:
		# the checks below have a Clerk's reading name B's role, and a second soul telling a Clerk's
		# reading of the Clerk would be a known lie for that reason alone.
		if gd == null or gd.is_evil() or str(gd.secret_mod) != "" or w.demon() == null or w.demon().role != "demon" or w.living_with_role("martyr") != null:
			return {}
		var plain: Array = w.living_good().filter(func(n): return n != gd and str(n.secret_mod) == "" and n.secret.is_empty() and n.role != "clerk")
		var others: Array = w.living_good().filter(func(n): return n != gd and not (n in plain.slice(0, 1)))
		if plain.is_empty() or others.size() < 2:
			return {}
		return {"gd": gd.id, "b": plain[0].id, "by": others[0].id, "spare": others[1].id}
	var found: Dictionary = Seeds.search_deal(pick, 7, Seeds.SEEDS_FROM, 16)
	if found.is_empty():
		return {}
	var g = found.g
	var w = g.w
	# Every living soul but the nominee votes yes; the nominee doesn't vote on
	# its own hanging (Beadle on #1033).
	var voters: Array = w.living().map(func(n): return n.id).filter(func(i): return i != found.b)
	w.scripted = {"nominations": {"1": [{"by": found.by, "nominee": found.b}]},
		"votes": {"1": {found.b: {"want": "block", "voters": voters}}},
		"kills": {1: found.spare}, "poison": {0: found.spare, 1: found.spare}}
	var guard: int = 0
	while g.state != "over" and guard < 600 and w.day < 2:
		guard += 1
		var cmd: String = "look"
		match g.state:
			"approach": cmd = "decline"
			"day": cmd = "wait"
			"talk": cmd = "bye"
			"meeting": cmd = "done" if g.town_quiet else "wait"
			"nomination": cmd = "vote no" if w.meeting.pending.get("proceeded", false) else "hear"
			"night": cmd = "sleep"
		g.command(cmd)
	var gd = w.by_id[found.gd]
	var b = w.by_id[found.b]
	if not gd.alive or b.alive or b.death_cause != "executed":
		return {}
	for e in gd.info_log:
		var d: Dictionary = e.get("data", {})
		# Its reading must be right: one its broken gift got wrong is one its own judge may rightly
		# doubt (seed 100029 on main after #963: Hollis read as the Martyr was the Medium, and a
		# claim matching the wrong reading came out 0.78 false).
		if str(e.get("role", "")) == "gravedigger" and str(d.get("executed", "")) == b.id and str(d.get("role", "")) == str(b.role):
			found["role"] = str(b.role)
			return found
	return {}

func _main() -> void:
	var found: Dictionary = _gravedigger_read()
	check(not found.is_empty(), "a good Gravedigger's own gift read day 1's hanged good soul rightly on night 1")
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
