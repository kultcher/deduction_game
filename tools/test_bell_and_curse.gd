## The Sexton's bell doesn't make someone the Revenant turned good again: "The Sexton's bell shouldn't make a revenant-turned person good
## again" (Michael, Jan 1). Only finding the totem does. A bell holding when the Revenant hangs still stops the curse landing.
## The Revenant, the totem and the vote are set on a dealt town, and World does the hanging, the nights and the search.
extends SceneTree
const Seeds = preload("res://tools/fixture_seeds.gd")
const C = preload("res://sim/content.gd")

var checks: int = 0
var fails: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_rung_after()
	_rung_before()
	_headline()
	print("Bell and curse: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## A dealt town with a Revenant and a good Sexton, on day 2 with a totem hidden, the Revenant hanged by good votes. `rung`: a bell holding then.
func _hanged(rung: bool) -> Dictionary:
	var f: Dictionary = Seeds.search_deal(func(g):
		var rv: Array = g.w.npcs.filter(func(m): return m.role == "revenant")
		var sx: Array = g.w.npcs.filter(func(m): return m.role == "sexton" and not m.is_evil() and m.secret_mod == "")
		return {} if rv.is_empty() or sx.is_empty() else {"rv": rv[0], "sx": sx[0]}, 10)
	check(not f.is_empty(), "a deal with a Revenant and a Sexton (setup only)")
	var w = f.g.w
	w.day = 2
	w.phase = C.EVENING
	if rung:
		w.sexton_suppression_night = 1
	var loc: String = C.LOCATIONS.keys()[0]
	w.totem = {"loc": loc, "day": 2, "owner": f.rv.id, "material": f.rv.home_block}
	var yes: Array = w.living_good().filter(func(m): return m != f.sx).slice(0, 5).map(func(m): return m.id)
	w.execute(f.rv.id, {"yes": yes, "no": [], "by": yes[0]})
	return {"g": f.g, "w": w, "sx": f.sx, "loc": loc}

func _rung_after() -> void:
	var s: Dictionary = _hanged(false)
	var w = s.w
	var v = w.by_id.get(w.curse.get("victim", ""), null)
	check(v != null and v.is_evil() and v.turned, "the curse turns someone who voted")
	if v == null:
		return
	# The Sexton has rung that night, as its gift leaves things when the bell works (Sexton.try_toll), and the night is resolved.
	w.phase = C.NIGHT
	s.sx.gift_used = true
	w.sexton_tolled_night = 2
	w.sexton_suppression_night = 2
	check(w.is_minion_suppressed(), "the bell holds that night")
	w.resolve_night()
	check(v.alive and v.is_evil() and v.turned and not w.curse.is_empty(), "through the night, the one it turned is still evil")
	w.day = 3
	var ok: bool = true
	for p in [C.MORNING, C.AFTERNOON, C.EVENING]:
		w.phase = p
		ok = ok and w.is_minion_suppressed() and v.is_evil() and v.turned and v in w.evil_team()
	check(ok, "and through the day after, while the bell still holds")
	check(not w.public_log.any(func(e): return e.get("kind", "") == "curse_lifted"), "so nobody is told the curse has lifted, which is all that ends it in their minds")
	w.find_totem(s.loc)
	check(not v.is_evil() and not v.turned, "finding the totem still frees them, bell or no bell")
	check(w.public_log.any(func(e): return e.get("kind", "") == "curse_lifted"), "and the town is told")

## The headline for burning a dead Revenant's totem says it freed somebody, when it did (Michael, Jan 2; playtest 11604).
func _headline() -> void:
	for freed in [true, false]:
		var s: Dictionary = _hanged(not freed)   # a bell at the hanging stops the curse, so there's nobody to free
		if s.w.totem.is_empty():
			s.w.totem = {"loc": s.loc, "day": 2, "owner": s.w.npcs.filter(func(m): return m.role == "revenant")[0].id, "material": "square"}
		s.g.state = "day"
		s.g.moved = true
		s.g.loc = s.loc
		s.g.events.clear()
		preload("res://game/game_day_night.gd")._search(s.g)
		var heads: Array = s.g.events.filter(func(e): return e.k == "headline" and e.kind == "totem").map(func(e): return e.subtitle)
		check(heads == ["The curse lifts. Whoever it turned is themselves again." if freed else "Its maker is already dead."], "%s: %s" % ["somebody freed" if freed else "nobody to free", heads])

func _rung_before() -> void:
	var s: Dictionary = _hanged(true)
	check(s.w.curse.is_empty() and not s.w.npcs.any(func(m): return m.turned), "a bell holding at the hanging stops the curse landing")
