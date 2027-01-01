## The badge behind a stored case's lift (Michael, Dec 16: lift by badge, nominations graded,
## no lift for an ungraded citation; Connections.lift_shares). A player's presentation is
## graded by the Test juror on its workshop case, the badge the player saw; an NPC nomination by
## the same juror on the nominator's claim about its target, from its cited cards on the case
## board: every card they cited, whether or not the player holds it (beyond_board). "" when the juror can't weigh it (no lift). A meeting accusation or a relay isn't graded.
extends RefCounted

const WorkshopCanvas = preload("res://game/workshop_canvas.gd")
const CanvasModel = preload("res://workshop/canvas_model.gd")
const GameBoard = preload("res://game/game_board.gd")
const Evidence = preload("res://workshop/live_evidence.gd")

## Graded badges, keyed by case and day: a case's badge is the same for every listener it
## reaches that day, and the juror is the costly part. A presentation's key holds its case's
## content, so a case edited and presented again the same day is graded afresh. Cleared at each
## new case (Game.new_case).
static var _cache: Dictionary = {}


static func clear_cache() -> void:
	_cache.clear()


static func presentation_cat(g, card: Dictionary) -> String:
	if not card.has("workshop_case"):
		return ""
	var k: String = "p:%s:%d:%d" % [str(card.get("n", 0)), int(g.w.day), hash(card.workshop_case)]
	if not _cache.has(k):
		var r: Dictionary = WorkshopCanvas.test_juror(g, card.workshop_case)
		_cache[k] = str(r.get("category", "")) if r.get("ready", false) else ""
	return _cache[k]


static func nomination_cat(g, e: Dictionary) -> String:
	var k: String = "n:%s:%d:%d" % [str(e.get("key", "")), int(e.get("day", -1)), hash(e.get("cards", []))]
	# A grade made without every cited card (one that neither the board nor the nominator's last look at things holds) is
	# kept only while the board is unchanged; once more cards arrive it's graded again (Codex on #1059).
	var hit: Dictionary = _cache.get(k, {})
	if not hit.is_empty() and (bool(hit.complete) or int(hit.board) == g.board.size()):
		return str(hit.cat)
	var grade := grade_nomination(g, e)
	_cache[k] = grade
	return grade.cat


## Detached ballot comparisons grade their surviving cards without populating
## the live badge cache (Lantern on #1086).
static func grade_nomination(g, e: Dictionary) -> Dictionary:
	# What the player knows never decides how people sway each other (Michael, Dec 31). Graded from the player's board, a nomination lost whatever it
	# cited that the player had never heard. Those cards are lent to the grade, and gone again when it's done.
	var lent: Array = beyond_board(g, e)
	var had: int = g.profile_receipts.size()
	for receipt in lent:
		g.profile_receipts.append({"kind": receipt.kind, "source": receipt.source, "subject": receipt.subjects.duplicate(), "data": receipt.content.get("data", {}),
			"n": -(GameBoard.PROFILE_RECEIPT_BASE + g.profile_receipts.size() + 1), "as_read": receipt})
	var grade: Dictionary = _grade(g, e)
	g.profile_receipts.resize(had)
	return grade


## The cited cards the player's board doesn't hold, as the nominator holds them: what they last thought things over with, and what they've been told.
static func beyond_board(g, e: Dictionary) -> Array:
	var on_board: Dictionary = {}
	for c in GameBoard.all_receipts(g):
		if not c.get("deleted", false) and not c.get("tavern_gossip", false) and c.get("workshop_usable", true):
			on_board[str(Evidence.normalize_card(c).id)] = true
	var wanted: Array = e.get("cards", []).filter(func(id): return not on_board.has(str(id)))
	var who = g.w.by_id.get(str(e.get("presenter", "")))
	if wanted.is_empty() or who == null:
		return []
	var mind = who.shadow if who.is_evil() and who.shadow != null else who
	var theirs: Dictionary = {}
	for entry in mind.ledger.values():
		var told: Dictionary = entry.get("meta", {}).get("workshop_card", {})
		if told.has("id"):
			theirs[str(told.id)] = told
	for key in [":good", ":cover"]:
		for receipt in g._workshop_plans.get(who.id + key, {}).get("input", {}).get("evidence", []):
			theirs[str(receipt.id)] = receipt
	return wanted.filter(func(id): return theirs.has(str(id))).map(func(id): return theirs[str(id)])


static func _grade(g, e: Dictionary) -> Dictionary:
	var cat: String = ""
	var complete: bool = false
	var target: String = str(e.get("target", ""))
	if target != "" and not e.get("cards", []).is_empty():
		var view: Dictionary = WorkshopCanvas.view(g)
		var model = CanvasModel.new(view)
		var root: String = model.selected
		model.nodes[root].conclusion = {"type": str(e.get("type", "evil")), "target": target, "at": view.alignment_epoch}
		var linked: int = 0
		for cid in e.get("cards", []):
			var node: String = "e:" + str(cid)
			if model.nodes.has(node) and not model.nodes[node].has("merged"):
				model.connect_cards(node, root)
				linked += 1
		complete = linked == e.get("cards", []).size()
		if linked > 0:
			var value: Dictionary = model.compile(root)
			if not value.get("cards", []).is_empty():
				var r: Dictionary = WorkshopCanvas.test_juror(g, value)
				cat = str(r.get("category", "")) if r.get("ready", false) else ""
	else:
		complete = true
	return {"cat": cat, "complete": complete, "board": g.board.size()}
