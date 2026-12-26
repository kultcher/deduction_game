## The Storyteller and evil's frames (two frames, item B; Michael, Dec 12): a broken Night Watch
## away from the kill block never shows the Demon frame among its plausible picks (Q1), and with
## no Minion frame to show keeps today's choice (Q2); a broken Dowser with the Demon frame in the
## group never reads 0, at any group size (A1), keeping its counts within the town's evil.
## Calls the hooks on a dealt 10-NPC case with the Storyteller's mode set by hand.
extends SceneTree

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Storyteller = preload("res://sim/storyteller.gd")
const NWDef = preload("res://sim/roles/nightwatch.gd")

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

	# ---- 1. Q1: the Demon didn't walk and the watch is away from any kill. The Demon frame stayed
	# in, so it's among the souls who could be named, but never as a plausible (aimed) pick:
	# leaning evil (always plausible here) it's never shown; otherwise only as an arbitrary
	# mistake, about as often as any other arbitrary soul and less than those who stayed in.
	w.night_walkers = [_walker(g1, other_b)]
	var real: Array = [g1.id]
	var stayed: Array = w.living_good().filter(func(m): return m != nw and m != g1 and m != g2).map(func(m): return m.id)
	var arb_peers: Array = w.living().filter(func(m): return m != nw and m != g1 and m != g2 and not (m.id in stayed)).map(func(m): return m.id)
	for mode in ["neutral", "evil", "good"]:
		_lean(w, mode)
		var counts: Dictionary = {}
		var bad: int = 0
		for i in 1500:
			var r: Array = NW._broken_seen(w, nw, other_b, real, st)
			if NWDef._same_souls(r, real):
				bad += 1
			for id in r:
				if id != g1.id:
					counts[id] = int(counts.get(id, 0)) + 1
		_check(bad == 0, "away from the kill, %s: never the truth (%d)" % [mode, bad])
		var framed: int = int(counts.get(g2.id, 0))
		if mode == "evil":
			_check(framed == 0, "away from the kill, leaning evil: never the Demon frame (%d)" % framed)
		else:
			var peer_total: int = 0
			for id in arb_peers:
				peer_total += int(counts.get(id, 0))
			var peer_mean: float = float(peer_total) / float(maxi(1, arb_peers.size()))
			_check(float(framed) < peer_mean * 1.35 + 10.0, "away from the kill, %s: the Demon frame only as an arbitrary mistake (%d, arbitrary souls average %.0f)" % [mode, framed, peer_mean])

	# ---- 2. On the kill block the Demon frame is still shown (unchanged).
	w.night_walkers = [_walker(dm, kill_b), _walker(g1, kill_b)]
	real = [dm.id, g1.id]
	_lean(w, "evil")
	var hits: int = 0
	for i in 600:
		if NW._broken_seen(w, nw, kill_b, real, st) == [g1.id, g2.id]:
			hits += 1
	_check(float(hits) / 600.0 > Tuning.Storyteller.LEAN_SHARE - 0.06, "on the kill block, leaning evil: the Demon frame at least the lean's share (%.3f)" % (float(hits) / 600.0))

	# ---- 3. Q1: with no separate Minion frame (before two frames' step 1 both are the scapegoat),
	# nobody is shown as the Minion frame away from the kill; the fallback is today's choice.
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
