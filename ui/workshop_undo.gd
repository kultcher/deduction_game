## The Workshop's one step of undo: it puts back what the last removal (or Clear Workshop) took away and
## keeps everything done since (Michael, Dec 22; Bailiff on #1280). It used to swap the whole canvas
## back, so a case built after a clear was lost. `before` and `after` are CanvasModel.export_data on
## either side of the removal: only what differs between them is undone.
extends RefCounted

const GAP = 60.0

static func restore(board, before: Dictionary, after: Dictionary) -> void:
	var back: Array = []
	var stands: Dictionary = {}   # a removed card -> the newer one that has its place
	for id in before.nodes:
		if not after.nodes.has(id):
			var newer: String = _newer(board, before.nodes[id], after)
			if newer == "":
				back.append(id)
			else:
				stands[id] = newer
		elif before.nodes[id] != after.nodes[id] and board.nodes.has(id) and board.nodes[id] == after.nodes[id]:
			board.nodes[id] = before.nodes[id].duplicate(true)   # the removal altered it, and nothing has since
	# The blank premise the removal left in place of the last one, if it's still blank.
	for id in after.nodes:
		if not before.nodes.has(id) and _blank(board, id):
			board.nodes.erase(id)
	var kept: Array = board.nodes.keys()
	for id in back:
		board.nodes[id] = before.nodes[id].duplicate(true)
	var bridges: Array = after.links.filter(func(e): return not before.links.has(e) and board.links.has(e))
	for link in bridges:
		board.links.erase(link)   # a string the removal tied in place of the ones it cut
	for link in before.links:
		if not after.links.has(link):
			var tied: Dictionary = link.duplicate(true)
			tied.from = stands.get(link.from, link.from)
			tied.to = stands.get(link.to, link.to)
			# A reading challenged since supports the old premise through that challenge too.
			var mark: String = _challenge(board.nodes, tied.from)
			if mark not in ["", tied.to] and tied.kind != "contradicts" and _challenge(before.nodes, link.from) == "":
				tied.from = mark
			_tie(board, tied)
			if tied.from == mark and not board._reaches(mark, tied.to):
				tied.from = stands.get(link.from, link.from)
				_tie(board, tied)
	for link in bridges:
		# A contradiction's stand-in goes once the original is back: one dispute, one string (stand-in review of #1538).
		if link.kind == "contradicts" and board.links.any(func(e): return e.kind == "contradicts" and e.dispute == link.dispute):
			continue
		if board.nodes.has(link.from) and not board._reaches(link.from, link.to):
			_tie(board, link.duplicate(true))   # what it stood in for couldn't come back
	_mend(board, back, before)
	if not board.nodes.has(board.selected) or not back.is_empty():
		board.selected = before.selected if board.nodes.has(before.selected) else board.nodes.keys()[0]
	board.serial = maxi(int(board.serial), int(before.serial))
	board.version = maxi(int(board.version), int(before.version)) + 1
	_set_beside(board, back, kept, after)
	board.migrate_retired_premises()

## The card on the canvas now that has the place of removed card `node`, or "": the same card added
## again, or another of a kind there's only one of (a reading's challenge, a person's profile card,
## a circumstantial card for the same two people). The newer one stands (Codex on #1295).
static func _newer(board, node: Dictionary, after: Dictionary) -> String:
	if board.nodes.has(node.id):
		return node.id
	for id in board.nodes:
		var n: Dictionary = board.nodes[id]
		if n.kind != node.kind or n.has("merged"):
			continue
		if (n.kind == "modifier" and n.card == node.card) or (n.kind == "profile_info" and n.get("person", "") == node.get("person", "")) \
				or (n.kind == "circumstantial" and n.get("person", "") != "" and n.get("person", "") == node.get("person", "") and n.get("toward", "") == node.get("toward", "")):
			return id
	# The reading itself was added again, and left unchallenged.
	if node.kind == "modifier" and board.nodes.has("e:" + node.card) and not after.nodes.has("e:" + node.card):
		return "e:" + node.card
	return ""

## The challenge on reading `id` among `nodes`, or "".
static func _challenge(nodes: Dictionary, id: String) -> String:
	for key in nodes:
		if nodes[key].kind == "modifier" and "e:" + nodes[key].card == id:
			return key
	return ""

static func _tie(board, link: Dictionary) -> void:
	if link.from == link.to or not board.nodes.has(link.from) or not board.nodes.has(link.to) \
			or board.nodes[link.from].has("merged") or board.nodes[link.to].has("merged"):
		return
	# A contradiction isn't support, so it can't make a circle (CanvasModel.connect_cards; Codex on #1295).
	var disputes: bool = link.kind == "contradicts"
	if board.links.any(func(e): return e.from == link.from and e.to == link.to and (e.kind == "contradicts") == disputes):
		return
	if disputes or not board._reaches(link.to, link.from):
		board.links.append(link)

## Two rules of the canvas that restoring card by card can break.
static func _mend(board, back: Array, before: Dictionary) -> void:
	# A merged pair (drafts from before) comes back whole, or as its two cards.
	for id in board.nodes.keys():
		if board.nodes[id].kind == "contradiction":
			var there: Array = board.nodes[id].children.filter(func(c): return board.nodes.has(c))
			if there.size() < board.nodes[id].children.size():
				_drop(board, id)
			elif there.any(func(c): return board.nodes[c].get("merged", "") != id):
				board.unmerge(id)
			else:
				board.nodes[id].prior_links = board.nodes[id].prior_links.filter(func(e): return board.nodes.has(e.from) and board.nodes.has(e.to))
	for n in board.nodes.values():
		if n.has("merged") and not board.nodes.has(n.merged):
			n.erase("merged")
	# A reading whose challenge comes back supports whatever it's been linked to since through that
	# challenge, as add_modifier ties it. Every other string stays as the player left it.
	for id in back:
		if not board.nodes.has(id) or board.nodes[id].kind != "modifier":
			continue
		var reading: String = "e:" + board.nodes[id].card
		if not board.nodes.has(reading):
			_drop(board, id)
			continue
		var since: Array = board.links.filter(func(e): return e.from == reading and e.to != id and e.kind != "contradicts" and not before.links.has(e))
		for link in since:
			board.links.erase(link)
			var through: Dictionary = link.duplicate(true)
			through.from = id
			_tie(board, through)
			if not board._reaches(id, link.to):
				board.links.append(link)   # that way would be a circle, so it stays as the player tied it

static func _drop(board, id: String) -> void:
	board.nodes.erase(id)
	board.links = board.links.filter(func(e): return e.from != id and e.to != id)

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
