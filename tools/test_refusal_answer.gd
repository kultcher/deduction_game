## A refusal to say where one was is an answer about that night (Michael, Nov 30, playtest
## 90470; Workshop.REFUSAL_ANSWER_WEIGHT). Michael's four cases, on the case "X is evil":
##   1. "I was home", nothing against it          -> about nothing
##   2. a refusal, nothing against it             -> minor (here: near x1; the Stage 2 demeanor
##                                                   tell, not measured by this judge, adds a little)
##   3. "I was home" against a sighting of X out  -> strong, as before
##   4. a refusal against a sighting of X out     -> nearly as strong as 3 (REFUSAL_ANSWER_WEIGHT of
##                                                   it against the player's sighting; about as
##                                                   strong against an NPC's, see _four_cases)
## And: a fearful refusal costs less than a plain one, a gift refusal stays out of the movement
## model, and the C# kernel and the GDScript likelihood agree.
##   godot --headless --path . --script res://tools/test_refusal_answer.gd
extends SceneTree

const GameBoard = preload("res://game/game_board.gd")
const Game = preload("res://game/game.gd")
const Live = preload("res://game/workshop_canvas.gd")
const CanvasModel = preload("res://workshop/canvas_model.gd")
const Solver = preload("res://workshop/solver.gd")
const LiveActivity = preload("res://workshop/live_activity.gd")
const Tuning = preload("res://sim/tuning.gd")
const C = preload("res://sim/content.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	_cards()
	_four_cases("player")
	_four_cases("npc")
	_gd_parity()
	print("Refusal as an answer: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


func _game() -> Dictionary:
	var g = Game.new()
	g.log_dir = "user://test_logs"
	g.new_case(5, 7)
	g.w.day = 3
	var good: Array = g.w.living_good()
	var x = good[0]
	var s = good[1]
	var other: String = "market" if x.home_block != "market" else "docks"
	return {"g": g, "x": x, "s": s, "other": other}


func _card(view: Dictionary, text: String) -> Dictionary:
	for c in view.cards:
		if str(c.get("text", "")) == text:
			return c
	return {}


func _home(g, x) -> void:
	GameBoard.add_card(g, {"kind": "alibi", "subject": [x.id], "source": x.id, "day": 1, "phase": C.NIGHT, "home": true, "block": x.home_block, "text": "ANSWER"})


func _refuse(g, x, fear: bool = false) -> void:
	var r: Dictionary = {"kind": "refusal", "subject": [x.id], "source": x.id, "day": 1, "phase": C.NIGHT, "text": "ANSWER"}
	if fear:
		r["fear"] = true
	GameBoard.add_card(g, r)


func _seen(g, f: Dictionary, by: String) -> void:
	GameBoard.add_card(g, {"kind": "sighting", "subject": [f.x.id], "source": "player" if by == "player" else f.s.id, "day": 1, "phase": C.NIGHT, "block": f.other, "text": "SEEN"})


## The cards the judge builds from the receipts.
func _cards() -> void:
	var f: Dictionary = _game()
	_refuse(f.g, f.x)
	GameBoard.add_card(f.g, {"kind": "refusal", "subject": [f.x.id], "source": f.x.id, "withheld": true, "role": "seer", "text": "GIFT"})
	var view: Dictionary = Live.view(f.g)
	var r: Dictionary = _card(view, "ANSWER")
	check(str(r.get("kind", "")) == "refusal" and int(r.get("night", -1)) == 1 and is_equal_approx(float(r.get("answer_weight", -1.0)), Tuning.Workshop.REFUSAL_ANSWER_WEIGHT) and LiveActivity.is_night_refusal(r),
		"a whereabouts refusal keeps its night and the answer weight (night %d, weight %s)" % [int(r.get("night", -1)), str(r.get("answer_weight", "none"))])
	var gift: Dictionary = _card(view, "GIFT")
	check(not gift.is_empty() and not LiveActivity.is_night_refusal(gift) and int(gift.get("night", 0)) == -1,
		"a gift refusal keeps no night and stays out of the movement model")
	var h: Dictionary = _game()
	_refuse(h.g, h.x, true)
	var fr: Dictionary = _card(Live.view(h.g), "ANSWER")
	check(is_equal_approx(float(fr.get("answer_weight", -1.0)), Tuning.Workshop.REFUSAL_ANSWER_WEIGHT * Tuning.Workshop.CIRCUMSTANTIAL_REFUSAL_FEAR_DISCOUNT),
		"a fearful refusal takes the fear discount on its weight (%s)" % str(fr.get("answer_weight", "none")))


func _lr(answer: String, sighted: bool, by: String, fear: bool = false) -> float:
	var f: Dictionary = _game()
	var texts: Array = []
	if answer == "home":
		_home(f.g, f.x)
		texts.append("ANSWER")
	elif answer == "refusal":
		_refuse(f.g, f.x, fear)
		texts.append("ANSWER")
	if sighted:
		_seen(f.g, f, by)
		texts.append("SEEN")
	var shape: Dictionary = Live.shape_reading(f.g, _case(f.g, f.x.id, texts))
	return float(shape.get("lr", 0.0)) if shape.get("ready", false) else -1.0


func _four_cases(by: String) -> void:
	var seen_only: float = _lr("", true, by)
	var home: float = _lr("home", false, by)
	var refusal: float = _lr("refusal", false, by)
	var caught: float = _lr("home", true, by)
	var refused_seen: float = _lr("refusal", true, by)
	var feared_seen: float = _lr("refusal", true, by, true)
	print("  [%s sighter] seen alone x%.3f | home alone x%.3f | refusal alone x%.3f | home vs seen x%.3f | refusal vs seen x%.3f | fearful refusal vs seen x%.3f" % [by, seen_only, home, refusal, caught, refused_seen, feared_seen])
	var share: float = log(refused_seen / seen_only) / log(caught / seen_only) if caught > seen_only and seen_only > 0.0 else -1.0
	print("  [%s sighter] refusal's cost over the sighting alone, as a share of the caught lie's (log-odds): %.2f" % [by, share])
	check(home > 0.0 and absf(log(home)) < log(1.10), "[%s] \"I was home\" alone moves almost nothing (x%.3f)" % [by, home])
	check(refusal > 0.0 and refusal >= 1.0 and refusal < 1.10, "[%s] a refusal alone clears no one and costs little (x%.3f)" % [by, refusal])
	check(caught > seen_only, "[%s] a caught \"home\" lie weighs against them (x%.3f over the sighting's x%.3f)" % [by, caught, seen_only])
	check(refused_seen > seen_only, "[%s] a refusal against the sighting weighs against them (x%.3f)" % [by, refused_seen])
	# Against a sure sighting (the player's own), the refusal costs REFUSAL_ANSWER_WEIGHT of the
	# lie. Against an NPC's, which may itself be a lie, about the same as the lie: "I was home"
	# also clears a little in the worlds where the sighter lied, and a refusal clears no one.
	var lo: float = 0.75 if by == "player" else 0.8
	var hi: float = 0.95 if by == "player" else 1.1
	check(share > lo and share < hi, "[%s] it costs about %.0f%% of the caught lie (%.0f%%-%.0f%%)" % [by, 100.0 * share, 100.0 * lo, 100.0 * hi])
	check(feared_seen > seen_only and feared_seen < refused_seen, "[%s] a fearful refusal costs less than a plain one (x%.3f)" % [by, feared_seen])


## The GDScript likelihood and the C# kernel agree on a refusal.
func _gd_parity() -> void:
	var f: Dictionary = _game()
	_refuse(f.g, f.x)
	_seen(f.g, f, "npc")
	var view: Dictionary = Live.view(f.g)
	var cards: Array = view.cards.filter(func(c): return str(c.get("text", "")) in ["ANSWER", "SEEN"])
	var person: Dictionary = {}
	for p in view.people:
		if str(p.id) == f.x.id:
			person = p
	var worst: float = 0.0
	for al in ["good", "minion", "demon"]:
		var cs: float = LiveActivity._likelihood(view, cards, person, al)
		var gd: float = LiveActivity._likelihood_gd(view, cards, person, al)
		worst = maxf(worst, absf(cs - gd) / maxf(absf(gd), 1e-300))
	check(worst < 1e-12, "C# and GDScript agree on a refused night (worst relative gap %s)" % str(worst))


func _case(g, target: String, texts: Array) -> Dictionary:
	var view: Dictionary = Live.view(g)
	var model = CanvasModel.new(view)
	model.contradiction_links = true
	model.marked_answers = false
	var p: String = model.add_premise(target, "evil", Vector2(0, 0))
	for id in model.nodes:
		var nd = model.nodes[id]
		if nd.kind == "evidence" and str(Solver.card_by_id(view, nd.card).get("text", "")) in texts:
			model.connect_cards(id, p)
	return model.compile(p)
