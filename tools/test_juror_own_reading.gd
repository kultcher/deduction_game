## The Test juror on the accused's own readings (Lantern's heard-reliability split, #756; Quill's
## trace, Dec 4). As the town hears it, a reading only loses weight: hearing doubt pulls it toward
## neutral, never past it, so a teller doesn't look more evil merely for having given a reading.
## For each card, the juror's odds on "M is evil" lie between full weight (the judge with a neutral
## listener) and neutral, within a small margin. Cards told by M and by someone else, Archivist and
## Seer (both answers). Before #756 M's own Archivist reading read x1.16 against M as heard (x0.99
## at full weight), and its Seer "yes" x1.17 (x1.06).
##   godot --headless --path . --script res://tools/test_juror_own_reading.gd
extends SceneTree

const GameBoard = preload("res://game/game_board.gd")
const Game = preload("res://game/game.gd")
const Live = preload("res://game/workshop_canvas.gd")
const CanvasModel = preload("res://workshop/canvas_model.gd")
const Solver = preload("res://workshop/solver.gd")
const C = preload("res://sim/content.gd")

## How far past the band (as a ratio) the juror may sit: rounding and the heard listener's own
## small shifts.
const MARGIN := 1.03

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		print("FAIL: " + label)

## {juror, full} for one card on "M is evil", or {} when either isn't ready.
func _case(seed: int, variant: String) -> Dictionary:
	var g = Game.new()
	g.log_dir = "user://test_logs"
	g.new_case(seed, 10)
	g.w.day = 4
	for n in g.w.npcs:
		n.info_log.clear()
		n.known_claims.clear()
		n.beliefs.clear()
		n.ledger.clear()
	var goods: Array = g.w.living_good()
	var m = goods[0]
	var p = goods[5]
	var card: Dictionary = {}
	match variant:
		"m_archivist":
			card = {"kind": "info", "role": "archivist", "source": m.id, "day": 0, "phase": C.NIGHT,
				"data": {"pair": [goods[1].id, goods[2].id], "role": str(g.w.case_script.minions[0])}}
		"m_seer_no", "m_seer_yes":
			card = {"kind": "info", "role": "seer", "source": m.id, "day": 1, "phase": C.NIGHT,
				"data": {"pair": [goods[1].id, goods[2].id], "yes": variant == "m_seer_yes"}}
		"other_seer":
			card = {"kind": "info", "role": "seer", "source": p.id, "day": 1, "phase": C.NIGHT,
				"data": {"pair": [goods[1].id, goods[2].id], "yes": false}}
		"other_seer_on_m":
			card = {"kind": "info", "role": "seer", "source": p.id, "day": 1, "phase": C.NIGHT,
				"data": {"pair": [m.id, goods[2].id], "yes": false}}
	card["text"] = "PROBE " + variant
	GameBoard.add_card(g, card)
	var view: Dictionary = Live.view(g)
	var model = CanvasModel.new(view)
	model.contradiction_links = true
	model.marked_answers = false
	var prem: String = model.add_premise(m.id, "evil", Vector2(0, 0))
	for id in model.nodes:
		var nd = model.nodes[id]
		if nd.kind == "evidence" and str(Solver.card_by_id(view, nd.card).get("text", "")) == card.text:
			model.connect_cards(id, prem)
	var value = model.compile(prem)
	var j: Dictionary = Live.test_juror(g, value)
	var f: Dictionary = Live.shape_reading(g, value)
	if not j.get("ready", false) or not f.has("lr"):
		return {}
	return {"juror": float(j.lr), "full": float(f.lr)}

func _init() -> void:
	for seed in [1, 2]:
		for variant in ["m_archivist", "m_seer_no", "m_seer_yes", "other_seer", "other_seer_on_m"]:
			var r: Dictionary = _case(seed, variant)
			check(not r.is_empty(), "seed %d %s: both readings are ready" % [seed, variant])
			if r.is_empty():
				continue
			var lo: float = minf(r.full, 1.0) / MARGIN
			var hi: float = maxf(r.full, 1.0) * MARGIN
			print("seed %d %-16s juror x%.3f  full x%.3f" % [seed, variant, r.juror, r.full])
			check(r.juror >= lo and r.juror <= hi,
				"seed %d %s: as heard, the reading lies between full weight and neutral (juror x%.3f, full x%.3f)" % [seed, variant, r.juror, r.full])
	print("The juror on the accused's own readings: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
