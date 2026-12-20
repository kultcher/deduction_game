## A Demon victim's cottage on the town map carries a mark at its top left (ui/map_view.gd,
## Michael, Dec 20): a question mark while its trace is still to be found, a checkmark once the
## player has searched it. Plays a real case passively to its first murder, then searches it.
## Headless: checks the choice of mark and its placement, not pixels.
##   godot --headless --path . --script res://tools/test_map_scene_marks.gd
extends SceneTree

const MapView = preload("res://ui/map_view.gd")
const Game = preload("res://game/game.gd")

var _checks: int = 0
var _fails: int = 0

func _check(ok: bool, label: String) -> void:
	_checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		_fails += 1
		push_error("FAIL: " + label)

func _passive(g) -> String:
	match g.state:
		"approach": return "decline"
		"talk": return "bye"
		"meeting": return "done" if g.town_quiet else "wait"
		"nomination": return "vote no" if g.w.meeting.pending.get("proceeded", false) else "hear"
		"night": return "sleep"
	return "wait"

func _initialize() -> void:
	_check(ResourceLoader.exists("res://assets/ui/map_markers/scene_unsearched.png")
		and ResourceLoader.exists("res://assets/ui/map_markers/scene_searched.png"), "both marks have their art")

	# Any deal will do: play passively until the Demon's first murder leaves a scene by day.
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(7, 10)
	var steps := 0
	while steps < 200 and not g.w.game_over and not (g.state == "day" and not g.w.scenes.is_empty()):
		g.command(_passive(g))
		steps += 1
	_check(not g.w.scenes.is_empty() and g.state == "day", "a murder leaves a crime scene by day")
	if g.w.scenes.is_empty():
		print("%d checks, %d failed" % [_checks, _fails])
		quit(1)
		return
	var sid: String = g.w.scenes.keys()[0]
	var sc: Dictionary = g.w.scenes[sid]
	_check(MapView.scene_mark(sc) == "ui/map_markers/scene_unsearched", "an unsearched scene shows the question mark")
	g.command("go " + sid)
	g.command("search")
	_check(bool(sc.get("searched", false)), "the player searched the scene")
	_check(MapView.scene_mark(sc) == "ui/map_markers/scene_searched", "a searched scene shows the checkmark")

	var cottage := Rect2(100, 200, 80, 70)
	var r: Rect2 = MapView.scene_mark_rect(cottage)
	_check(r.position.x <= cottage.position.x and r.position.y <= cottage.position.y
		and r.end.x > cottage.position.x and r.end.y > cottage.position.y, "the mark sits over the cottage's top-left corner")
	_check(is_equal_approx(r.size.x, r.size.y), "the mark is round, not stretched")
	_check(MapView.scene_mark_rect(Rect2(0, 0, 900, 800)).size.x <= 34.0 and MapView.scene_mark_rect(Rect2(0, 0, 10, 9)).size.x >= 14.0,
		"the mark stays a small badge at every zoom")
	print("%d checks, %d failed" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)
