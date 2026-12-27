## In the Workshop, a Gainsayer's "there's no Changeling" contradicts "that was a Changeling in my face", and "nobody is Ill-Omened"
## contradicts someone claiming to be (Michael, Dec 27; playtest 76676). What the judge makes of the two is its own (test_gainsayer_judge).
##   godot --headless --path . --script res://tools/test_gainsayer_contradicts.gd
## On a real deal with a real Gainsayer's reading. The evil excuse and burden claim are made here, as evil makes them.
extends SceneTree
const Seeds = preload("res://tools/fixture_seeds.gd")
const Dealt = preload("res://tools/test_gainsayer.gd")
const GameBoard = preload("res://game/game_board.gd")
const Bridge = preload("res://game/workshop_bridge.gd")
const Live = preload("res://game/workshop_canvas.gd")
const CanvasModel = preload("res://workshop/canvas_model.gd")
const Assess = preload("res://workshop/live_assessment.gd")
const Evidence = preload("res://workshop/live_evidence.gd")
const OwnFace = preload("res://sim/own_face.gd")
const C = preload("res://sim/content.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

## Links two board cards both ways round, each on a fresh canvas: the contradiction it makes, or {}.
func _linked(g, a: int, b: int) -> Dictionary:
	var ids: Array = [a, b].map(func(n): return Evidence.normalize_card(GameBoard.receipt_by_number(g, n)).id)
	var got: Array = []
	for order in [ids, [ids[1], ids[0]]]:
		var model = CanvasModel.new(Live.view(g))
		model.contradiction_links = true
		var nodes: Dictionary = {}
		for nid in model.nodes:
			if model.nodes[nid].kind == "evidence" and model.nodes[nid].card in ids:
				nodes[model.nodes[nid].card] = nid
		var why: String = model.connect_cards(nodes[order[0]], nodes[order[1]])
		var links: Array = model.links.filter(func(l): return l.kind == "contradicts")
		got.append({"why": why, "dispute": links[0].dispute if links.size() == 1 else {}, "model": model, "challenged": nodes[ids[1]]})
	return got[0] if got[0].dispute == got[1].dispute else {}

func _run() -> void:
	# Setup only: a good Gainsayer who learned there's no Changeling and named a burden, and a Minion.
	var f: Dictionary = Seeds.search_deal(func(g):
		var gs = g.w.living_with_role("gainsayer")
		if gs == null or gs.is_evil() or gs.info_log.is_empty():
			return {}
		var d: Dictionary = gs.info_log[0].data
		var minions: Array = g.w.living().filter(func(n): return n.is_evil() and n.id != g.w.demon_id)
		return {"gs": gs, "evil": minions[0]} if d.get("minion", "") == "changeling" and d.get("secret", "") != "" and not minions.is_empty() else {}, 7, Seeds.SEEDS_FROM, 200, Dealt.dealt_from)
	check(not f.is_empty(), "a deal whose Gainsayer learned there's no Changeling")
	if f.is_empty():
		_done()
		return
	var g = f.g
	var evil = f.evil
	var told: Dictionary = f.gs.info_log[0]
	var reading: int = GameBoard.add_card(g, Bridge._reading(f.gs.id, told))
	var excuse: int = GameBoard.add_card(g, OwnFace.fact(g.w, evil, {"block": evil.home_block, "day": 1}))
	var burden := func(kind: String) -> int: return GameBoard.add_card(g, {"kind": "secret", "subject": [evil.id], "owner": evil.id, "source": evil.id, "secret_kind": kind, "mod": kind,
		"burden": true, "public": true, "text": "%s claims the burden %s." % [evil.name, kind], "observed_at": {"day": 1, "phase": "evening"}})   # as Burdens.tell makes them
	var claim: int = burden.call(told.data.secret)
	var unnamed: int = burden.call(["marked", "unrequited"].filter(func(b): return b != told.data.secret)[0])
	for pair in [[excuse, "a Changeling excuse"], [claim, "a claim to the burden it rules out"]]:
		var got: Dictionary = _linked(g, reading, pair[0])
		var ids: Array = [reading, pair[0]].map(func(n): return Evidence.normalize_card(GameBoard.receipt_by_number(g, n)).id)
		check(got.get("dispute", {}).get("preferred", "") == ids[0] and got.dispute.get("challenged", "") == ids[1], "it contradicts %s, whichever is linked to the other" % pair[1])
		if got.is_empty():
			continue
		var model = got.model
		var p: String = model.add_premise(evil.id, "evil", Vector2.ZERO)
		for nid in model.nodes.keys():
			if model.nodes[nid].kind == "evidence" and model.nodes[nid].card in ids:
				model.connect_cards(nid, p)
		var value: Dictionary = model.compile(p)
		check(value.disputes.size() == 1 and Live.test_juror(g, value).get("ready", false), "and a case can rest on it (%s)" % str(Live.test_juror(g, value).get("issues", [])))
		check(model.report_doubtable(got.challenged), "or the Gainsayer can be the one doubted")
	check(_linked(g, reading, unnamed).get("dispute", {}).is_empty(), "a burden it says nothing of isn't contradicted")
	_done()

func _done() -> void:
	print("%d checks, %d failed" % [checks, fails])
	quit(1 if fails > 0 else 0)
