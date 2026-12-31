## A Demon victim's cottage on the town map carries a mark at its top left (ui/map_view.gd,
## Michael, Dec 20): a question mark while its trace is still to be found, a checkmark once the
## player has searched it. Stages the Demon's kill on a real deal, then searches the scene.
## Each cottage also shows its resident's initial (playtest 73956; Michael, Dec 21).
## Headless: checks the choice of mark and its placement, not pixels.
##   godot --headless --path . --script res://tools/test_map_scene_marks.gd
extends SceneTree

const MapView = preload("res://ui/map_view.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const C = preload("res://sim/content.gd")

var _checks: int = 0
var _fails: int = 0

func _check(ok: bool, label: String) -> void:
	_checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		_fails += 1
		push_error("FAIL: " + label)

func _initialize() -> void:
	_check(ResourceLoader.exists("res://assets/ui/map_markers/scene_unsearched.png")
		and ResourceLoader.exists("res://assets/ui/map_markers/scene_searched.png"), "both marks have their art")

	# The murder is a controlled input, not an outcome to wait for (Codex on #1184; CLAUDE.md's
	# fixture rule): a bounded, setup-only deal search finds a cast with a living good soul, and
	# the Demon's own kill path (World._kill, as the night does) leaves the scene on that soul.
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		var goods: Array = g.w.living().filter(func(n): return not n.is_evil())
		return {"victim": goods[0]} if not goods.is_empty() and g.state == "day" else {}, 10)
	_check(not found.is_empty(), "a deal with a good soul to lose is found")
	if found.is_empty():
		print("%d checks, %d failed" % [_checks, _fails])
		quit(1)
		return
	var g = found.g
	g.w._kill(found.victim)
	_check(g.w.scenes.has("scene_" + found.victim.id), "the Demon's kill leaves a crime scene")
	var sid: String = "scene_" + found.victim.id
	var sc: Dictionary = g.w.scenes[sid]
	_check(MapView.scene_mark(sc) == "ui/map_markers/scene_unsearched", "an unsearched scene shows the question mark")
	g.command("go " + sid)
	g.command("search")
	_check(bool(sc.get("searched", false)), "the player searched the scene")
	_check(MapView.scene_mark(sc) == "ui/map_markers/scene_searched", "a searched scene shows the checkmark")

	# Searched once, it's done: no second search, and no time lost trying (Michael, Dec 30; playtest 57096).
	g.moved = true
	g.loc = sid
	g.state = "day"
	var at: Array = [g.w.day, g.w.phase]
	var said: String = str(g.command("search"))
	_check("already searched" in said and [g.w.day, g.w.phase] == at and g.moved, "a second search is refused, and costs nothing: %s" % said)
	var stand_in := {"g": g}   # place_shortcut reads only the game
	var again: Dictionary = preload("res://ui/main_actions.gd").place_shortcut(stand_in, sid)
	_check(again.disabled and "already searched" in again.tip, "the map's Search is greyed, and says why (%s)" % again.tip)
	sc["searched"] = false
	_check(not preload("res://ui/main_actions.gd").place_shortcut(stand_in, sid).disabled, "but not before it's searched")
	sc["searched"] = true

	var cottage := Rect2(100, 200, 80, 70)
	var r: Rect2 = MapView.scene_mark_rect(cottage)
	_check(r.position.x <= cottage.position.x and r.position.y <= cottage.position.y
		and r.end.x > cottage.position.x and r.end.y > cottage.position.y, "the mark sits over the cottage's top-left corner")
	_check(is_equal_approx(r.size.x, r.size.y), "the mark is round, not stretched")
	_check(MapView.scene_mark_rect(Rect2(0, 0, 900, 800)).size.x <= 34.0 and MapView.scene_mark_rect(Rect2(0, 0, 10, 9)).size.x >= 14.0,
		"the mark stays a small badge at every zoom")

	# Each cottage shows who lives there: their board colour and initial at the bottom middle,
	# faded once they've died (playtest 73956; Michael, Dec 21).
	var other = g.w.living()[0]
	var house := Rect2(300, 100, 90, 80)
	var m: Dictionary = MapView.resident_marker(other, house)
	_check(m["initial"] == other.name.substr(0, 1) and m["color"] == C.npc_color(other.id), "a cottage's marker is its resident's initial in their colour")
	_check(is_equal_approx(m["center"].x, house.get_center().x) and m["center"].y < house.end.y and m["center"].y + m["r"] > house.end.y - 1.0,
		"the marker sits at the bottom middle of the cottage")
	var dead: Dictionary = MapView.resident_marker(found.victim, house)
	_check(dead["color"].a < 1.0 and m["color"].a == 1.0, "a dead resident's marker is faded, a living one's is not")
	_check(MapView.resident_marker(other, Rect2(0, 0, 900, 800))["r"] <= 15.0 and MapView.resident_marker(other, Rect2(0, 0, 10, 9))["r"] >= 8.0,
		"the marker stays small at every zoom")
	print("%d checks, %d failed" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)
