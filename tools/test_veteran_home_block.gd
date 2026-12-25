## The Veteran learns the block the attacker came from: its home (Michael, Dec 8), not the last
## block on its walk. A walk with a stop on the way (an errand before the hunt) still points home;
## a Maniac hunting in the Demon's place points at the Maniac's home. The judge's approach check
## (workshop/role_constraints.gd) asks the same: the Demon lives on the block heard.
extends SceneTree

const C = preload("res://sim/content.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks: int = 0
var fails: int = 0


func _check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + msg)


func _init() -> void:
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		var w = g.w
		var dm = w.by_id.get(w.demon_id, null)
		var goods: Array = w.npcs.filter(func(m): return not m.is_evil() and dm != null and m.home_block != dm.home_block)
		return {"ok": true} if dm != null and dm.role == "demon" and not goods.is_empty() else {}, 10)
	_check(not found.is_empty(), "found a deal with an ordinary Demon and a good soul on another block")
	if found.is_empty():
		printerr("test_veteran_home_block: no fixture deal found")
		quit(1)
		return
	var w = found.g.w
	w.day = 2
	var dm = w.demon()
	var vet = w.npcs.filter(func(m): return not m.is_evil() and m.home_block != dm.home_block)[0]
	vet.role = "veteran"
	vet.vet_used = false
	# A walk with a stop on the way: home, another block, then the Veteran's.
	var blocks: Array = C.BLOCKS.keys()
	var mid: String = ""
	for b in blocks:
		if b != dm.home_block and b != vet.home_block:
			mid = b
			break
	dm.night_path = [dm.home_block, mid, vet.home_block]
	w._veteran_survives(vet)
	var e: Dictionary = vet.info_log[-1]
	_check(str(e.data.block) == dm.home_block, "a walk with a stop on the way: the Veteran learns the Demon's home block (%s), not %s" % [dm.home_block, mid])
	_check(e.text.contains("came from %s" % C.block_name(dm.home_block)), "the reading says where the attacker came from: %s" % e.text)
	_check(vet.vet_used, "the Veteran's one survival is spent")

	if fails == 0:
		print("test_veteran_home_block: ALL %d CHECKS PASSED" % checks)
		quit(0)
	else:
		printerr("test_veteran_home_block: %d/%d FAILED" % [fails, checks])
		quit(1)
