## The case board's layout as plain data: which cards sit in which row and time column of a
## view, how they stack, and what each one connects to. The board UI only draws this; tests
## check it headless.
##
##   layout(cards, view, ctx) -> {
##     view, rows_by,
##     cols:  [{key, day, phase, label}]          every time slot from night 0 to now
##     rows:  [{id, label, kind}]                 kind: person | place | town
##     items: [{card, row, col, mark, who}]       one per (card, row); mark: solid | hollow |
##                                                ability | trace | statement | process
##     cells: {"row|col": [item indexes]}         for stacking and counts
##     pinned: [card numbers]                     deductions pinned onto this view (card.pins[view] = world position)
##     presence: {"row|col": "visit"|"lookout"}  Places by place only: where the player spent
##                                                each phase, and kept each lookout
##     extras: {"row|col": n}                     Places by place only: people you saw were at a
##                                                block then but couldn't make out (sightings'
##                                                crowd_unseen; bookkeeping, not evidence)
##   }
##   ctx: {day, phase (current), people: [{id, name, alive}], blocks: [ids], rows_by,
##         selected_people: [ids], selected_blocks: [ids]}
##
## Connections (for strings drawn on hover) come from links(card).
extends RefCounted

const C = preload("res://sim/content.gd")
const CardModel = preload("res://game/card_model.gd")

static func columns(day: int, phase: int, meetings: Dictionary = {}) -> Array:
	var cols: Array = [{"key": "0:%d" % C.NIGHT, "day": 0, "phase": C.NIGHT, "label": "N0"}]
	for d in range(1, day + 1):
		for p in [C.MORNING, C.AFTERNOON, C.EVENING, C.NIGHT]:
			if d == day and p > phase:
				break
			var t = {"day": d, "phase": p}
			cols.append({"key": CardModel.time_key(t), "day": d, "phase": p, "label": CardModel.time_label(t)})
			if p == C.EVENING and meetings.has(d):
				var mt = {"day": d, "phase": CardModel.MEETING}
				cols.append({"key": CardModel.time_key(mt), "day": d, "phase": CardModel.MEETING, "label": CardModel.time_label(mt)})
	return cols

static func layout(cards: Array, view: String, ctx: Dictionary) -> Dictionary:
	var rows_by: String = ctx.get("rows_by", "place")
	if view != "places":
		rows_by = "person"
	# Statements has a Meeting column for each day whose meeting has begun (Michael, Dec 26).
	var meetings: Dictionary = {}
	if view == "statements":
		for d in range(1, int(ctx.get("day", 1))):
			meetings[d] = true
		if int(ctx.get("phase", C.MORNING)) == C.NIGHT:
			meetings[int(ctx.get("day", 1))] = true
		for card in cards:
			var mt: Dictionary = CardModel.board_time(card, card.get("when", CardModel.when(card, ctx.get("day", 1), ctx.get("phase", C.MORNING))))
			if int(mt["phase"]) == CardModel.MEETING:
				meetings[int(mt["day"])] = true
	var cols: Array = columns(ctx.get("day", 1), ctx.get("phase", C.MORNING), meetings)
	var col_keys = {}
	for c in cols:
		col_keys[c["key"]] = true
	var rows: Array = []
	if rows_by == "place":
		for b in ctx.get("blocks", []):
			rows.append({"id": b, "label": C.block_name(b), "kind": "place"})
	else:
		for p in ctx.get("people", []):
			rows.append({"id": p["id"], "label": p["name"] + ("" if p.get("alive", true) else " †"), "kind": "person"})
	# Stable partition: explicit filters promote headers without changing card membership.
	var selected: Array = ctx.get("selected_people", []) if rows_by == "person" else ctx.get("selected_blocks", [])
	if not selected.is_empty():
		var promoted: Array = rows.filter(func(row): return row.id in selected)
		promoted.append_array(rows.filter(func(row): return row.id not in selected))
		rows = promoted
	var hide_rows: bool = ctx.get("hide_unselected", false) and not selected.is_empty()
	if hide_rows:
		rows = rows.filter(func(row): return row.id in selected)
	var row_ids = {}
	for r in rows:
		row_ids[r["id"]] = true
	var items: Array = []
	var cells = {}
	var pinned: Array = []
	var need_town = false
	# What was filed during a nomination folds into its card (Michael, Dec 26): `nominations` is Game.nomination_cards, and
	# `nomination_open` says which are open. A nomination that isn't among the cards folds nothing.
	var here: Dictionary = {}
	for card0 in cards:
		here[int(card0["n"])] = card0
	var inside: Dictionary = {}      # nomination -> [cards folded into it]
	var folded: Dictionary = {}      # card -> its nomination
	if view == "statements":
		for nom in ctx.get("nominations", {}):
			# With the nominee's row hidden there's no card to fold into, so what was filed shows on its own (Codex on #1530).
			if not here.has(int(nom)) or not row_ids.has(str(here[int(nom)].get("nominee", ""))):
				continue
			for k in ctx["nominations"][nom]:
				if here.has(int(k)) and int(CardModel.board_time(here[int(k)], here[int(k)].get("when", CardModel.when(here[int(k)], 1, 0)))["phase"]) == CardModel.MEETING \
						and CardModel.shown_in(here[int(k)]) == "statements":
					inside[int(nom)] = inside.get(int(nom), []) + [int(k)]
					folded[int(k)] = int(nom)
	var is_open: Callable = ctx.get("nomination_open", func(_n, _inside): return false)
	var crowds: Dictionary = {}   # "block|col" -> {loc: {unseen, seen: {who: true}}}: the most any sighting there noted
	var firsthand: Dictionary = {}   # "block|col" -> {loc: {who: true}}: whom you placed there yourself
	for card in CardModel.with_late_beside(cards):
		var cv: String = CardModel.shown_in(card)
		if cv == "theory":
			if card.get("pins", {}).has(view):
				pinned.append(card["n"])
			continue
		var t: Dictionary = card.get("when", CardModel.when(card, ctx.get("day", 1), ctx.get("phase", C.MORNING)))
		if view == "places":
			# A card shows in Places if it puts someone (or something) somewhere, even if it
			# lives in another view (a Night Watch report): one card, two representations.
			var unseen: int = int(card.get("crowd_unseen", 0))
			for m in CardModel.place_markers(card):
				if rows_by == "place" and str(m.get("block", "")) != "" and str(m.get("who", "")) != "" and m["mark"] in ["solid", "convo"]:
					var ck0: String = "%s|%s" % [m["block"], CardModel.time_key(m["time"])]
					var loc0: String = str(m.get("loc", ""))
					var fh: Dictionary = firsthand.get(ck0, {})
					var fh_loc: Dictionary = fh.get(loc0, {})
					fh_loc[m["who"]] = true
					fh[loc0] = fh_loc
					firsthand[ck0] = fh
					if unseen > 0:
						var at_loc: Dictionary = crowds.get(ck0, {})
						var cr: Dictionary = at_loc.get(loc0, {"unseen": 0, "seen": {}})
						cr["unseen"] = maxi(int(cr["unseen"]), unseen)
						cr["seen"][m["who"]] = true
						at_loc[loc0] = cr
						crowds[ck0] = at_loc
				var r: String = m["who"] if rows_by == "person" else m["block"]
				if r == "":
					r = "town"
				_add(items, cells, card["n"], r, CardModel.time_key(m["time"]), m["mark"], m["who"])
				need_town = need_town or r == "town"
			continue
		if cv != view:
			continue
		if folded.has(int(card["n"])):
			# It's shown under its nomination. Anyone else it's about gets a slip on their own row that leads there.
			var nomc: Dictionary = here[folded[int(card["n"])]]
			var col0: String = CardModel.time_key(CardModel.board_time(card, t))
			for r3 in CardModel.rows_for(card, view, rows_by):
				if r3 == nomc["nominee"] or r3 == "town":
					continue
				var known = items.filter(func(it): return it["mark"] == "slip" and it["row"] == r3 and it["nomination"] == nomc["n"])
				if known.is_empty():
					items.append({"card": card["n"], "row": r3, "col": col0, "mark": "slip", "who": r3, "nomination": nomc["n"], "cards": [card["n"]]})
				else:
					known[0]["cards"].append(card["n"])
			continue
		for r2 in CardModel.rows_for(card, view, rows_by):
			var mark = "nominated" if card.get("kind", "") == "nomination" else "statement"
			_add(items, cells, card["n"], r2, CardModel.time_key(CardModel.board_time(card, t)), mark, r2)
			need_town = need_town or r2 == "town"
			if inside.has(int(card["n"])):
				var opened: bool = is_open.call(int(card["n"]), inside[int(card["n"])])
				items.back()["inside"] = inside[int(card["n"])]
				items.back()["open"] = opened
				if opened:
					for k2 in inside[int(card["n"])]:
						items.append({"card": k2, "row": r2, "col": items.back()["col"], "mark": "statement", "who": r2, "nomination": int(card["n"])})
	if need_town and not hide_rows and not row_ids.has("town"):
		rows.insert(0, {"id": "town", "label": "Town", "kind": "town"})   # first, so an omen or a quiet night is seen (Michael, Dec 26)
	# Drop items whose row or column isn't on the board (a dead block id, a future slot).
	var kept: Array = []
	var cells2 = {}
	for it in items:
		if (row_ids.has(it["row"]) or (it["row"] == "town" and not hide_rows)) and col_keys.has(it["col"]):
			var ck = "%s|%s" % [it["row"], it["col"]]
			if not cells2.has(ck):
				cells2[ck] = []
			cells2[ck].append(kept.size())
			kept.append(it)
	# At one place, the people there were those its far sightings saw plus the most they
	# couldn't make out; whoever you then placed there yourself (walking over that phase, say)
	# is no longer unknown (Codex, #638). Different places on the block add up.
	var extras: Dictionary = {}
	for ck1 in crowds:
		var parts: PackedStringArray = ck1.split("|")
		if row_ids.has(parts[0]) and col_keys.has(parts[1]):
			var total: int = 0
			for l in crowds[ck1]:
				var cr1: Dictionary = crowds[ck1][l]
				var there: int = cr1["seen"].size() + int(cr1["unseen"])
				var known: int = firsthand.get(ck1, {}).get(l, {}).size()
				total += maxi(0, there - known)
			if total > 0:
				extras[ck1] = total
	# Where the player was (Nov 30): the cells of the phases they saw in full, Places by place only.
	var presence: Dictionary = {}
	if view == "places" and rows_by == "place":
		for p in ctx.get("presence", []):
			var pk: String = "%s|%s" % [str(p.get("block", "")), CardModel.time_key(p.get("time", {}))]
			if row_ids.has(str(p.get("block", ""))) and col_keys.has(pk.get_slice("|", 1)):
				presence[pk] = str(p.get("kind", "visit"))
	return {"view": view, "rows_by": rows_by, "cols": cols, "rows": rows, "items": kept, "cells": cells2, "pinned": pinned, "extras": extras, "presence": presence}

static func _add(items: Array, cells: Dictionary, n: int, row: String, col: String, mark: String, who: String) -> void:
	for it in items:
		if it["card"] == n and it["row"] == row and it["col"] == col and it["who"] == who:
			return
	items.append({"card": n, "row": row, "col": col, "mark": mark, "who": who})

## What a card connects to, for the strings drawn on hover: who said it (source), whom it's
## about (subjects), the cards a deduction rests on (supports), and the other card of the same
## reading, when one fact of it was told late (pair).
static func links(card: Dictionary) -> Dictionary:
	var src: String = card.get("source", "")
	return {"source": src if not (src in ["player", "evidence", ""]) else "",
		"via": card.get("learned", []).map(func(d): return d["via"]).filter(func(x): return x != "" and x != src and x != "player"),
		"subjects": CardModel.about(card),
		"supports": card.get("supports", []).duplicate(),
		"pair": ["late_of", "late_card"].filter(func(k): return card.has(k)).map(func(k): return card[k])}

## Which cards a layout shows (for "nothing visible" hints and card-list sync).
static func shown_cards(lay: Dictionary) -> Array:
	var out: Array = []
	for it in lay["items"]:
		for n in [it["card"]] + it.get("inside", []) + it.get("cards", []):
			if not (n in out):
				out.append(n)
	return out
