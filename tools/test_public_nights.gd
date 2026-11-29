## Night 0 as the town hears it (Michael, Nov 29): to the player in private an NPC says "the
## night before you arrived"; at a meeting or the podium, "the night before the Demonologist
## arrived". The plain statement keeps the private form.
##   godot --headless --path . --script res://tools/test_public_nights.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _said(g, state: String, text: String, extra: Dictionary = {}) -> Dictionary:
	g.events = []
	g.state = state
	var line: Dictionary = {"speaker": g.w.npcs[0].id, "name": g.w.npcs[0].name, "text": text}
	line.merge(extra)
	g._line(line)
	return g.events.back()

func _initialize() -> void:
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(692, 7)
	var home: String = "I was home %s." % C.spoken_when(0, 2)
	check(home == "I was home the night before you arrived.", "the plain form (%s)" % home)
	var e: Dictionary = _said(g, "talk", home)
	check(e.text == home, "in private, to you: \"the night before you arrived\"")
	for st in ["meeting", "nomination"]:
		e = _said(g, st, home)
		check(e.text == "I was home the night before the Demonologist arrived." and e.statement == home, "at the %s, the town hears \"the Demonologist\", and the statement keeps its plain form" % st)
	e = _said(g, "meeting", "The night before you arrived, I slept.")
	check(e.text == "The night before the Demonologist arrived, I slept.", "capitalised too")
	e = _said(g, "meeting", "I was out on night 0.")
	check(e.text == "I was out on the night before the Demonologist arrived.", "a bare \"night 0\" reads the public way at a meeting (%s)" % e.text)
	e = _said(g, "day", "I was home the night before you arrived.", {"public": true})
	check(e.text.contains("the Demonologist"), "a line marked public says it too, wherever it's said")
	print("Public nights: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
