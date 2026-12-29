## Storyteller Phase 2, batch 4 (sim/storyteller.gd; Michael's Dec 7 rules): the night watchers.
## A broken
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
			if r == truth:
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
	var g1 = goods[1]
	var g2 = goods[2]
	var saved_sg = w.evil_plan.get("scapegoat", "")
	w.changeling_id = ""
	w.changeling_face = ""

	# ---- 1. Lamplighter: evil's count.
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

	# ---- 2. Medium: leaning evil, what an evil bluffer would have said; evil's own tally of its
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
