## "I was out because I'm the <gift>", said up for hanging, only of a night that gift could take them out (playtest 79944, seq 537: Merritt, evil, called out by
## the Confessor on the first night, said it was being the Medium, with nobody dead yet to sit with; Michael, Jan 1). Checks:
##   - evil bluffing the Medium doesn't say so of the first night, and gives an account of that night instead;
##   - bluffing the Lamplighter, which walks every night, it still does;
##   - a real Medium out on an errand of their own that night doesn't say so either, and one out for the gift does.
## The deal is found by setup alone. The claims, the sighting and where each of them was that night are set by hand, on people the deal could give them to.
##   godot --headless --path . --script res://tools/test_gift_excuse_night.gd
extends SceneTree

const Mind = preload("res://sim/mind.gd")
const C = preload("res://sim/content.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	_evil("medium", false)
	_evil("lamplighter", true)
	_good(true)
	_good(false)
	print("A gift as the excuse for a night: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## Up for hanging on day 2, nominated by somebody good who tells the town they saw them out on the first night after the player came.
func _defend(w, d) -> Dictionary:
	var by = w.living_good().filter(func(n): return n != d)[0]
	var block: String = C.BLOCKS.keys().filter(func(b): return b != d.home_block and b != by.home_block)[0]
	by.beliefs.append({"kind": "saw", "who": d.id, "loc": "", "block": block, "day": 1, "phase": C.NIGHT, "how": "street", "detail": "street"})
	# Every choice to speak up goes ahead, so only the night can stop it.
	w.decision_draw_override = func(_d, _p, _w, _topic, _t, _e, _draw, _s): return 0.0
	var res: Dictionary = Mind.defend_self(w, d, by.id, [{"kind": "sighting", "source": by.id, "subject": [d.id], "block": block, "day": 1, "phase": C.NIGHT}])
	res["text"] = " ".join(PackedStringArray(res.lines.map(func(l): return str(l.get("text", "")))))
	return res


func _evil(bluff: String, says: bool) -> void:
	var s: Dictionary = Seeds.search(2, func(g):
		var ms: Array = g.w.evil_team().filter(func(m): return m.alive and m.id != g.w.demon_id and m.claimed_role == "" and m.dialogue_memory.get("night_accounts", {}).is_empty())
		# Nobody had died before that night, and nobody good holds or claims the gift.
		return {} if ms.is_empty() or g.w.npcs.any(func(n): return bluff in [n.role, n.claimed_role] or (not n.alive and int(n.death_day) < 1)) else {"m": ms[0]}, 7, Seeds.SEEDS_FROM, Seeds.SEEDS_COUNT, null, func(g): return not g.w.npcs.any(func(n): return n.role == bluff))
	check(not s.is_empty(), "a Minion who could bluff the %s (setup only)" % C.role_name(bluff))
	if s.is_empty():
		return
	var w = s.g.w
	w.evil_plan["bluffs"][s.m.id] = bluff
	s.m.claimed_role = bluff
	s.m.claim_public = true
	s.m.max_tier = 3
	s.m.info_log = []
	s.m.history[w.time_key(1, C.NIGHT)] = "home:" + s.m.home_block   # as the Confessor's summons leaves it: nobody remembers one
	var res: Dictionary = _defend(w, s.m)
	check(("reveal" in res.moves) == says, "evil's %s %s the gift as the reason it was out (%s: %s)" % [C.role_name(bluff), "gives" if says else "doesn't give", res.moves, res.text])
	if not says:
		check(not res.moves.is_empty() and res.text != "", "and says something else of that night instead")


func _good(errand: bool) -> void:
	var s: Dictionary = Seeds.search(2, func(g):
		var ms: Array = g.w.living_good().filter(func(n): return n.role == "medium" and n.dialogue_memory.get("night_accounts", {}).is_empty())
		return {} if ms.is_empty() else {"m": ms[0]}, 7, Seeds.SEEDS_FROM, Seeds.SEEDS_COUNT, null, func(g): return g.w.npcs.any(func(n): return n.role == "medium"))
	check(not s.is_empty(), "a living Medium (setup only)")
	if s.is_empty():
		return
	var w = s.g.w
	var d = s.m
	d.claimed_role = "medium"
	d.claim_public = true
	d.max_tier = 3
	var block: String = C.BLOCKS.keys().filter(func(b): return b != d.home_block)[0]
	d.history[w.time_key(1, C.NIGHT)] = "night:" + block
	d.info_log = d.info_log.filter(func(e): return int(e.get("day", -1)) != 1)
	d.secret = {}
	if errand:
		Seeds.make_unrequited(w, d, block)
	w.night_walkers = [{"id": d.id, "block": block, "path": [d.home_block, block], "why": "secret: an errand" if errand else "at a hearth"}]
	var res: Dictionary = _defend(w, d)
	check(("reveal" in res.moves) == not errand, "a real Medium out %s %s (%s)" % ["on an errand" if errand else "for the gift", "doesn't put it down to the gift" if errand else "says so", res.moves])
