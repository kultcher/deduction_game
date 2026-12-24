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
const ScriptDef = preload("res://sim/script_def.gd")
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
	if role == "wakeman":   # experimental, so it needs a script with it
		return FixtureSeeds.search_deal(func(g): return _told(g, role, [0]), 10, FixtureSeeds.SEEDS_FROM, FixtureSeeds.SEEDS_COUNT, func():
			var s = ScriptDef.default_script()
			s.town = s.town.map(func(r): return "wakeman" if r == "nightwatch" else r)
			s.forced = ["wakeman"]
			return s)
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

## Beside their own claim of the gift, the account of its work doesn't make them evil: a Wakeman's was read as a Night
## Watch's, two gifts for one person, and went from 48% to certain (stand-in review of #1408).
func _convicts(g, n, role: String, number: int) -> void:
	var claim: int = GameBoard.add_card(g, {"kind": "claim", "role": role, "source": n.id, "subject": [n.id], "day": 1, "phase": 1, "text": "%s claims the %s." % [n.name, role]})
	var ids: Array = [claim, number].map(func(k): return "e:" + str(Live.Evidence.normalize_card(g.board[k - 1]).id))
	var chance := func(cards: Array) -> float:
		var board = Canvas.new(Live.view(g))
		var top: String = board.selected
		board.nodes[top].conclusion = {"type": "evil", "target": n.id, "at": board.view.alignment_epoch}
		for id in cards:
			board.connect_cards(id, top)
		var r: Dictionary = Live.test_juror(g, board.compile(top))
		return float(r.listener.chance) if r.get("ready", false) else -1.0
	var alone: float = chance.call([ids[0]])
	var both: float = chance.call(ids)
	check(alone > 0.0 and both > 0.0 and both < alone + 0.1, "%s: claiming the gift and telling of its round doesn't convict them (%.2f, then %.2f)" % [role, alone, both])


func _run() -> void:
	for role in ["lamplighter", "nightwatch", "wakeman", "medium", "sexton"]:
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
		check(str(card.get("role", "")) == role, "%s: of their own gift's work (%s)" % [role, card.get("role", "")])
		var lay: Dictionary = editor.canvas.CardLayout.evidence_layout(editor.canvas, node_id)
		check(lay.els.is_empty() and not lay.text.is_empty() and n.name in " ".join(PackedStringArray(lay.text)), "%s: the card says only where they were: %s" % [role, " ".join(PackedStringArray(lay.text))])
		var body: String = "\n".join(PackedStringArray(editor.canvas.body(node_id)))
		check(not ("Slot" in body), "%s: and lists nobody to name" % role)
		# Clicks on the old card left an empty answer in the case (card 90's was filed with one).
		var board = Canvas.new(Live.view(g))
		var root_id: String = board.selected
		board.nodes[root_id].conclusion = {"type": "good", "target": n.id, "at": board.view.alignment_epoch}
		board.connect_cards(node_id, root_id)
		var plain: Dictionary = Live.test_juror(g, board.compile(root_id))
		board.nodes[node_id].answers[card_id] = {"positive": [], "slots": []}
		var emptied: Dictionary = Live.test_juror(g, board.compile(root_id))
		check(plain.get("ready", false) and JSON.stringify(plain) == JSON.stringify(emptied), "%s: an empty answer left on it changes nothing in how the case is judged (%s)" % [role, plain.get("category", plain.get("issues", ""))])
		_convicts(g, n, role, number)
		editor.queue_free()
		await process_frame
	print("Duty account card: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
