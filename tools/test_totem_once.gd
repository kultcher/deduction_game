## Once a totem is burned, the Revenant can't hide another that day, even one hidden that same morning (Michael, Jan 1).
##   godot --headless --path . --script res://tools/test_totem_once.gd
## The day is stepped by hand and the hiding draw set to yes, so that only the rule can stop it.
extends SceneTree
const C = preload("res://sim/content.gd")
const Mind = preload("res://sim/mind.gd")
const Evil = preload("res://sim/evil.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")

var checks: int = 0
var fails: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	var s: Dictionary = Seeds.search_deal(func(g):
		var rv: Array = g.w.npcs.filter(func(m): return m.role == "revenant")
		return {} if rv.is_empty() else {"rv": rv[0]}, 10)
	check(not s.is_empty(), "a deal with a Revenant (setup only)")
	if not s.is_empty():
		_burned_same_day(s.g.w, s.rv)
	print("Totem once a day: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _hides(w, rv, day: int, phase: int) -> bool:
	w.day = day
	w.phase = phase
	rv.loc = C.LOCATIONS.keys()[0]
	C.role_def("revenant").run_day_gift(w, rv, Mind, Evil)
	return not w.totem.is_empty()

func _burned_same_day(w, rv) -> void:
	w.decision_draw_override = func(_d, _p, _n, topic, _t, _e, draw, _s): return 0.0 if topic == "place_totem_now" else draw
	w.totem = {}
	w.totem_at_dawn = false
	check(_hides(w, rv, 2, C.MORNING), "with none in play, it hides one in the morning")
	check(not w.find_totem(w.totem.loc).is_empty(), "the Demonologist burns it that morning")
	check(not _hides(w, rv, 2, C.AFTERNOON) and not _hides(w, rv, 2, C.EVENING), "it hides no other that day")
	w.totem_at_dawn = not w.totem.is_empty()   # as World.start_phase has it each morning
	check(_hides(w, rv, 3, C.MORNING), "the next day it may")
	# One already hidden when the day began, as before.
	w.totem_at_dawn = true
	w.day = 4
	w.find_totem(w.totem.loc)
	check(not _hides(w, rv, 4, C.EVENING), "nor on a day that began with one, once that's burned")
