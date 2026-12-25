## The badge behind a stored case's lift (Michael, Dec 16: lift by badge, nominations graded,
## no lift for an ungraded citation; Connections.lift_shares). A player's presentation is
## graded by the Test juror on its workshop case, the badge the player saw; an NPC nomination by
## the same juror on the nominator's claim about its target, from its cited cards on the case
## board. "" when the juror can't weigh it (no lift). A meeting accusation or a relay isn't graded.
extends RefCounted

const WorkshopCanvas = preload("res://game/workshop_canvas.gd")
const CanvasModel = preload("res://workshop/canvas_model.gd")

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
	# A grade made before every cited card reached the board (a nomination that discloses a private
	# reading is graded by the listeners' refresh before GameMeeting puts its facts on the board) is
	# kept only while the board is unchanged; once more cards arrive it's graded again (Codex on
	# #1059).
	var hit: Dictionary = _cache.get(k, {})
	if not hit.is_empty() and (bool(hit.complete) or int(hit.board) == g.board.size()):
		return str(hit.cat)
	var grade := grade_nomination(g, e)
	_cache[k] = grade
	return grade.cat


## Detached ballot comparisons grade their surviving cards without populating
## the live badge cache (Lantern on #1086).
static func grade_nomination(g, e: Dictionary) -> Dictionary:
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
