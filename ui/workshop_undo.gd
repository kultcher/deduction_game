## The Workshop's one step of undo: it puts back what the last removal (or Clear Workshop) took away and
## keeps everything done since (Michael, Dec 22; Bailiff on #1280). It used to swap the whole canvas
## back, so a case built after a clear was lost. `before` and `after` are CanvasModel.export_data on
## either side of the removal: only what differs between them is undone.
extends RefCounted

const GAP = 60.0

static func restore(board, before: Dictionary, after: Dictionary) -> void:
	var back: Array = []
	for id in before.nodes:
		if not after.nodes.has(id):
			if not board.nodes.has(id):   # added again since: the newer one stands
				back.append(id)
		elif before.nodes[id] != after.nodes[id] and board.nodes.has(id) and board.nodes[id] == after.nodes[id]:
			board.nodes[id] = before.nodes[id].duplicate(true)   # the removal altered it, and nothing has since
	# The blank premise the removal left in place of the last one, if it's still blank.
	for id in after.nodes:
		if not before.nodes.has(id) and _blank(board, id):
			board.nodes.erase(id)
	var kept: Array = board.nodes.keys()
	for id in back:
		board.nodes[id] = before.nodes[id].duplicate(true)
	for link in after.links:
		if not before.links.has(link):
			board.links.erase(link)   # a string the removal tied in place of the ones it cut
	for link in before.links:
		if after.links.has(link) or not board.nodes.has(link.from) or not board.nodes.has(link.to):
			continue
		if not board.links.any(func(e): return e.from == link.from and e.to == link.to) and not board._reaches(link.to, link.from):
			board.links.append(link.duplicate(true))
	if not board.nodes.has(board.selected) or not back.is_empty():
		board.selected = before.selected if board.nodes.has(before.selected) else board.nodes.keys()[0]
	board.serial = maxi(int(board.serial), int(before.serial))
	board.version = maxi(int(board.version), int(before.version)) + 1
	_set_beside(board, back, kept, after)
	board.migrate_retired_premises()

static func _blank(board, id: String) -> bool:
	if not board.nodes.has(id):
		return false
	var n: Dictionary = board.nodes[id]
	var picked: bool = n.get("pick", {}).values().any(func(v): return str(v) != "")
	return n.kind == "premise" and n.get("draft", false) and not picked and n.get("conclusion", {}).is_empty() \
		and not board.links.any(func(e): return e.from == id or e.to == id)

## A whole case brought back onto one built since goes to its right, so neither covers the other. A
## card removed from a case that's still there goes back where it was.
static func _set_beside(board, back: Array, kept: Array, after: Dictionary) -> void:
	var since: Array = kept.filter(func(id): return not after.nodes.has(id) or not after.nodes[id].get("draft", false) or board.nodes[id] != after.nodes[id])
	if back.is_empty() or since.is_empty() or after.nodes.keys().any(func(id): return not after.nodes[id].get("draft", false)):
		return
	var right: float = -INF
	for id in since:
		right = maxf(right, float(board.nodes[id].at[0]) + 300.0)   # a card's width (WorkshopCanvasView.WIDTH)
	var left: float = INF
	for id in back:
		left = minf(left, float(board.nodes[id].at[0]))
	for id in back:
		board.nodes[id].at = [float(board.nodes[id].at[0]) + maxf(0.0, right + GAP - left), board.nodes[id].at[1]]
