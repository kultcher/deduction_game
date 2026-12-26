## Storyteller Phase 2, batch 4 (sim/storyteller.gd; Michael's Dec 7 rules): the night watchers.
## A broken Night Watch leaning evil shows the Demon away from the kill, evil's scapegoat on the
## kill block, or else a good soul who stayed in, always with the good who really passed; a broken
## Lamplighter leaning evil counts to back evil's walking bluffs, or one under to catch a good
## walker out; a broken Medium leaning evil hears what an evil bluffer would have said. Never the
## truth; the Storyteller off keeps the world's own earlier draw.
## Calls the hooks on a dealt 10-NPC case with the Storyteller's mode set by hand.
extends SceneTree

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Mind = preload("res://sim/mind.gd")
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


func _walker(n, block: String, path: Array = []) -> Dictionary:
	return {"id": n.id, "block": block, "path": path if not path.is_empty() else [block], "why": "test"}


## Over `runs` draws in each mode: never the truth; leaning evil, `want` at least the lean's share.
func _shares(w, label: String, runs: int, draw: Callable, truth, want: Callable) -> void:
	for mode in ["neutral", "evil", "good"]:
		_lean(w, mode)
		var bad: int = 0
		var hits: int = 0
		for i in runs:
			var r = draw.call()
			if r == truth or (r is Array and truth is Array and NWDef._same_souls(r, truth)):
				bad += 1
			if want.call(r):
				hits += 1
		var share: float = float(hits) / float(runs)
		_check(bad == 0, "%s, %s: never the truth (%d)" % [label, mode, bad])
		if mode == "evil":
			_check(share > Tuning.Storyteller.LEAN_SHARE - 0.06, "%s, leaning evil: evil's reading at least the lean's share (%.3f)" % [label, share])
		else:
			_check(share > 0.2 and share < 0.95, "%s, %s: evil's reading only some of the time (%.3f)" % [label, mode, share])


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
		printerr("test_storyteller_batch4: no fixture deal found")
		quit(1)
		return
	var w = found.g.w
	var st = w.storyteller
	w.day = 2
	var goods: Array = w.npcs.filter(func(m): return not m.is_evil())
	var dm = w.by_id[w.demon_id]
	var nw = goods[0]
	var g1 = goods[1]
	var g2 = goods[2]
	var blocks: Array = C.BLOCKS.keys()
	var kill_b: String = blocks[0]
	var other_b: String = blocks[1]
	w.changeling_id = ""
	w.changeling_face = ""
	var NW = C.role_def("nightwatch")

	# ---- 1. Night Watch: the Demon walked to the kill; the watch is elsewhere, with a good soul
	# really there. Leaning evil: that soul and the Demon (an alibi away from the kill).
	w.night_walkers = [_walker(dm, kill_b), _walker(g1, other_b)]
	var real: Array = [g1.id]
	_shares(w, "watch away from the kill", 600, func(): return NW._broken_seen(w, nw, other_b, real, st), real,
		func(r): return r == [g1.id, dm.id])

	# Whichever way it's drawn, the good who really passed stay (Codex on #858).
	var kept: bool = true
	for mode in ["neutral", "good", "evil"]:
		_lean(w, mode)
		for i in 300:
			if not (g1.id in NW._broken_seen(w, nw, other_b, real, st)):
				kept = false
	_check(kept, "every broken watch, plausible or arbitrary, keeps the good soul who really passed")

	# Both pools empty (Codex on #858): every other living soul passed, the Demon among them; the
	# good who passed are still told.
	var others_alive: Array = w.living().filter(func(m): return m != nw)
	var walk_all: Array = [_walker(dm, kill_b, [other_b, kill_b])]
	for m in others_alive:
		if m != dm:
			walk_all.append(_walker(m, other_b))
	w.night_walkers = walk_all
	var real_all: Array = [dm.id] + others_alive.filter(func(m): return m != dm).map(func(m): return m.id)
	_lean(w, "evil")
	var r_empty: Array = NW._broken_seen(w, nw, other_b, real_all, st)
	var goods_all: Array = others_alive.filter(func(m): return not m.is_evil()).map(func(m): return m.id)
	_check(not NWDef._same_souls(r_empty, real_all) and goods_all.all(func(id): return id in r_empty),
		"with nothing else to say, the good who passed are still told, never the truth (%s)" % str(r_empty))
	w.night_walkers = [_walker(dm, kill_b), _walker(g1, other_b)]
	real = [g1.id]

	# ---- 1b. The Demon passed through the watched block on its way to the kill, with a good soul
	# there too (Codex on #858): the true list in another order is still the truth, never shown.
	w.night_walkers = [_walker(dm, kill_b, [other_b, kill_b]), _walker(g1, other_b)]
	real = [dm.id, g1.id]
	var ordered: int = 0
	for mode in ["neutral", "evil"]:
		_lean(w, mode)
		for i in 400:
			var r: Array = NW._broken_seen(w, nw, other_b, real, st)
			if NWDef._same_souls(r, real):
				ordered += 1
	_check(ordered == 0, "the Demon passing the watch en route: never the true souls in another order (%d)" % ordered)

	# ---- 2. The watch is on the kill block: evil's scapegoat, with the good really there.
	var saved_sg = w.evil_plan.get("scapegoat", "")
	w.evil_plan["scapegoat"] = g2.id
	w.night_walkers = [_walker(dm, kill_b), _walker(g1, kill_b)]
	real = [dm.id, g1.id]
	_shares(w, "watch on the kill block", 600, func(): return NW._broken_seen(w, nw, kill_b, real, st), real,
		func(r): return r == [g1.id, g2.id])

	# ---- 3. The Demon didn't walk: a good soul who stayed in, with the good really there.
	w.night_walkers = [_walker(g1, other_b)]
	real = [g1.id]
	var stayed: Array = w.living_good().filter(func(m): return m != nw and m != g1).map(func(m): return m.id)
	_shares(w, "no Demon walk", 600, func(): return NW._broken_seen(w, nw, other_b, real, st), real,
		func(r): return r.size() == 2 and r[0] == g1.id and r[1] in stayed)
	w.evil_plan["scapegoat"] = saved_sg

	# ---- 4. Off: the world's own earlier draw, one soul alone who wasn't there.
	st.mode = "off"
	var saved_role: String = nw.role
	nw.role = "nightwatch"
	nw.poisoned = true
	var ok_off: bool = true
	for i in 200:
		var e: Dictionary = NW.generate_reading(w, nw, {"watch_block": other_b}, Mind)
		var seen: Array = e.data.seen
		if seen.size() != 1 or seen[0] == g1.id or seen[0] == nw.id:
			ok_off = false
	_check(ok_off, "Storyteller off: a broken watch sees one soul alone who wasn't there, as before")
	nw.poisoned = false
	nw.role = saved_role

	# ---- 5. Lamplighter: evil's count.
	var LL = C.role_def("lamplighter")
	var lamp = goods[3]
	var evils: Array = w.evil_team().filter(func(e): return e.alive)
	var saved_bluffs: Dictionary = w.evil_plan.get("bluffs", {}).duplicate()
	var saved_claims: Dictionary = {}
	for m in w.npcs:
		saved_claims[m.id] = [m.claimed_role, m.claim_public]
		m.claim_public = false
		m.claimed_role = ""
	w.evil_plan["bluffs"] = {}
	var top: int = w.living().size() - 1
	# Two walking bluffs, one good walking claim: a count backing all three.
	w.evil_plan["bluffs"][evils[0].id] = "warden"
	w.evil_plan["bluffs"][evils[1].id] = "medium"
	g1.claim_public = true
	g1.claimed_role = "nightwatch"
	_check(LL.evil_count(w, lamp, 1, top) == 3, "two walking bluffs, three walking claims, one out: counts three (%d)" % LL.evil_count(w, lamp, 1, top))
	_check(LL.evil_count(w, lamp, 4, top) == 5, "two walking bluffs, more out than claims: one over the truth (%d)" % LL.evil_count(w, lamp, 4, top))
	# One walking bluff, two good walking claims: one under.
	w.evil_plan["bluffs"].erase(evils[1].id)
	g2.claim_public = true
	g2.claimed_role = "warden"
	_check(LL.evil_count(w, lamp, 5, top) == 2, "one walking bluff, two good walkers, five out: one under the three claims (%d)" % LL.evil_count(w, lamp, 5, top))
	_check(LL.evil_count(w, lamp, 2, top) == 1, "one walking bluff, two good walkers, two out: one under the truth (%d)" % LL.evil_count(w, lamp, 2, top))
	_check(LL.evil_count(w, lamp, 0, top) == -1, "nobody out: no count under nothing")
	# One walking bluff, one good walking claim: nothing of evil's own.
	g2.claim_public = false
	_check(LL.evil_count(w, lamp, 3, top) == -1, "one walking bluff and one good walker: no count of evil's own")
	# The draw: never the truth; leaning evil, evil's count.
	g2.claim_public = true
	_shares(w, "lamp count", 600, func(): return LL._broken_count(w, lamp, 5, top, st), 5, func(r): return r == 2)
	w.evil_plan["bluffs"] = saved_bluffs
	for m in w.npcs:
		m.claimed_role = saved_claims[m.id][0]
		m.claim_public = saved_claims[m.id][1]

	# ---- 6. Medium: leaning evil, what an evil bluffer would have said; evil's own tally of its
	# Medium frames untouched.
	var MD = C.role_def("medium")
	var med = goods[4]
	var dead = goods[5]
	dead.alive = false
	dead.death_cause = "demon"
	dead.death_day = 1
	w.evil_plan["scapegoat"] = g2.id
	var frames_before = w.evil_plan.get("medium_frames", 0)
	var lies: int = 0
	var bluffer: int = 0
	_lean(w, "evil")
	for i in 400:
		var it: Dictionary = MD._broken_item(w, med, dead, st)
		if not it.is_empty():
			bluffer += 1
			if it.get("lie", false) and not (str(it.get("type", "")) in ["nothing", "home"]):
				lies += 1
	_check(float(bluffer) / 400.0 > 0.3, "leaning evil, a broken Medium often hears an evil bluffer's message (%d of 400)" % bluffer)
	_check(lies == bluffer, "every such message is a falsehood: never \"nothing new\" or a night at home (Codex on #858)")
	_check(w.evil_plan.get("medium_frames", 0) == frames_before, "evil's Medium frame tally untouched")
	dead.alive = true
	dead.death_cause = ""
	dead.death_day = -1
	w.evil_plan["scapegoat"] = saved_sg

	if fails == 0:
		print("test_storyteller_batch4: ALL %d CHECKS PASSED" % checks)
		quit(0)
	else:
		printerr("test_storyteller_batch4: %d/%d FAILED" % [fails, checks])
		quit(1)
