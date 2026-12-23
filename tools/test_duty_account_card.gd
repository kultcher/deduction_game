## A night's account from someone whose gift takes them out ("Walking the lamp route, as I do every
## night") is a card of its own in the Workshop. It gives where they were and why, not that night's
## result, so it shows only its own words. Playtest 32927, card 90: Agnes's account read "0 others out
## that night", and nobody could be picked. Checked for every gift that has such an account, from the
## real holder. (A Confessor's is an ordinary sighting, and isn't drawn as a reading.)
##   godot --headless --path . --script res://tools/test_duty_account_card.gd
extends SceneTree
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Game = preload("res://game/game.gd")
const GameBoard = preload("res://game/game_board.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Canvas = preload("res://workshop/canvas_model.gd")
const Editor = preload("res://ui/live_case_workshop.gd")
const Mind = preload("res://sim/mind.gd")
var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

## A game whose living holder of `role` was out on their gift's work on an earlier night: {g, n, fact}.
## Their claim is their true gift, and the account is what asking them about that night gives. The
## Lamplighter and the Night Watch walk before you arrive, so a fresh deal will do; the Medium needs
## a death first and the Sexton chooses its night, so those are played, in deals that have one.
func _account(role: String) -> Dictionary:
	if role in ["lamplighter", "nightwatch"]:
		return FixtureSeeds.search_deal(func(g): return _told(g, role, [0]), 10)
	for seed_v in range(FixtureSeeds.SEEDS_FROM, FixtureSeeds.SEEDS_FROM + FixtureSeeds.SEEDS_COUNT):
		var deal = Game.new()
		deal.detailed_logging = false
		deal.new_case(seed_v, 7)
		if not deal.w.living_good().any(func(n): return n.role == role):
			continue
		var g = FixtureSeeds.play_to_meeting(seed_v, 3 if role == "medium" else 2, 7)
		var found: Dictionary = _told(g, role, [1, 2] if role == "medium" else [1]) if g != null else {}
		if not found.is_empty():
			return found
	return {}

func _told(g, role: String, nights: Array) -> Dictionary:
	for n in g.w.living_good():
		if n.role != role or not nights.any(func(nd): return FixtureSeeds.was_out(g.w, n, nd)):
			continue
		FixtureSeeds.inject_claim(n, role)
		for night in nights:
			for fact in Mind.answer_night(g.w, n, night).get("facts", []):
				if fact.get("watch_claim", false) or str(fact.get("duty", "")) == role:
					return {"g": g, "n": n, "fact": fact}
	return {}

func _labels(node: Node) -> String:
	var out: String = (node.text + "\n") if node is Label else ""
	for c in node.get_children():
		out += _labels(c)
	return out

func _run() -> void:
	for role in ["lamplighter", "nightwatch", "medium", "sexton"]:
		var found: Dictionary = _account(role)
		check(not found.is_empty(), "a real %s tells of a night out on their gift's work" % role)
		if found.is_empty():
			continue
		var g = found.g
		var n = found.n
		var number: int = GameBoard.add_card(g, found.fact)
		var editor = Editor.new()
		editor.g = g
		root.add_child(editor)
		await process_frame
		editor.add_evidence(number)
		var card_id: String = Live.Evidence.normalize_card(g.board[number - 1]).id
		var node_id: String = "e:" + card_id
		var card: Dictionary = editor._report(card_id)
		check(card.get("duty_only", false), "%s: it's read as an account, not a reading" % role)
		var lay: Dictionary = editor.canvas.CardLayout.evidence_layout(editor.canvas, node_id)
		check(lay.els.is_empty() and not lay.text.is_empty() and n.name in " ".join(PackedStringArray(lay.text)), "%s: the card says only where they were: %s" % [role, " ".join(PackedStringArray(lay.text))])
		var body: String = "\n".join(PackedStringArray(editor.canvas.body(node_id)))
		check(not ("Slot" in body), "%s: and lists nobody to name" % role)
		editor._open_answer(node_id)
		var asked: String = _labels(editor.case_box)
		check(not ("Who were" in asked) and not ("Why were they out" in asked) and "No additional answer is required" in asked or role == "sexton", "%s: opened, it asks nothing: %s" % [role, asked.replace("\n", " / ")])
		# Clicks on the old card left an empty answer in the case (card 90's was filed with one).
		var board = Canvas.new(Live.view(g))
		var root_id: String = board.selected
		board.nodes[root_id].conclusion = {"type": "good", "target": n.id, "at": board.view.alignment_epoch}
		board.connect_cards(node_id, root_id)
		var plain: Dictionary = Live.test_juror(g, board.compile(root_id))
		board.nodes[node_id].answers[card_id] = {"positive": [], "slots": []}
		var emptied: Dictionary = Live.test_juror(g, board.compile(root_id))
		check(plain.get("ready", false) and JSON.stringify(plain) == JSON.stringify(emptied), "%s: an empty answer left on it changes nothing in how the case is judged (%s)" % [role, plain.get("category", plain.get("issues", ""))])
		editor.queue_free()
		await process_frame
	print("Duty account card: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
