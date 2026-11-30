## A failed Martyr save is evidence against the declarer (Michael, Nov 28: "They claimed Martyr,
## but the person wasn't spared. They may have been lying about their gift."). X declares Martyr
## for Y, Y is hanged anyway and X still stands, and X says Y must have been evil (Beadle's card
## shapes for the reworked Martyr: a `claim` card, and the outcome as an `info` card with
## {target, evil: true}). The player cites them in an "X is evil" case:
## - the Test juror reads the case as counting against X (an honest, healthy Martyr would have
##   died in Y's place unless Y registered evil);
## - evidence that Y was good makes it stronger;
## - on its own, with or without the claim, it reads Weak exactly (Michael, Nov 30: "suspicious,
##   but plenty of other explanations"), not Moderate;
## - the honest explanations (Y was evil or Marked, or X's gift was poisoned or Delusional) keep
##   it short of Strong.
##   godot --headless --path . --script res://tools/test_martyr_failed_save.gd
extends SceneTree
const GameBoard = preload("res://game/game_board.gd")
const Game = preload("res://game/game.gd")
const Live = preload("res://game/workshop_canvas.gd")
const CanvasModel = preload("res://workshop/canvas_model.gd")
const Solver = preload("res://workshop/solver.gd")
const Caches = preload("res://workshop/caches.gd")
const LiveActivity = preload("res://workshop/live_activity.gd")
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		print("FAIL: " + label)

## The case "X is evil" on a failed save: the outcome card, and optionally X's Martyr claim and
## two Seer readings that clear Y.
func _judge(with_claim: bool, y_good: bool) -> Dictionary:
	LiveActivity.cache.clear()
	Caches.clear_all()
	var g = Game.new()
	g.detailed_logging = false
	g.log_dir = "user://test_logs"
	g.new_case(1, 10)
	for p in g.w.npcs:
		p.info_log = []
		p.known_claims = {}
		p.beliefs = []
		p.ledger = {}
	g.w.day = 3
	var goods: Array = g.w.living_good()
	var x = goods[0]
	var y = goods[1]
	var texts: Array = []
	if y_good:
		for seer in [goods[2], goods[3]]:
			var q: int = GameBoard.add_card(g, {"kind": "info", "role": "seer", "source": seer.id, "day": 1, "phase": C.NIGHT,
				"data": {"pair": [y.id, goods[4].id], "yes": false}, "text": "%s's Seer reading: neither %s nor %s is the Demon." % [seer.name, y.name, goods[4].name]})
			texts.append(g.board[q - 1].text)
	# Y is hanged on day 2, and X still stands.
	y.alive = false
	y.death_day = 2
	y.death_cause = "executed"
	g.w.executions.append({"day": 2, "id": y.id})
	GameBoard.add_card(g, {"kind": "execution", "subject": [y.id], "source": "player", "day": 2, "phase": C.EVENING, "text": "%s was hanged on day 2." % y.name})
	if with_claim:
		var k: int = GameBoard.add_card(g, {"kind": "claim", "role": "martyr", "source": x.id, "subject": [x.id], "day": 2, "phase": C.EVENING,
			"text": "%s claims to be the Martyr." % x.name})
		texts.append(g.board[k - 1].text)
	var o: int = GameBoard.add_card(g, {"kind": "info", "role": "martyr", "source": x.id, "day": 2, "phase": C.EVENING, "data": {"target": y.id, "evil": true},
		"text": "%s: as the Martyr, I stood for %s; they hanged and I still stand, so they must have been evil." % [x.name, y.name]})
	texts.append(g.board[o - 1].text)
	var view: Dictionary = Live.view(g)
	var model = CanvasModel.new(view)
	model.contradiction_links = true
	model.marked_answers = false
	var premise: String = model.add_premise(x.id, "evil", Vector2(400, 40))
	var linked: int = 0
	for id in model.nodes:
		var nd = model.nodes[id]
		if nd.kind == "evidence" and Solver.card_by_id(view, nd.card).get("text", "") in texts:
			model.connect_cards(id, premise)
			linked += 1
	var r: Dictionary = Live.test_juror(g, model.compile(premise))
	r["linked"] = linked
	r["wanted"] = texts.size()
	return r

func _init() -> void:
	var outcome: Dictionary = _judge(false, false)
	var both: Dictionary = _judge(true, false)
	var cleared: Dictionary = _judge(false, true)
	for r in [outcome, both, cleared]:
		check(r.get("ready", false) and int(r.linked) == int(r.wanted), "the case cites every card and is ready (%d of %d, %s)" % [int(r.linked), int(r.wanted), str(r.get("issues", []))])
	var lr_o: float = float(outcome.get("lr", 0.0))
	var lr_b: float = float(both.get("lr", 0.0))
	var lr_c: float = float(cleared.get("lr", 0.0))
	print("outcome x%.2f (%s), with the claim x%.2f (%s), with Y cleared x%.2f (%s)" % [lr_o, outcome.get("category", ""), lr_b, both.get("category", ""), lr_c, cleared.get("category", "")])
	# Weak exactly on its own (Michael, Nov 30: "suspicious, but plenty of other explanations").
	check(lr_o >= Tuning.Workshop.LR_WEAK and str(outcome.get("category", "")) == "weak", "a failed save alone is Weak against the declarer (x%.2f, %s)" % [lr_o, outcome.get("category", "")])
	check(lr_b >= Tuning.Workshop.LR_WEAK and str(both.get("category", "")) == "weak", "and so is it with the claim (x%.2f, %s)" % [lr_b, both.get("category", "")])
	check(lr_c > lr_o, "evidence that the condemned was good makes it stronger (x%.2f > x%.2f)" % [lr_c, lr_o])
	check(str(cleared.get("category", "")) != "strong" and str(cleared.get("category", "")) != "damning", "the honest explanations keep it short of Strong (%s)" % cleared.get("category", ""))
	print("Martyr failed save: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
