## Switching which side of a Medium's relay a challenge is about (Seneschal, Dec 22; found from
## Herald's question on #1253). An honest-mistake call on the dead person's reading ("Mistaken", or
## "Delusional all along") stays an honest-mistake call when the player moves it to the Medium's
## passing-on: it never becomes an accusation of lying, and "Delusional all along" isn't kept, since
## the passing-on doesn't offer it. Where nothing in the script could have fooled the passing-on, the
## choice is left empty for the player to make.
## The deals are real: a passive game whose player holds a reading a Medium passed on, found by setup
## alone (the relay card on the board; each search starts at a seed that fitted on Dec 22, for speed,
## and goes on from there if play has moved). The clicks go through the Workshop's own handlers.
extends SceneTree
const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Editor = preload("res://ui/live_case_workshop.gd")
const Fields = preload("res://ui/live_workshop_fields.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Canvas = preload("res://workshop/canvas_model.gd")
const RC = preload("res://workshop/reading_challenges.gd")
const DAY = 3
const DEAD_SIDE = 211  # the menu's "The dead person lied or was misled" (ui/case_workshop_canvas.gd)

var checks: int = 0
var fails: int = 0

class StubSession:
	func validate_case(_choices) -> String:
		return ""

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		print("FAIL: ", message)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	await _with_delusion()
	await _nothing_to_blame()
	print("Relay side switch: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

static func _script():
	var sc = ScriptDef.default_script()
	sc.forced = ["medium"]
	return sc

## No Poisoner, Delusional or Ill-Omened on the script: a Marked soul can still have fooled the dead
## person's gift, but nothing could have fooled the Medium's passing-on.
static func _marked_only():
	var sc = _script()
	sc.minions.erase("poisoner")
	sc.secrets = sc.secrets.filter(func(s): return s not in ["delusional", "ill_omened"])
	return sc

## The first relayed reading on the player's board that can be called Mistaken, or {}.
static func _relay(g) -> Dictionary:
	var view: Dictionary = Live.view(g)
	for c in view.get("cards", []):
		if str(c.get("kind", "")) == "report" and c.has("relay_source") and not c.get("testimony_only", false) and RC.honest_allowed(view, c, "original"):
			return {"card": str(c.id)}
	return {}

## The Workshop open on the deal, with the relay's reading challenged on the dead person's side.
func _open(found: Dictionary):
	var editor = Editor.new()
	editor.g = found.g
	root.add_child(editor)
	await process_frame
	for i in range(found.g.board.size()):
		if Live.Evidence.normalize_card(found.g.board[i]).id == found.card:
			editor.add_evidence(i + 1)
	editor.context_id = "e:" + found.card
	editor._context_action(DEAD_SIDE)
	return editor

func _challenge(editor, card: String) -> Dictionary:
	for node in editor.board.nodes.values():
		if node.get("kind", "") == "modifier" and node.card == card:
			return node
	return {}

func _with_delusion() -> void:
	var found: Dictionary = Seeds.search(DAY, _relay, 7, 100014, 60, _script)
	check(not found.is_empty(), "found a deal whose player holds a Medium's relayed reading")
	if found.is_empty():
		return
	print("  seed %d, relay %s" % [found.seed, found.card])
	# A relayed reading rests on the Medium as well as the dead soul whose reading it was (Michael, Dec 23).
	var Assumes = preload("res://workshop/case_assumptions.gd")
	var view: Dictionary = Live.view(found.g)
	var passed: Dictionary = view.cards.filter(func(c): return str(c.id) == found.card)[0]
	var rests_on: Array = Assumes._people(passed, view.people.map(func(p): return str(p.id)))
	check(passed.source in rests_on and passed.relay_source in rests_on, "it rests on the dead soul and the Medium (%s)" % [rests_on])
	check(Assumes._via(passed, passed.relay_source) == "passed_on" and Assumes._via(passed, passed.source) == "teller", "and knows which of them passed it on")
	check(Assumes._leans_on_gift(passed, passed.relay_source), "it leans on the Medium's claimed gift")
	for start in ["mistaken", "delusional", "lying"]:
		var editor = await _open(found)
		var node: Dictionary = _challenge(editor, found.card)
		check(not node.is_empty() and node.attribution == "original" and RC.canonical(node.mode) == RC.HONEST, "the dead person's side starts as an honest mistake")
		if node.is_empty():
			return
		if start != "mistaken":
			Fields.set_evidence_field(editor, node.id, "mode:" + start)
			check(node.mode == start, "the dead person's side can be called %s" % start)
		Fields.set_evidence_field(editor, node.id, "side:transmission")
		check(node.attribution == "transmission", "the challenge moves to the Medium's side")
		var want: String = "lying" if start == "lying" else RC.HONEST
		check(node.mode == want, "%s, moved to the Medium, is %s (got %s)" % [start, want, node.mode])
		editor.queue_free()
		await process_frame

func _nothing_to_blame() -> void:
	var found: Dictionary = Seeds.search(DAY, _relay, 7, 100009, 60, _marked_only)
	check(not found.is_empty(), "found such a deal on a script where nothing fools the passing-on")
	if found.is_empty():
		return
	print("  seed %d, relay %s (nothing to blame)" % [found.seed, found.card])
	var editor = await _open(found)
	var node: Dictionary = _challenge(editor, found.card)
	check(not node.is_empty(), "the reading can be called mistaken on the dead person's side")
	if node.is_empty():
		return
	Fields.set_evidence_field(editor, node.id, "side:transmission")
	check(node.mode == "", "moved to the Medium, the choice is left empty (got %s)" % node.mode)
	# The gold outline (Michael, Dec 23): a choice that blocks the case is needed until it's made.
	var Needs = preload("res://workshop/case_assumptions.gd")
	check(Needs.needed_fields(editor.board, node.id) == ["mode:lying"], "the card asks for the choice still open to it (%s)" % [Needs.needed_fields(editor.board, node.id)])
	# An empty choice says nothing to the judge, and draws.
	check("The Medium lied or their gift failed" in editor.board.title(node.id), "the card still names its side: " + editor.board.title(node.id))
	editor._open_answer(node.id)
	await process_frame
	var premise: String = editor.case_root
	Fields.set_premise_field(editor, premise, "type", "evil")
	Fields.set_premise_field(editor, premise, "person", editor.board._default_target())
	var linked: String = editor.board.connect_cards(node.id, premise)
	check(linked == "", "the challenge links into a premise: " + linked)
	# Filed, the reading would count as if the player trusted it (Claude review of #1256, Dec 22).
	var empty: Dictionary = Live.status(found.g, editor.board.compile(premise))
	check(not empty.ready and empty.blocked and Live.UNCHOSEN_CHALLENGE in empty.issues, "a case with an empty choice isn't ready, and says why: %s" % [empty.issues])
	var cards: int = found.g.board.size()
	editor.board.selected = premise
	check(editor._file() == -1 and found.g.board.size() == cards and editor.status.text.contains(Live.UNCHOSEN_CHALLENGE), "and it can't be filed: " + editor.status.text)
	# Undo and reopening the Workshop, as the player does them.
	editor.context_id = node.id
	editor._context_action(204)
	check(_challenge(editor, found.card).is_empty(), "the challenge can be removed")
	editor._undo_remove()
	node = _challenge(editor, found.card)
	check(not node.is_empty() and node.mode == "" and node.attribution == "transmission", "undo brings it back, still empty")
	var second = Editor.new()
	second.g = found.g
	root.add_child(second)
	await process_frame
	var there: Dictionary = _challenge(second, found.card)
	check(not there.is_empty() and there.mode == "" and there.attribution == "transmission", "and the Workshop reopens with it")
	second.queue_free()
	# Back on the dead person's side, the player's own call returns.
	Fields.set_evidence_field(editor, node.id, "side:original")
	check(node.attribution == "original" and RC.canonical(node.mode) == RC.HONEST, "switched back, it's Mistaken again (got %s)" % node.mode)
	Fields.set_evidence_field(editor, node.id, "side:transmission")
	check(node.mode == "", "and empty on the Medium's side again")
	var again = Canvas.new(editor.board.view)
	var why: String = again.restore(editor.board.export_data(), StubSession.new())
	check(why == "" and again.nodes.has(node.id) and again.nodes[node.id].mode == "", "a canvas with an empty choice loads (%s)" % why)
	Fields.set_evidence_field(editor, node.id, "mode:lying")
	check(Needs.needed_fields(editor.board, node.id).is_empty(), "once it's made, nothing more is needed")
	check(node.mode == "lying" and editor.board.compile(premise).get("reading_challenges", {}).has(found.card), "and the player can then choose, which is put to the judge")
	var full: Dictionary = Live.status(found.g, editor.board.compile(premise))
	check(not full.blocked and Live.UNCHOSEN_CHALLENGE not in full.issues, "and the case can be filed: %s" % [full.issues])
	editor.queue_free()
	await process_frame
