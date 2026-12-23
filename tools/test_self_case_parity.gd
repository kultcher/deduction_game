## A case against the listener themselves is answered alike by good and evil, so the reply can't show
## which they are (playtest 38229, finding 1): a "suspicious" case is denied as an "evil" one is, nobody
## adds a remark about thin circumstantial evidence, and told twice both say it's the same case. On a
## played game's own votes, presented the way the game presents them.
##   godot --headless --path . --script res://tools/test_self_case_parity.gd
extends SceneTree
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Canvas = preload("res://workshop/canvas_model.gd")
const GamePresentation = preload("res://game/game_presentation.gd")
const Voices = preload("res://sim/dialogue_voices.gd")
var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

## The votes `who` cast to hang someone else.
func _votes(g, who: String) -> Array:
	return Live.view(g).cards.filter(func(c): return c.get("context_kind", "") == "vote" and who in c.data.get("yes", []) and c.data.get("nominee", "") != who)

## Files a case of this type against `who`, resting on those votes as circumstantial evidence.
func _file(g, who: String, ctype: String) -> int:
	var view: Dictionary = Live.view(g)
	var m = Canvas.new(view)
	var root: String = m.selected
	m.nodes[root].conclusion = {"type": ctype, "target": who, "at": view.alignment_epoch}
	var hub: String = m.add_circumstantial_hub()
	m.connect_cards(hub, root)
	for c in _votes(g, who):
		var nid: String = "e:" + str(c.id)
		m.nodes[nid] = {"id": nid, "kind": "evidence", "card": c.id, "at": [0, 0], "answers": {}, "reasons": {}, "citations": {}}
		m.connect_cards(nid, hub)
	return Live.file(g, m.compile(root), 0)

func _run() -> void:
	# A second-evening game where a good soul and an evil one each voted to hang someone else.
	var found: Dictionary = FixtureSeeds.search(2, func(g):
		var out: Dictionary = {}
		for n in g.w.living():
			if Voices.VOICES.has(n.id) and not _votes(g, n.id).is_empty():
				out["evil" if n.is_evil() else "good"] = n.id
		return out if out.size() == 2 else {}, 7)
	check(not found.is_empty(), "a game where a good soul and an evil one each voted to hang another")
	if found.is_empty():
		quit(1)
		return
	var g = found.g
	for ctype in ["suspicious", "evil"]:
		for side in ["good", "evil"]:
			var n = g.w.by_id[found[side]]
			var v: Dictionary = Voices.VOICES[n.id]
			var num: int = _file(g, n.id, ctype)
			check(num > 0, "a case that %s is %s files" % [n.id, ctype])
			if num <= 0:
				continue
			var said: Array = []
			for i in 2:
				var r: Dictionary = GamePresentation._evaluate_deduction(g, n, g.board[num - 1], 1.0, true, "private")
				said.append(str(r.lines[0].text) if not r.get("blocked", false) and not r.lines.is_empty() else "")
			check(said[0] == str(v.present_false_self), "%s (%s), told they're %s: the denial and nothing more: %s" % [n.id, side, ctype, said[0]])
			check(said[1] == str(v.present_repeat_private), "and told it again: it's the same case: %s" % said[1])
	print("Self case parity: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
