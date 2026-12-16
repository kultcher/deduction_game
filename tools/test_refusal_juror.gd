## The Test juror on a whereabouts refusal (Michael, Nov 30: refusing to say where one was, while
## a sighting places one out, costs nearly as much as a caught "home" lie). The judge's side is
## tools/test_refusal_answer.gd; this checks the town as it hears the case (Live.test_juror):
## - a refusal with nothing against it is about neutral;
## - a refusal against the player's sighting reads about as strong as the caught "home" lie.
## Today "about as" means within 10%: as heard, the refusal can come out a little stronger, because
## a "home" alibi still clears an evil speaker at home slightly (an evil one says "home" 0.9 of the
## time). TODO: when that rate goes (Argon's brief, item 1, approved by Michael), tighten the second
## check to "between the sighting alone and the caught lie".
##   godot --headless --path . --script res://tools/test_refusal_juror.gd
extends SceneTree

const GameBoard = preload("res://game/game_board.gd")
const Game = preload("res://game/game.gd")
const Live = preload("res://game/workshop_canvas.gd")
const CanvasModel = preload("res://workshop/canvas_model.gd")
const Solver = preload("res://workshop/solver.gd")
const C = preload("res://sim/content.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		print("FAIL: " + label)

## X's answer about night 1 ("home", a refusal, or none), with or without the player's sighting of
## X on another block that night, judged as "X is evil" by the Test juror.
func _lr(seed: int, answer: String, sighted: bool) -> float:
	var g = Game.new()
	g.log_dir = "user://test_logs"
	g.new_case(seed, 7)
	g.w.day = 3
	var good: Array = g.w.living_good()
	var x = good[0]
	var other: String = "market" if x.home_block != "market" else "docks"
	var texts: Array = []
	if answer == "home":
		GameBoard.add_card(g, {"kind": "alibi", "subject": [x.id], "source": x.id, "day": 1, "phase": C.NIGHT, "home": true, "block": x.home_block,
			"text": "%s says they were home on night 1." % x.name})
		texts.append("%s says they were home on night 1." % x.name)
	elif answer == "refusal":
		GameBoard.add_card(g, {"kind": "refusal", "subject": [x.id], "source": x.id, "day": 1, "phase": C.NIGHT,
			"text": "%s won't say where they were on night 1." % x.name})
		texts.append("%s won't say where they were on night 1." % x.name)
	if sighted:
		GameBoard.add_card(g, {"kind": "sighting", "subject": [x.id], "source": "player", "day": 1, "phase": C.NIGHT, "block": other,
			"text": "Night 1: you saw %s on the %s." % [x.name, other]})
		texts.append("Night 1: you saw %s on the %s." % [x.name, other])
	var view: Dictionary = Live.view(g)
	var model = CanvasModel.new(view)
	model.contradiction_links = true
	model.marked_answers = false
	var p: String = model.add_premise(x.id, "evil", Vector2(0, 0))
	for id in model.nodes:
		var nd = model.nodes[id]
		if nd.kind == "evidence" and str(Solver.card_by_id(view, nd.card).get("text", "")) in texts:
			model.connect_cards(id, p)
	var r: Dictionary = Live.test_juror(g, model.compile(p))
	return float(r.get("lr", 0.0)) if r.get("ready", false) else -1.0

func _init() -> void:
	for seed in [5, 1]:
		var seen: float = _lr(seed, "", true)
		var refusal: float = _lr(seed, "refusal", false)
		var caught: float = _lr(seed, "home", true)
		var refused: float = _lr(seed, "refusal", true)
		print("deal %d: seen alone x%.3f | refusal alone x%.3f | caught 'home' x%.3f | refusal vs seen x%.3f" % [seed, seen, refusal, caught, refused])
		check(seen > 0.0 and refusal > 0.0 and caught > 0.0 and refused > 0.0, "deal %d: every case is ready" % seed)
		check(absf(refusal - 1.0) <= 0.05, "deal %d: a refusal with nothing against it is about neutral (x%.3f)" % [seed, refusal])
		check(refused > 1.0 and absf(refused / caught - 1.0) <= 0.10, "deal %d: a refusal against your sighting reads about as strong as the caught lie (x%.3f vs x%.3f)" % [seed, refused, caught])
		check(refused > seen, "deal %d: and it adds to the sighting (x%.3f vs x%.3f alone)" % [seed, refused, seen])
	print("Refusal, as the juror hears it: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
