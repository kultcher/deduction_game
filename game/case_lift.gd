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
	if _cache.has(k):
		return _cache[k]
	var cat: String = ""
	var target: String = str(e.get("target", ""))
	if target != "" and not e.get("cards", []).is_empty():
		var view: Dictionary = WorkshopCanvas.view(g)
		var model = CanvasModel.new(view)
		var root: String = model.selected
		model.nodes[root].conclusion = {"type": str(e.get("type", "evil")), "target": target, "at": view.alignment_epoch}
		var linked: bool = false
		for cid in e.get("cards", []):
			var node: String = "e:" + str(cid)
			if model.nodes.has(node) and not model.nodes[node].has("merged"):
				model.connect_cards(node, root)
				linked = true
		if linked:
			var value: Dictionary = model.compile(root)
			if not value.get("cards", []).is_empty():
				var r: Dictionary = WorkshopCanvas.test_juror(g, value)
				cat = str(r.get("category", "")) if r.get("ready", false) else ""
	_cache[k] = cat
	return cat
