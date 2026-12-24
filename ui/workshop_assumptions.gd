## The assumption cards (Michael, Dec 23): what the town already weighs about the people in a case, shown
## on the canvas beside the card that brought it in. The game adds and removes them (workshop/case_assumptions.gd);
## the player can only put one away to a tab or open it again. They aren't cards of the case: nothing here
## changes what is filed or how it's judged. Drawn by the canvas (ui/workshop_canvas_view.gd), taken as `m`.
extends RefCounted

const Assumptions = preload("res://workshop/case_assumptions.gd")
const Solver = preload("res://workshop/solver.gd")
const C = preload("res://sim/content.gd")
const TermDefs = preload("res://ui/term_defs.gd")
const CanvasSkin = preload("res://ui/theme.gd")

const W := 262.0
const GAP := 16.0        # between an open card and the card it belongs to
const TAB := Vector2(35, 66)
const PAPER := Color("c9d0d6")
const HEAD := Color("8696a5")
const EDGE := Color("e9eef2")
const INK := Color("1f2830")
const SOFT := Color("3f4c58")
const PILL := Color("5b6a78")

const TITLES := {"demon_kill": "Killed by the Demon", "demon_came": "Saved by your ward", "proven_innocent": "Proven innocent", "public_claim": "Claimed in public"}
const TAG := "Assumed"


## Every case on the canvas's assumptions, each once: two cases can lean on the same death.
static func gather(board) -> Array:
	var found: Dictionary = {}
	for id in board.nodes:
		if board.nodes[id].kind != "premise":
			continue
		for a in Assumptions.of_case(board, id):
			if not found.has(a.id):
				found[a.id] = a
				continue
			for other in [a.node] + a.also:
				if other != found[a.id].node and other not in found[a.id].also:
					found[a.id].also.append(other)
	return found.values()


## What one says: {"title", "says", "why"} (Michael's wording, Dec 23).
static func words(model, a: Dictionary) -> Dictionary:
	var who: String = Solver.person_name(model.view, a.person)
	var says: String = ""
	match a.kind:
		"demon_kill":
			says = "%s was killed%s. The Demon rarely kills its own, so the town assumes %s was good." % [who, _on_night(a.day), who]
		"demon_came":
			says = "The Demon came for %s%s, but your ward held. The Demon rarely attacks its own, so the town assumes %s is good." % [who, _on_night(a.day), who]
		"proven_innocent":
			says = "%s has been proven innocent, so the town knows %s is good." % [who, who]
		"public_claim":
			says = "%s told the town they're the %s. It may be a lie, but the town weighs this case with that claim in mind." % [who, C.role_name(a.role)]
	return {"title": TITLES[a.kind], "says": says, "why": why(model, a, who)}


static func _on_night(night: int) -> String:
	return " on " + C.ordinal_night(night) if night > 0 else ""


## Why it's here: which card brought it in.
static func why(model, a: Dictionary, who: String) -> String:
	var card: Dictionary = {}
	for c in (Assumptions._cards(model, a.node) if model.nodes.has(a.node) else []):
		if str(c.get("kind", "")) == a.card_kind and a.person in Assumptions._people(c, [a.person]) and Assumptions._via(c, a.person) == a.via:
			card = c
			break
	var thing: String = {"report": "reading", "sighting": "sighting"}.get(a.card_kind, "")
	if a.via == "premise":
		return "Added because this case is about %s." % who
	if a.via == "passed_on":
		return "Added because %s passed on a %s this case uses." % [who, thing if thing != "" else "reading"]
	if a.via == "teller":
		return "Added because this case uses %s's %s." % [who, thing] if thing != "" else "Added because this case uses what %s said." % who   # the second approved by Michael, Dec 23
	if a.card_kind == "whereabouts":
		return "Added because this case asks who was about when %s was killed." % who
	if a.card_kind == "trace":
		return "Added because this case uses a trace left when %s was killed." % who
	if str(card.get("context_kind", "")) in ["vote", "nomination_struck"]:
		return "Added because this case uses a vote that involved %s." % who
	if thing != "":
		var teller: String = str(card.get("source", ""))
		return "Added because %s %s names %s." % ["your" if teller == "player" else Solver.person_name(model.view, teller) + "'s", thing, who]
	return "Added because a card in this case names %s." % who   # approved by Michael, Dec 23


## Where each one goes, given the case cards' places: [{"a", "words", "rect", "open", "host"}] in the same units.
## They stack down the left side of their card, tabs from below its header, so as not to hide the time on the
## header of a card beside it. One the player hasn't touched is open only where it covers no card.
static func seats(m, cards: Dictionary) -> Array:
	var out: Array = []
	var down: Dictionary = {}    # host -> {"open": y, "tab": y}
	var taken: Array = []        # open ones already placed
	for a in m.assumed:
		var host: String = ""
		for brought in [a.node] + a.also:
			# In a draft from before contradictions were links, a merged card shows only as its contradiction
			# (Codex on #1364).
			var id: String = str(m.model.nodes.get(brought, {}).get("merged", brought))
			if cards.has(id):
				host = id
				break
		if host == "":
			continue
		var said: Dictionary = words(m.model, a)
		var at: Dictionary = down.get(host, {"open": 0.0, "tab": 48.0})
		var top: Vector2 = cards[host].position
		var full := Rect2(top + Vector2(-W - GAP - TAB.x, at.open), Vector2(W, height(m, said)))
		var open: bool = m.put_away.get(a.id, null) == false
		if not m.put_away.has(a.id):
			open = not cards.values().any(func(r): return r.intersects(full)) and not taken.any(func(r): return r.intersects(full))
		var rect := full
		if open:
			at.open += full.size.y + 10.0
			taken.append(full)
		else:
			rect = Rect2(top + Vector2(1.0 - TAB.x, at.tab), TAB)
			at.tab += TAB.y + 6.0
		down[host] = at
		out.append({"a": a, "words": said, "rect": rect, "open": open, "host": host})
	return out


static func height(m, said: Dictionary) -> float:
	return 100.0 + (m._lines(said.says, W - 28.0, 14).size() + m._lines(said.why, W - 28.0, 14).size()) * 19.0


static func _button(rect: Rect2, zoom: float) -> Rect2:
	return Rect2(rect.position + Vector2(W - 30.0, 9.0) * zoom, Vector2(22, 22) * zoom)


## Draws them all over the cards, and keeps where each is for the clicks: m.assumed_at, the topmost last.
static func draw(m) -> void:
	m.assumed_at = []
	if m.assumed.is_empty():
		return
	var cards: Dictionary = {}
	for id in m.hit:
		cards[id] = Rect2((m.hit[id].position - m.pan) / m.zoom, m.hit[id].size / m.zoom)
	for seat in seats(m, cards):
		var r: Rect2 = m._screen(seat.rect)
		if seat.open:
			_draw_open(m, seat, r)
		else:
			_draw_tab(m, seat, r)
		m.assumed_at.append({"id": seat.a.id, "rect": r, "open": seat.open, "button": _button(r, m.zoom) if seat.open else r})


static func _draw_open(m, seat: Dictionary, r: Rect2) -> void:
	var z: float = m.zoom
	# To its card, or up to it from a card stacked below the card's end.
	var host: Rect2 = m.hit[seat.host]
	var from := Vector2(r.end.x, r.position.y + 20 * z)
	var bend: float = r.end.x + GAP * 0.5 * z
	var to_y: float = minf(from.y, host.end.y - 14 * z)
	m.draw_polyline(PackedVector2Array([from, Vector2(bend, from.y), Vector2(bend, to_y), Vector2(host.position.x, to_y)]), EDGE, 3.0 * z)
	m.draw_style_box(CanvasSkin.flat(PAPER, PAPER, 0, 6, 0), r)
	m.draw_rect(Rect2(r.position, Vector2(r.size.x, 40 * z)), HEAD)
	_dashes(m, r)
	m._draw_face(seat.a.person, r.position + Vector2(24, 20) * z, 14 * z)
	m.draw_string(m.font, r.position + Vector2(46, 26) * z, seat.words.title, HORIZONTAL_ALIGNMENT_LEFT, -1, m._fs(16), INK)
	var minus: Rect2 = _button(r, z)
	m.draw_style_box(CanvasSkin.flat(Color("dfe5ea"), PILL, 1, 4, 0), minus)
	m.draw_line(minus.position + Vector2(6, 11) * z, minus.position + Vector2(16, 11) * z, INK, 2.0 * z)
	m.tips.append({"rect": r, "text": ""})   # nothing to add to what it says, nor the tooltip of a card it covers
	m.tips.append({"rect": minus, "text": TermDefs.TIPS.assumed_away})
	m.draw_style_box(CanvasSkin.flat(PILL, PILL, 0, 8, 0), Rect2(r.position + Vector2(12, 50) * z, Vector2(76, 20) * z))
	m.draw_string(m.font, r.position + Vector2(21, 65) * z, TAG, HORIZONTAL_ALIGNMENT_LEFT, -1, m._fs(13), Color("f2f5f7"))
	var y: float = 90.0
	for line in m._lines(seat.words.says, W - 28.0, 14):
		m.draw_string(m.font, r.position + Vector2(14, y) * z, line, HORIZONTAL_ALIGNMENT_LEFT, -1, m._fs(14), INK)
		y += 19.0
	m.draw_line(r.position + Vector2(14, y - 9) * z, r.position + Vector2(W - 14, y - 9) * z, Color(PILL, 0.6), 1.0)
	y += 9.0
	for line in m._lines(seat.words.why, W - 28.0, 14):
		m.draw_string(m.font, r.position + Vector2(14, y) * z, line, HORIZONTAL_ALIGNMENT_LEFT, -1, m._fs(14), SOFT)
		y += 19.0


static func _draw_tab(m, seat: Dictionary, r: Rect2) -> void:
	var z: float = m.zoom
	m.draw_style_box(CanvasSkin.flat(PAPER, PAPER, 0, 6, 0), r)
	_dashes(m, r)
	m._draw_face(seat.a.person, r.position + Vector2(17, 20) * z, 12 * z)
	m.draw_colored_polygon(PackedVector2Array([r.position + Vector2(22, 42) * z, r.position + Vector2(22, 56) * z, r.position + Vector2(12, 49) * z]), INK)
	m.tips.append({"rect": r, "text": "%s: %s\n%s\n%s" % [TAG, seat.words.title, seat.words.says, seat.words.why]})


static func _dashes(m, r: Rect2) -> void:
	for side in [[r.position, Vector2(r.end.x, r.position.y)], [Vector2(r.position.x, r.end.y), r.end], [r.position, Vector2(r.position.x, r.end.y)], [Vector2(r.end.x, r.position.y), r.end]]:
		m.draw_dashed_line(side[0], side[1], EDGE, 2.0, 7.0)


## A press on one: opens it or puts it away, or on its body does nothing. False when none is there.
static func press(m, at: Vector2) -> bool:
	for i in range(m.assumed_at.size() - 1, -1, -1):
		var seat: Dictionary = m.assumed_at[i]
		if not seat.rect.has_point(at):
			continue
		if seat.button.has_point(at):
			m.put_away[seat.id] = seat.open
			m.layout_changed.emit()
			m.queue_redraw()
		return true
	return false
