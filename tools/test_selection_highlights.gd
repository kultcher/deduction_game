## The selection treatments (Limner, Nov 30):
##   - text fields: the focus box is an edge only, so clicking a read-only field (the end-of-game
##     grimoire, lies and talk tabs) no longer covers its text in paper; read-only text sits on
##     the navy inset panel in light ink;
##   - Places & sightings: the cells you spent a day phase on, and the nights you kept a vigil
##     over, are outlined (board_view.presence picks the cells; ui/board_marks.gd draws them);
##   - the Case Workshop's selected card has a light cyan ring, not the gold of a card being linked.
##   godot --headless --path . --script res://tools/test_selection_highlights.gd
extends SceneTree

const UITheme = preload("res://ui/theme.gd")
const BoardView = preload("res://ui/board_view.gd")
const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")

var _checks: int = 0
var _fails: int = 0

class FakeGame extends RefCounted:
	var watched: Array = []
	var board: Array = []

## board_view.presence() as "block|day:phase" -> kind.
func _cells(game) -> Dictionary:
	var out: Dictionary = {}
	for p in BoardView.presence(game):
		out["%s|%d:%d" % [p.block, int(p.time.day), int(p.time.phase)]] = p.kind
	return out

func _check(ok: bool, label: String) -> void:
	_checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		_fails += 1
		push_error("FAIL: " + label)

func _initialize() -> void:
	_test_theme()
	_test_presence_rules()
	_test_presence_in_play()
	_test_workshop_ring()
	print("%d checks, %d failed" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)

func _test_theme() -> void:
	var th: Theme = UITheme.make()
	for type in ["TextEdit", "LineEdit"]:
		var focus = th.get_stylebox("focus", type)
		_check(focus is StyleBoxFlat and not focus.draw_center, "%s: the focus box is an edge only, so it can't cover the text" % type)
	var ro = th.get_stylebox("read_only", "TextEdit")
	_check(ro is StyleBoxFlat and ro.bg_color.v < 0.3, "read-only text sits on a dark inset panel")
	var ink: Color = th.get_color("font_readonly_color", "TextEdit")
	_check(ink.v > 0.8, "read-only text is light, so it reads on that panel")
	var sel: Color = th.get_color("selection_color", "TextEdit")
	_check(sel.a > 0.2 and sel.a < 0.8, "selected text is marked but stays readable through the mark")

func _test_presence_rules() -> void:
	var f = FakeGame.new()
	f.watched = [{"day": 1, "phase": "morning", "block": "square", "at": {}}, {"day": 1, "phase": "evening", "block": "docks", "at": {}}]
	f.board = [
		{"n": 1, "kind": "vigil", "source": "player", "block": "hill", "day": 1, "phase": C.NIGHT},
		{"n": 2, "kind": "sighting", "source": "player", "vigil": true, "block": "market", "day": 2, "phase": C.NIGHT, "subject": ["p1"]},
		{"n": 3, "kind": "sighting", "source": "p4", "block": "square", "day": 2, "phase": C.NIGHT, "subject": ["p1"]},
		{"n": 4, "kind": "sighting", "source": "player", "block": "docks", "day": 2, "phase": C.NIGHT, "subject": ["p2"]},
	]
	var cells: Dictionary = _cells(f)
	_check(cells.get("square|1:%d" % C.MORNING, "") == "visit" and cells.get("docks|1:%d" % C.EVENING, "") == "visit", "each day phase you spent on a block is marked there")
	_check(cells.get("hill|1:%d" % C.NIGHT, "") == "lookout", "a quiet vigil is marked on its block and night")
	_check(cells.get("market|2:%d" % C.NIGHT, "") == "lookout", "a vigil that saw someone is marked too")
	_check(not cells.has("square|2:%d" % C.NIGHT), "someone else's night sighting isn't yours")
	_check(not cells.has("docks|2:%d" % C.NIGHT), "a night sighting of yours that wasn't a vigil isn't marked")
	_check(cells.size() == 4, "nothing else is marked (%d)" % cells.size())

func _test_presence_in_play() -> void:
	var g = Game.new()
	g.log_dir = "user://test_logs"
	g.new_case(7)
	for cmd in ["go square", "wait", "go market", "wait", "go docks", "wait"]:
		g.command(cmd)
	var tries: int = 0
	while g.state != "night" and tries < 40:
		tries += 1
		g.command("done" if g.town_quiet else "wait")
		if g.state not in ["meeting", "night"]:
			g.command(("no" if g.w.meeting.pending.get("proceeded", false) else "hear") if g.state == "nomination" else "no")
	_check(g.state == "night", "the scripted day reaches the night")
	g.command("vigil hill")
	var cells: Dictionary = _cells(g)
	_check(cells.get("square|1:%d" % C.MORNING, "") == "visit" and cells.get("market|1:%d" % C.AFTERNOON, "") == "visit" and cells.get("docks|1:%d" % C.EVENING, "") == "visit",
		"in play, the three blocks you spent the day on are marked")
	_check(cells.get("hill|1:%d" % C.NIGHT, "") == "lookout", "in play, the night's vigil is marked")

func _test_workshop_ring() -> void:
	var ring: Color = UITheme.color("selected")
	_check(ring.b > ring.r and ring.g > ring.r and ring.v > 0.85, "the selected card's ring is a light cyan")
	var navy: Color = UITheme.color("bg")
	_check(ring.get_luminance() - navy.get_luminance() > 0.5, "it stands out on the dark canvas")
	var halo: StyleBoxFlat = UITheme.selected_card_style(1.0)
	_check(not halo.draw_center and halo.border_color == ring and halo.get_expand_margin(SIDE_LEFT) > 0.0,
		"the halo is a ring outside the card, not a fill over its paper")
	var lo: Color = UITheme.color("presence_lookout")
	var vi: Color = UITheme.color("presence_visit")
	_check(lo.b > lo.r and vi.r > vi.b and lo.a < 0.8 and vi.a < 0.8, "the outlines are slight: warm for a day spent there, moon blue for a vigil")
	var src: String = FileAccess.get_file_as_string("res://ui/workshop_canvas_view.gd")
	_check(src.count("_card_frame(") >= 8, "every card kind draws its frame through the one helper")
	_check(not src.contains('Color("f7d988") if id == model.selected'), "the selected card no longer shares the linking gold")
