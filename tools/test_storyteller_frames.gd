## The Storyteller and evil's frames (two frames, item B; Michael, Dec 12): a broken Night Watch
## never clears the Demon frame, and leaning evil at a murder it shows them there or clears the Demon; a broken Dowser with the Demon frame in the
## group never reads 0, at any group size (A1), keeping its counts within the town's evil.
## Calls the hooks on a dealt 10-NPC case with the Storyteller's mode set by hand.
extends SceneTree

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Storyteller = preload("res://sim/storyteller.gd")

var checks: int = 0
var fails: int = 0


func _check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + msg)


func _lean(w, mode: String) -> void:
	w.storyteller.mode = mode
	var d: int = w.day
	w.day = 1
	w.storyteller.read_town(w)
	w.day = d


func _walker(n, block: String) -> Dictionary:
	return {"id": n.id, "block": block, "path": [block], "why": "test"}


func _init() -> void:
	Storyteller.mode_override = ""
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		var w = g.w
		var goods: Array = w.npcs.filter(func(m): return not m.is_evil())
		var dm = w.by_id.get(w.demon_id, null)
		return {"ok": true} if goods.size() >= 6 and w.evil_team().size() >= 2 and dm != null and dm.role == "demon" \
			and w.living_with_role("maniac") == null else {}, 10)
	_check(not found.is_empty(), "found a 10-NPC deal with an ordinary Demon, six good souls and two evil")
	if found.is_empty():
		printerr("test_storyteller_frames: no fixture deal found")
		quit(1)
		return
	var w = found.g.w
	var st = w.storyteller
	w.day = 2
	w.changeling_id = ""
	w.changeling_face = ""
	var goods: Array = w.npcs.filter(func(m): return not m.is_evil())
	var dm = w.by_id[w.demon_id]
	var nw = goods[0]
	var g1 = goods[1]
	var g2 = goods[2]
	var blocks: Array = C.BLOCKS.keys()
	var kill_b: String = blocks[0]
	var other_b: String = blocks[1]
	var NW = C.role_def("nightwatch")
	var EvilFrames = load("res://sim/evil_frames.gd")
	var saved_sg = w.evil_plan.get("scapegoat", "")
	w.evil_plan["scapegoat"] = g2.id
	_check(EvilFrames.frame(w, "demon") == g2.id, "the fixture's Demon frame is the scapegoat set by hand")

	# ---- 1. A broken Night Watch never says it didn't see the Demon frame, which would clear them, on any block and in any lean (Michael,
	# Dec 12; the gift tells of one person since Dec 28). Injected: this soul's gift, its poison, and who walked where.
	nw.poisoned = true
	_check(nw.gift_broken(), "the gift is broken")
	for mode in ["neutral", "evil", "good"]:
		for at in [other_b, kill_b]:
			w.night_walkers = [_walker(dm, kill_b), _walker(g1, other_b)]
			_lean(w, mode)
			var clears: int = 0
			for i in 600:
				var r: Dictionary = NW.generate_reading(w, nw, {"watch_block": at}, load("res://sim/mind.gd"))
				if not r.data.out and r.data.who == g2.id:
					clears += 1
			_check(clears == 0, "%s, %s the kill: it never clears the Demon frame (%d)" % [mode, "at" if at == kill_b else "away from", clears])

	# ---- 2. Leaning evil at the kill, what it gets wrong shows the Demon frame there or clears the Demon.
	w.night_walkers = [_walker(dm, kill_b), _walker(g1, kill_b)]
	_lean(w, "evil")
	var told: Dictionary = {}
	for i in 600:
		var r: Dictionary = NW.generate_reading(w, nw, {"watch_block": kill_b}, load("res://sim/mind.gd"))
		if not r["true"]:
			var what: String = "%s %s" % [r.data.who, r.data.out]
			told[what] = int(told.get(what, 0)) + 1
	_check(told.size() == 2 and told.has("%s true" % g2.id) and told.has("%s false" % dm.id), "on the kill block, leaning evil: the Demon frame there, or the Demon not (%s)" % str(told))
	nw.poisoned = false

	# ---- 3. Q1: with no separate Minion frame (before two frames' step 1 both are the scapegoat),
	# nobody is shown as the Minion frame away from the kill.
	_check(EvilFrames.frame(w, "minion") == EvilFrames.frame(w, "demon"),
		"until step 1 the Minion frame is the Demon frame, so the Night Watch waits for it")

	# ---- 4. A1: a broken count with the Demon frame in the group never reads 0, at any group size,
	# in every lean, and stays within the group and the town's evil.
	var reader = nw
	for cap in [1, 2, 3]:
		for size in [2, 3, 4, 5]:
			for truth in range(0, mini(size, cap) + 1):
				# The town's evil at 1 with that one evil in the crowd (the Demon alone with its
				# frame): no broken count of 1 or more fits, so Michael's fallback, the true count
				# (Codex on #953).
				var fallback: bool = cap == 1 and truth == 1
				for mode in ["neutral", "evil", "good"]:
					_lean(w, mode)
					var zero: int = 0
					var bad: int = 0
					for i in 300:
						var c: int = int(st.mistaken_count(w, "test_count", reader, truth, size, cap, func(): return -1, 1))
						if c == 0:
							zero += 1
						if fallback:
							if c != truth:
								bad += 1
						elif c == truth or c < 0 or c > size or c > cap:
							bad += 1
					_check(zero == 0, "A1, %s, %d people, town's evil %d, truth %d: never 0 (%d)" % [mode, size, cap, truth, zero])
					_check(bad == 0, "A1, %s, %d people, town's evil %d, truth %d: %s (%d)" % [mode, size, cap, truth,
						"the true count, the fallback" if fallback else "never the truth or beyond", bad])
	# Truth 1 among two people: the only count left is 2, every time.
	_lean(w, "neutral")
	var twos: int = 0
	for i in 200:
		if int(st.mistaken_count(w, "test_count", reader, 1, 2, 2, func(): return -1, 1)) == 2:
			twos += 1
	_check(twos == 200, "A1, two people, truth 1: always 2, never the 0 that clears the frame (%d of 200)" % twos)
	# Without the frame in the group, 0 is still a broken count (unchanged).
	var zeros: int = 0
	for i in 300:
		if int(st.mistaken_count(w, "test_count", reader, 1, 2, 2, func(): return -1)) == 0:
			zeros += 1
	_check(zeros > 0, "without the Demon frame, a broken count of two with truth 1 can still read 0 (%d)" % zeros)
	# Off: the reader's own earlier draw, untouched.
	st.mode = "off"
	_check(int(st.mistaken_count(w, "test_count", reader, 1, 2, 2, func(): return 0, 1)) == 0, "Storyteller off: the reader's own earlier draw")

	w.evil_plan["scapegoat"] = saved_sg
	print("test_storyteller_frames: %d checks, %d failed" % [checks, fails])
	quit(1 if fails > 0 else 0)
