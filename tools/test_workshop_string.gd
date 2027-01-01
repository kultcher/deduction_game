## The Workshop's links as string and tacks (Michael, Dec 26; ui/workshop_string.gd): a link made by hand lands with a
## tack and settles, links that appear by themselves are simply there, and nothing runs while the board is at rest.
extends SceneTree

const Session = preload("res://workshop/session.gd")
const Model = preload("res://workshop/canvas_model.gd")
const CanvasView = preload("res://ui/workshop_canvas_view.gd")
const WorkshopString = preload("res://ui/workshop_string.gd")
const GameSettings = preload("res://ui/game_settings.gd")

var _checks := 0
var _fails := 0
var _landed := 0

func _check(cond: bool, msg: String) -> void:
	_checks += 1
	if not cond:
		_fails += 1
		print("FAIL: " + msg)

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	GameSettings._test_settings_path = "user://test_workshop_string.cfg"
	GameSettings.set_reduced_motion(false)
	var model = Model.new(Session.new(692).scenario.public_view)
	model.mockup()   # the Workshop's own example case
	var view = CanvasView.new()
	view.size = Vector2(1400, 900)
	view.model = model
	var drawer := Control.new()
	root.add_child(drawer)
	drawer.add_child(view)
	await process_frame
	await process_frame
	var strings = view.strings
	_check(model.links.size() >= 6 and strings.labels.size() == model.links.size(), "every link has its string (%d)" % model.links.size())
	_check(not strings.is_processing() and strings._landing.is_empty(), "a case that's opened is at rest: no tack lands by itself")
	# Two cards joined together have no arrow, and a card joined to a challenge points into it however it was drawn (Michael, Jan 1; playtest 54238).
	var cards: Array = model.nodes.keys().filter(func(id): return model.nodes[id].kind == "evidence")
	var premise: String = model.nodes.keys().filter(func(id): return model.nodes[id].kind == "premise")[0]
	model.nodes["call"] = {"id": "call", "kind": "modifier"}
	for c in [[cards[0], cards[1], "supports", ""], [cards[1], cards[0], "supports", ""], [cards[0], "call", "supports", "to"], ["call", cards[0], "supports", "from"],
			[cards[0], premise, "supports", "to"], [cards[0], cards[1], "contradicts", "to"]]:
		_check(strings.points({"from": c[0], "to": c[1], "kind": c[2]}) == c[3], "%s to %s, %s: the arrow is %s" % [model.nodes[c[0]].kind, model.nodes[c[1]].kind, c[2], "by the second" if c[3] == "to" else ("by the first" if c[3] == "from" else "left off")])
	model.nodes.erase("call")
	# A card nothing ties to the premise looks set aside, and says so on hover; once it's tied in, it doesn't (Michael, Dec 31).
	var kept: Array = model.links.duplicate()
	model.links = []
	view.queue_redraw()
	await process_frame
	await process_frame
	_check(view.outside.has(cards[0]) and not view.outside.has(premise), "a loose card is set aside, and the premise never is")
	_check(view._get_tooltip(view.hit[cards[0]].position + Vector2(20, 12)).begins_with(view.OUTSIDE), "its hover says so")
	_check(strings._dyed({"from": cards[0], "to": cards[1], "kind": "supports"}) != strings.dye("supports"), "a string between two such cards is paler")
	model.links = [{"from": cards[0], "to": premise, "kind": "supports"}]
	view.queue_redraw()
	await process_frame
	await process_frame
	_check(not view.outside.has(cards[0]) and view.outside.has(cards[1]) and not view._get_tooltip(view.hit[cards[0]].position + Vector2(20, 12)).contains(view.OUTSIDE), "tied to the premise, it's in the case")
	_check(strings._dyed(model.links[0]) == strings.dye("supports"), "and its string is the usual colour")
	model.links = kept
	view.queue_redraw()
	await process_frame
	await process_frame

	# Hangs between its tacks, below the straight line, and keeps clear of the card it leaves.
	var e: Array = strings.ends(Rect2(0, 500, 300, 200), Rect2(600, 0, 300, 200))
	var pts: PackedVector2Array = strings.hang(e[0], e[1], Vector2(0, strings.sag(e[0], e[1])))
	_check(pts[0] == e[0] and pts[-1] == e[1], "the string runs from tack to tack")
	_check(pts[pts.size() / 2].y > (e[0].y + e[1].y) / 2.0, "it sags")
	_check(e[0].x > 150.0 and e[1].x < 750.0, "tacks slide toward the card they lead to")
	var flat: Array = strings.ends(Rect2(0, 250, 300, 200), Rect2(800, 0, 300, 200))
	_check(flat[0].x == 300.0 and flat[1].x == 800.0, "a long flat string goes corner to corner, clear of the headers")
	var side: Array = strings.ends(Rect2(0, 0, 300, 200), Rect2(500, 40, 300, 200))
	_check(side[0].y == side[1].y and side[0].x < side[1].x, "neighbours are strung side to side")

	# A link made by hand, whichever way round it's stored.
	var edge: Dictionary = model.links[0]
	for pair in [[edge.from, edge.to, 1], [edge.to, edge.from, 0]]:
		_landed = 0
		strings.tack(pair[0], pair[1], func(): _landed += 1)
		var key: String = edge.from + ">" + edge.to
		_check(strings._landing.has(key) and strings._let_go_end(key) == pair[2], "the end let go of is the one that flies home")
		_check(strings.is_processing() and _landed == 0, "the sound waits for the tack")
		strings._process(WorkshopString.DROP + 0.01)
		_check(_landed == 1, "and has started by the time it's in")
		strings._process(WorkshopString.SETTLE + 0.01)
		_check(_landed == 1 and not strings.is_processing(), "once, and then the board is still")
	# Two in quick succession each have their own.
	_landed = 0
	var second: Dictionary = model.links[1]
	strings.tack(edge.from, edge.to, func(): _landed += 1)
	strings._process(0.05)
	strings.tack(second.from, second.to, func(): _landed += 1)
	strings._process(WorkshopString.DROP)
	strings._process(WorkshopString.DROP)
	_check(_landed == 2, "two quick links make two sounds, not three (%d)" % _landed)
	# Another tab's board starts at rest.
	var other = Model.new(Session.new(692).scenario.public_view)
	other.mockup()
	view.model = other
	view.queue_redraw()
	await process_frame
	await process_frame
	_check(strings._landing.is_empty() and not strings.is_processing(), "switching boards stops the landing")

	# The string in hand.
	view.linking = other.links[0].from
	view.queue_redraw()
	await process_frame
	await process_frame
	_check(strings.is_processing(), "the string in hand swings")
	drawer.hide()   # the Workshop is folded away with it still in hand (Codex on #1505)
	strings._process(0.02)
	_check(not strings.is_processing(), "it stops while the Workshop is hidden")
	drawer.show()
	await process_frame
	await process_frame
	_check(strings.is_processing(), "and swings again when it's back")
	view.linking = ""   # cancelled or refused: no tack
	view.queue_redraw()
	await process_frame
	strings.refresh()
	_check(strings._falling >= 0.0 and strings.is_processing(), "let go, it falls away")
	strings._process(WorkshopString.FALL + 0.01)
	_check(strings._falling < 0.0 and not strings.is_processing(), "and then the board is still")
	# Cutting: the string under the cursor is found, brightens, and falls in two.
	var cutting: Dictionary = other.links[0]
	var line: PackedVector2Array = strings._strung.filter(func(s): return s[0] == cutting)[0][1]
	var spot: Vector2 = line[line.size() / 2]
	_check(strings.string_at(spot + Vector2(3, 0)) == cutting and strings.string_at(Vector2(-400, -400)).is_empty(), "the string under the cursor, and none away from them")
	_check(strings.point_at(spot) and not strings.point_at(spot) and strings._over != "", "it brightens when it's pointed at")
	var asked := []
	view.cut_requested.connect(func(e, _at): asked.append(e))
	view.background_context_requested.connect(func(_at): asked.append("menu"))
	for at in [spot, Vector2(3, 3)]:
		view._card_at(at)
		for down in [true, false]:
			var press := InputEventMouseButton.new()
			press.button_index = MOUSE_BUTTON_RIGHT
			press.pressed = down
			press.position = at
			view._gui_input(press)
	_check(asked == [cutting, "menu"], "a right-click on a string asks to cut it; on bare cork it's still the menu (%s)" % str(asked.size()))
	view.linking = other.links[0].from   # with a string in hand, a right-click on another only lets go of it
	for down in [true, false]:
		var press := InputEventMouseButton.new()
		press.button_index = MOUSE_BUTTON_RIGHT
		press.pressed = down
		press.position = spot
		view._gui_input(press)
	_check(view.linking == "" and asked.size() == 2, "a string in hand is let go before any is cut")
	strings.refresh()
	strings._process(WorkshopString.FALL + 0.01)
	strings.cut(cutting, spot)
	_check(strings._cut.size() == 2 and strings.is_processing(), "its two ends fall")
	strings._process(WorkshopString.FALL + 0.01)
	_check(strings._cut.is_empty() and not strings.is_processing(), "and then the board is still")
	GameSettings.set_reduced_motion(true)
	_landed = 0
	strings.tack(other.links[0].from, other.links[0].to, func(): _landed += 1)
	view.linking = other.links[0].from
	view.queue_redraw()
	await process_frame
	await process_frame
	_check(_landed == 1 and strings._landing.is_empty() and not strings.is_processing(), "reduced motion: the link is simply there, with its sound, and nothing runs")
	# The card it was drawn from is removed with the string still in hand (Codex on #1505).
	var dropped := [0]
	view.link_cancelled.connect(func(): dropped[0] += 1)
	other.nodes.erase(view.linking)
	other.links = other.links.filter(func(e): return e.from != view.linking and e.to != view.linking)
	view.queue_redraw()
	await process_frame
	await process_frame
	_check(view.linking == "" and dropped[0] == 1 and not strings.is_processing(), "removing its card lets go of the string in hand")
	DirAccess.remove_absolute("user://test_workshop_string.cfg")
	GameSettings._test_settings_path = ""
	drawer.queue_free()
	print("%d checks, %d failed" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)
