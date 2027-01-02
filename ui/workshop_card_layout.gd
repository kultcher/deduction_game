## What each kind of card on the Workshop canvas shows, laid out: its rows, faces, fields
## and tooltips, and its height. The view draws from these (ui/workshop_canvas_view.gd).
## Split from that file (Tier 2, Nov 20); each takes the canvas view as `m`.
extends RefCounted

const TermDefs = preload("res://ui/term_defs.gd")
const CanvasSkin = preload("res://ui/theme.gd")
const Solver = preload("res://workshop/solver.gd")
const C = preload("res://sim/content.gd")
const Lamp = preload("res://workshop/lamp_answer.gd")
const TraceSolver = preload("res://workshop/trace_solver.gd")
const LocationSolver = preload("res://workshop/location_solver.gd")

static func chain_traces(m, id: String) -> Array:
	return TraceSolver.evaluate_selection(m.model.view, m.model.nodes[id].get("selected_by_night", {})).get("selected_traces", [])

static func chain_trace_text(m, tr: Dictionary) -> String:
	var shared: String = {1: "", 2: " (one of two traces at this scene)"}.get(int(tr.get("scene_trace_count", 1)), " (one of three traces at this scene)")
	return "Night %d%s: %s" % [int(tr.get("night", 0)), shared, str(tr.get("text", ""))]

static func unsupported(m, card: Dictionary) -> bool:
	return card.get("unweighable", false) or card.get("off_board", false)

static func time_text(m, card: Dictionary) -> String:
	var at: Dictionary = card.get("observed_at", {})
	if at.is_empty():
		return ""
	var phase: String = str(at.get("phase", ""))
	if phase == "night":
		return "N%d" % int(at.get("day", 0))
	return "D%d %s" % [int(at.get("day", 0)), phase.substr(0, 1).to_upper() + phase.substr(1, 2)]

static func people_home(m, block: String) -> Array:
	return m.model.view.people.filter(func(p): return p.get("home", "") == block).map(func(p): return p.id)

## Picking answers is a risk for a reward, and a blank is free (Michael, Dec 25; docs/design/card_choices.md). His wording.
const LEAVE_BLANK = "You can leave this blank, and nothing changes. A right answer makes your case land harder; a wrong one can make it land softer."
const CLICK_CLEARS = "Click again to clear it."
const REMOVE_CALL = "To leave it out, remove this card."

## Whether an answer on `card` can be scored (CardPicks.picks_of): never whom a Lamplighter counted, why someone was out, or which of a
## Psychologist's statements was false.
static func scores(card: Dictionary, answer: Dictionary) -> bool:
	return card.get("role", "") != "lamplighter" and (not answer.get("positive", []).is_empty() or not answer.get("blocks", []).is_empty() or str(answer.get("in_play_role", "")) != "")

## The rule a card with something to answer carries in its hover text, or "". `els`: what's drawn on it.
static func risk_note(card: Dictionary, els: Array) -> String:
	if card.get("role", "") == "lamplighter" or card.get("duty_only", false):
		return ""
	# An Augur's Hot reading asks who was there from its right-click menu (LiveWorkshopFields.asks_who_was_there).
	var asks: bool = els.any(func(el): return str(el.get("field", "")).get_slice(":", 0) in ["pick", "block", "resident", "th_role"]) \
		or (card.get("kind", "") == "report" and card.get("role", "") == "augur" and str(card.get("data", {}).get("level", "")) == "hot")
	return LEAVE_BLANK if asks else ""

## `els` with the way back to blank on every answer the next click would clear. Where someone may be Marked, the second click says that
## instead, so theirs waits for it.
static func with_way_back(m, card: Dictionary, answer: Dictionary, els: Array) -> Array:
	for el in els:
		var kind: String = str(el.get("field", "")).get_slice(":", 0)
		if not kind in ["pick", "block", "resident", "th_role"] or not (el.get("on", false) is bool and el.get("on", false) or str(el.get("state", "")) in ["on", "marked"]):
			continue
		var value: String = str(el.field).substr(kind.length() + 1)
		var after: Dictionary = m.model.apply_answer(card, answer.duplicate(true), kind, value)
		if not (value in after.get("positive", []) or value in after.get("blocks", []) or str(after.get("in_play_role", "")) == value):
			el["tip"] = "%s. %s" % [str(el.tip).get_slice(": click", 0), CLICK_CLEARS]
	return els

## Whom a Lamplighter counted, by role (workshop/lamp_answer.gd; design and wording: Michael, Dec 27): a chip for each choice, evil
## first, then gifts, then an Unrequited, and under them what's left of the count. More than the count can be chosen: that says the
## count is wrong, or someone stayed in. Adds to `els`; returns where the next row goes.
const COUNT_WORDS := ["none", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve"]
static func _lamp_picker(m, card: Dictionary, answer: Dictionary, els: Array, y: float) -> float:
	els.append({"t": "label", "at": Vector2(16, y + 14), "text": "Who was out?"})
	y += 26.0
	var x: float = 14.0
	var group: String = ""
	for c in Lamp.with_resting(m.model.view, card):
		var words: String = Lamp.text(m.model.view, c.key).trim_prefix("the ").trim_prefix("an ")
		var w: float = m.font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 20.0
		if group != "" and group != c.group or x + w > m.WIDTH - 12.0 and x > 14.0:
			y += 31.0 if group == c.group else 37.0
			x = 14.0
		group = c.group
		var on: bool = c.key in answer.get("out", [])
		els.append({"t": "chip", "rect": Rect2(x, y, w, 26), "text": words, "on": on, "disabled": c.has("why"), "field": "out:" + c.key,
			"tip": c.get("why", CLICK_CLEARS if on else "")})
		x += w + 6.0
	y += 36.0
	var tally: Dictionary = Lamp.check(card, answer)
	var left: Array = [""]   # an empty line, so the card keeps its height once the count is filled
	if tally.over:
		var said: Array = [tally.picked, tally.count].map(func(n): return COUNT_WORDS[n] if n < COUNT_WORDS.size() else str(n))
		left = m._lines("That's %s, and the count was %s. Either someone stayed in, or the count is wrong." % said, m.WIDTH - 32, 14)
	elif tally.unplaced > 0:
		left = ["%d you can't place" % tally.unplaced]
	for line in left:
		els.append({"t": "label", "at": Vector2(16, y + 12), "text": line, "color": OVER_COUNT if tally.over else LABEL_INK})
		y += 19.0
	return y + 6.0

const OVER_COUNT := Color("a3341f")
const LABEL_INK := Color("5a4c38")

## What the card asks and how its answer is drawn, in card-local world units:
## {h, els: [{t: face|tile|chip|label, ...}], text, risk}. Shared by sizing and drawing.
static func evidence_layout(m, id: String) -> Dictionary:
	var node: Dictionary = m.model.nodes[id]
	var card: Dictionary = m._evidence_card(id)
	var els: Array = []
	var y: float = 50.0
	# The fewest words on the card; the full sentence is in the hover (Michael, Nov 18).
	# What a Medium learned the dead were has that gift's or Burden's icon beside it.
	var learned: String = str(card.get("medium_learned", ""))
	var indent: float = 26.0 if learned != "" else 0.0
	var all_lines: Array = m._lines(str(card.get("short", card.get("text", ""))), m.WIDTH - 32 - indent, 14)
	var text_lines: Array = all_lines.slice(0, 3)
	if node.kind != "modifier" and card.get("kind", "") == "report" and str(card.get("role", "")) == "confessor" and not card.get("duty_only", false):
		all_lines = []   # its own lines below say it all, with the night and the place (Michael, Dec 30)
		text_lines = []
	if all_lines.size() > 3:
		var last: String = text_lines[2]
		while last != "" and m.font.get_string_size(last + " …", HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x > m.WIDTH - 32 - indent:
			last = last.substr(0, last.length() - 1).strip_edges(false, true)
		text_lines[2] = last + " …"
	y += text_lines.size() * 18.0 + 6.0
	if node.kind == "modifier":
		y += 4.0
		var x: float = 16.0
		var side: String = str(node.get("attribution", ""))
		if card.has("relay_source"):
			# A Medium's relay: which side is challenged, then how (Quill, Nov 17).
			for s in ["transmission", "original"]:
				els.append({"t": "chip", "rect": Rect2(16.0, y, m.WIDTH - 32.0, 26), "text": m.model.RELAY_SIDE_TEXT[s], "on": side == s, "disabled": false, "field": "side:" + s,
					"tip": {"transmission": "The Medium heard the dead correctly but passed it on wrong: a lie, or a failed gift.", "original": "The Medium passed it on faithfully, but the dead person's own reading was wrong."}[s]})
				y += 32.0
			y += 4.0
		# One honest-mistake label for "misled" and "failed gift" (Nov 18), named and tipped
		# in ReadingChallenges.
		var RCh = preload("res://workshop/reading_challenges.gd")
		for mode in [RCh.HONEST, "lying"]:
			var label: String = {"lying": "Lying", RCh.HONEST: RCh.HONEST_LABEL}[mode]
			var w: float = 84.0
			var disabled: bool = (side == "transmission" and mode not in preload("res://workshop/reading_challenges.gd").TRANSMISSION_MODES) \
				or (mode == RCh.HONEST and not RCh.honest_allowed(m.model.view, card, side))
			var refused: String = challenge_refusals(m.model.view, card, side)[0] if mode == RCh.HONEST and disabled else ""
			var is_on: bool = RCh.canonical(node.mode) == mode or (mode == RCh.HONEST and node.mode == "delusional")
			els.append({"t": "chip", "rect": Rect2(x, y, w, 26), "text": label, "on": is_on, "disabled": disabled, "field": "mode:" + mode,
				"tip": refused if refused != "" else {"lying": "The reader is lying about this result.", RCh.HONEST: RCh.HONEST_TIP}[mode] + ("\n" + REMOVE_CALL if is_on else "")})
			x += w + 8.0
		y += 36.0
		# Mistaken's cause (Michael, Nov 22): that night only, or Delusional all along, where
		# the script can deal Delusional and the passing-on isn't what's challenged.
		if (RCh.canonical(node.mode) == RCh.HONEST or node.mode == "delusional") and RCh.delusional_allowed(m.model.view, card) and side != "transmission":
			# One per row, as the relay's sides are: the card is too narrow for both labels.
			for cause in [[RCh.HONEST, RCh.NIGHT_ONLY_LABEL, RCh.NIGHT_ONLY_TIP], ["delusional", RCh.DELUSION_ALL_ALONG_LABEL, RCh.DELUSION_ALL_ALONG_TIP]]:
				var cause_on: bool = (node.mode == "delusional") == (cause[0] == "delusional")
				els.append({"t": "chip", "rect": Rect2(16.0, y, m.WIDTH - 32.0, 26), "text": cause[1], "on": cause_on, "disabled": false, "field": "mode:" + cause[0], "tip": cause[2]})
				y += 32.0
			y += 4.0
		return {"h": y + 44.0, "els": els, "text": text_lines, "indent": indent, "icon": learned, "risk": REMOVE_CALL}
	var answer: Dictionary = node.answers.get(card.get("id", ""), {})
	var positive: Array = answer.get("positive", [])
	var marked: Array = answer.get("marked", [])
	var role: String = card.get("role", "")
	if card.get("duty_only", false):
		# A night's account ("out on the lamp route"), not that night's reading: only its own words.
		# Read as a reading it said "0 others out that night", or "Nobody seen" (Michael, Dec 22;
		# playtest 32927, card 90).
		pass
	elif card.kind == "report" and role in m.PAIR_ROLES and card.get("data", {}).has("pair"):
		var pair: Array = card.data.pair
		var subject: String = ""
		var icon = null
		if role == "seer":
			subject = "Yes: the Demon is in this pair" if card.data.get("yes", false) else "No: no Demon in this pair"
		elif role == "clerk" or role == "archivist":
			subject = "One of them is the " + C.role_name(card.data.get("role", ""))
			icon = CanvasSkin.tex("ui/roles/" + card.data.get("role", ""), 0.05)
		else:
			subject = "One of them is " + C.secret_name(card.data.get("secret", "marked"))
			icon = CanvasSkin.tex("ui/roles/" + card.data.get("secret", "marked"), 0.05)
		els.append({"t": "label", "at": Vector2(16 + (26 if icon != null else 0), y + 14), "text": subject, "icon": icon})
		y += 26.0
		var answerable: bool = role != "seer" or card.data.get("yes", false)
		var x0: float = m.WIDTH / 2.0 - (pair.size() - 1) * m.FACE_STEP * 0.75
		for i in range(pair.size()):
			var p: String = pair[i]
			els.append({"t": "face", "p": p, "at": Vector2(x0 + i * m.FACE_STEP * 1.5, y + m.FACE_R + 2), "r": m.FACE_R,
				"state": "on" if p in positive else "", "field": "pick:" + p if answerable else "",
				"tip": Solver.person_name(m.model.view, p) + (": click to say this one explains the reading" if answerable else "")})
		y += m.FACE_R * 2 + 22.0
		if role == "seer" and card.data.get("yes", false):
			var x: float = 16.0
			for reg in ([["", "Any"], ["demon", "Demon"], ["red_herring", "Red Herring"], ["marked", "Marked"]] if m.model.marked_answers_open() else [["", "Any"], ["demon", "Demon"], ["red_herring", "Red Herring"]]):
				var w: float = 58.0 if reg[0] == "" else (64.0 if reg[0] != "red_herring" else 96.0)
				els.append({"t": "chip", "rect": Rect2(x, y, w, 24), "text": reg[1], "on": answer.get("registration", "") == reg[0], "field": "reg:" + reg[0],
					"tip": "Why the Seer got a yes: " + {"": "any valid explanation", "demon": "the Demon is the one you picked", "red_herring": "the one you picked is the Red Herring", "marked": "the one you picked is Marked"}[reg[0]]})
				x += w + 6.0
			y += 32.0
	elif Lamp.asks(card):
		y = _lamp_picker(m, card, answer, els, y)
	elif card.kind == "report" and role == "dowser":
		var group: Array = card.data.get("group", [])
		els.append({"t": "label", "at": Vector2(16, y + 14), "text": "%d evil among them" % int(card.data.get("count", 0))})
		y += 26.0
		var per_row: int = 5
		for i in range(group.size()):
			var p: String = group[i]
			var state: String = ("marked" if p in marked else "on") if p in positive else ""
			els.append({"t": "face", "p": p, "at": Vector2(36 + (i % per_row) * m.FACE_STEP, y + m.FACE_R + 2 + (i / per_row) * (m.FACE_R * 2 + 16)), "r": m.FACE_R, "state": state,
				"field": "pick:" + p, "tip": Solver.person_name(m.model.view, p) + ": click to mark as registering evil" + again_clause(m)})
		y += ceili(group.size() / float(per_row)) * (m.FACE_R * 2 + 16) + 8.0
	elif card.kind == "report" and role == "diviner":
		# A yes asks who the Minion was, as a Dowser's count does; a no asks nothing (Quill, Dec 24). Wording: Michael, Dec 24.
		var crowd: Array = card.data.get("group", [])
		var sensed: bool = card.data.get("yes", false)
		els.append({"t": "label", "at": Vector2(16, y + 14), "text": "A Minion among them" if sensed else "No Minion among them"})
		y += 26.0
		for i in range(crowd.size()):
			var q: String = crowd[i]
			els.append({"t": "face", "p": q, "at": Vector2(36 + (i % 5) * m.FACE_STEP, y + m.FACE_R + 2 + (i / 5) * (m.FACE_R * 2 + 16)), "r": m.FACE_R,
				"state": ("marked" if q in marked else "on") if sensed and q in positive else "", "field": "pick:" + q if sensed else "",
				"tip": Solver.person_name(m.model.view, q) + (": click to mark as registering as a Minion" + again_clause(m) if sensed else "")})
		y += ceili(crowd.size() / 5.0) * (m.FACE_R * 2 + 16) + 8.0
	elif card.kind == "report" and role == "nightwatch" and card.data.get("own_face", false):
		els.append({"t": "label", "at": Vector2(16, y + 14), "text": "Saw their own face"})   # Michael, Dec 28
		y += 26.0
	elif card.kind == "report" and role == "nightwatch" and not card.data.get("out", false):
		els.append({"t": "label", "at": Vector2(16, y + 14), "text": "Not seen out that night"})
		y += 26.0
		els.append({"t": "face", "p": str(card.data.get("who", "")), "at": Vector2(36, y + m.FACE_R + 2), "r": m.FACE_R, "state": "",
			"field": "", "tip": Solver.person_name(m.model.view, str(card.data.get("who", "")))})
		y += m.FACE_R * 2 + 16.0
	elif card.kind == "report" and role == "surveyor" and card.get("data", {}).has("block"):
		var s_blk: String = str(card.data.get("block", ""))
		var s_same: bool = bool(card.data.get("same", false))
		var s_residents: Array = people_home(m, s_blk)
		els.append({"t": "label", "at": Vector2(16, y + 14), "text": "%s: %s" % [C.block_name(s_blk), "all share alignment" if s_same else "mixed alignments"]})
		y += 26.0
		var sx0: float = m.WIDTH / 2.0 - (s_residents.size() - 1) * m.FACE_STEP * 0.5
		for i in range(s_residents.size()):
			var p: String = s_residents[i]
			var st_s: String = ("marked" if p in marked else "on") if p in positive else ""
			els.append({"t": "face", "p": p, "at": Vector2(sx0 + i * m.FACE_STEP, y + m.FACE_R + 2), "r": m.FACE_R, "state": st_s,
				"field": "" if s_same else ("pick:" + p),
				"tip": Solver.person_name(m.model.view, p) + (" lives on " + C.block_name(s_blk) if s_same else ": click to mark as registering evil" + again_clause(m))})
		y += m.FACE_R * 2 + 16.0
	elif card.kind == "report" and role == "surveyor":
		var count: int = int(card.data.get("count", 0))
		els.append({"t": "label", "at": Vector2(16, y + 14), "text": "%d of 4 blocks have an evil resident" % count})
		y += 26.0
		var blocks: Array = answer.get("blocks", [])
		var keys: Array = C.BLOCKS.keys()
		for i in range(keys.size()):
			var b: String = keys[i]
			var residents: Array = people_home(m, b)
			var chosen: bool = b in blocks or residents.any(func(p): return p in positive)
			var tile = Rect2(12 + (i % 2) * 140, y + (i / 2) * 84, 134, 78)
			els.append({"t": "tile", "rect": tile, "text": C.block_name(b), "on": chosen, "field": "block:" + b,
				"tip": C.block_name(b) + ": click to say an evil (or Marked) resident lives here"})
			for j in range(residents.size()):
				var p: String = residents[j]
				els.append({"t": "face", "p": p, "at": tile.position + Vector2(22 + j * 36, 52), "r": 14.0,
					"state": ("marked" if p in marked else "on") if p in positive else "", "field": "resident:" + p,
					"tip": Solver.person_name(m.model.view, p) + ": click to name them as the reason" + again_clause(m)})
		y += 172.0
	elif card.kind == "report" and role == "chronicler":
		var trio: Array = card.get("data", {}).get("trio", [])
		els.append({"t": "label", "at": Vector2(16, y + 14), "text": "Case start: 1 folk, 1 burden, 1 Minion"})
		y += 26.0
		var cx0: float = m.WIDTH / 2.0 - (trio.size() - 1) * m.FACE_STEP * 0.6
		for i in range(trio.size()):
			var p: String = trio[i]
			els.append({"t": "face", "p": p, "at": Vector2(cx0 + i * m.FACE_STEP * 1.2, y + m.FACE_R + 2), "r": m.FACE_R,
				"state": "on" if p in positive else "", "field": "pick:" + p,
				"tip": Solver.person_name(m.model.view, p) + ": click to say they were the Minion at case start"})
		y += m.FACE_R * 2 + 16.0
	elif card.kind == "report" and role == "magistrate":
		var m_same: bool = bool(card.get("data", {}).get("same", false))
		var m_pair: Array = [str(card.get("data", {}).get("nominator", "")), str(card.get("data", {}).get("nominee", ""))]
		els.append({"t": "label", "at": Vector2(16, y + 14), "text": "Nomination: same alignment" if m_same else "Nomination: different alignments"})
		y += 26.0
		var mx0: float = m.WIDTH / 2.0 - m.FACE_STEP * 0.75
		for i in range(m_pair.size()):
			var p: String = m_pair[i]
			if p == "":
				continue
			var st_m: String = ("marked" if p in marked else "on") if p in positive else ""
			els.append({"t": "face", "p": p, "at": Vector2(mx0 + i * m.FACE_STEP * 1.5, y + m.FACE_R + 2), "r": m.FACE_R,
				"state": st_m, "field": "" if m_same else ("pick:" + p),
				"tip": Solver.person_name(m.model.view, p) + ("" if m_same else ": click to mark as registering evil" + again_clause(m))})
		y += m.FACE_R * 2 + 16.0
	elif card.kind == "report" and role == "augur":
		var a_day: int = int(card.get("observed_at", {}).get("day", 1))
		var a_data: Dictionary = card.get("data", {}) if card.get("data") is Dictionary else {}
		# The level, place and part of the day, in the Augur's own words.
		els.append({"t": "label", "at": Vector2(16, y + 14), "text": str(preload("res://sim/content.gd").role_def("augur").reading_text(a_data, a_day))})
		y += 26.0
		# Who you saw around the Augur that day (triage 5.10); the reading itself names nobody.
		var a_seen: String = preload("res://game/workshop_canvas.gd").augur_sightings(m.model.view, card)
		if a_seen != "":
			els.append({"t": "label", "at": Vector2(16, y + 12), "text": "(" + a_seen + ")", "fs": 13, "tip": a_seen + "\nFrom your own sightings on the Augur's block in that part of the day."})
			y += 22.0
	elif (card.kind == "report" and role == "nightwatch") or (card.kind == "sighting" and card.get("night", -1) >= 0):
		var seen: Array = [card.data.get("who", "")] if role == "nightwatch" else card.get("subjects", [card.get("subject", "")])
		els.append({"t": "label", "at": Vector2(16, y + 14), "text": "Why were they out?" if not seen.is_empty() else "Nobody seen"})
		y += 26.0
		for i in range(seen.size()):
			var p: String = seen[i]
			if p == "":
				continue
			var reason: String = node.reasons.get("%s:%d" % [p, card.get("night", -1)], "unexplained")
			els.append({"t": "face", "p": p, "at": Vector2(36 + (i % 5) * m.FACE_STEP, y + m.FACE_R + 2 + (i / 5) * (m.FACE_R * 2 + 28)), "r": m.FACE_R,
				"state": "reason:" + reason, "field": "why:" + p, "tip": Solver.person_name(m.model.view, p) + ": click to say why they were out"})
		y += maxf(1.0, ceili(seen.size() / 5.0)) * (m.FACE_R * 2 + 28) + 6.0
	elif card.kind == "town_hall":
		var th_roles: Array = card.get("data", {}).get("roles", [])
		var th_pick: String = str(answer.get("in_play_role", ""))
		els.append({"t": "label", "at": Vector2(16, y + 14), "text": "Exactly 1 in play (optional: pick which):"})
		y += 26.0
		for i in range(th_roles.size()):
			var r_id: String = str(th_roles[i])
			var chip_r = Rect2(14 + i * 140, y, 132, 30)
			els.append({"t": "chip", "rect": chip_r, "text": C.role_name(r_id), "on": th_pick == r_id,
				"field": "th_role:" + r_id,
				"tip": C.role_name(r_id) + ": click to specify this role is the one in town (click again for either)"})
		y += 38.0
	elif card.kind == "event" and card.get("event") == "curse":
		var eligible: Array = card.get("data", {}).get("eligible", [])
		els.append({"t": "label", "at": Vector2(16, y + 14), "text": "Who turned?"})
		y += 26.0
		for i in range(eligible.size()):
			var p: String = eligible[i]
			els.append({"t": "face", "p": p, "at": Vector2(36 + (i % 5) * m.FACE_STEP, y + m.FACE_R + 2 + (i / 5) * (m.FACE_R * 2 + 16)), "r": m.FACE_R,
				"state": "on" if p in positive else "", "field": "pick:" + p, "tip": Solver.person_name(m.model.view, p) + ": click if you think they turned"})
		y += ceili(eligible.size() / 5.0) * (m.FACE_R * 2 + 16) + 8.0
	elif card.kind == "report" and role == "coroner":
		var ex_t: String = Solver.person_name(m.model.view, str(card.data.get("target", "")))
		# The card's own words give the side, or whom it chose. A reading of one role is an Executor's, from an old save.
		if str(card.data.get("role", "")) != "":
			els.append({"t": "label", "at": Vector2(16, y + 14), "text": "%s was %s" % [ex_t, C.role_name(str(card.data.role))]})
			y += 26.0
		# Every role whose ability chose them, a line each.
		for r in card.data.get("roles", []):
			els.append({"t": "label", "at": Vector2(42, y + 14), "text": C.role_name(str(r)), "icon": CanvasSkin.tex("ui/roles/" + str(r), 0.05)})
			y += 24.0
	elif card.kind == "report" and role == "monitor":
		var b_name: String = C.block_name(str(card.data.get("block", "")))
		var mon_lbl: String = ""
		if bool(card.data.get("walked", false)):
			mon_lbl = "Abroad on %s: %s" % [b_name, C.role_name(str(card.data.get("role", "")))]
		else:
			mon_lbl = "No one walked on %s" % b_name
		els.append({"t": "label", "at": Vector2(16, y + 14), "text": mon_lbl})
		y += 26.0
	elif card.kind == "report" and role == "confessor":
		# Which night, and where the summoned came (Michael, Dec 30).
		var conf_loc: String = str(card.data.get("loc", ""))
		var conf_when: String = "Night %d" % int(card.get("night", card.get("observed_at", {}).get("day", 0)))
		var conf_lbl: String = "Someone came to confess, but the Confessor can't remember who" if bool(card.data.get("forgot", false)) \
			else "%s came to confess: Good" % Solver.person_name(m.model.view, str(card.data.get("target", "")))
		for line in [conf_when + (", at %s" % C.loc_name(conf_loc) if conf_loc != "" else "")] + m._lines(conf_lbl, m.WIDTH - 32, 14):
			els.append({"t": "label", "at": Vector2(16, y + 14), "text": line})
			y += 20.0
		y += 6.0
	elif card.kind == "report" and role == "registrar":
		var r_list: String = ", ".join(PackedStringArray(card.data.get("roles", []).map(func(r): return C.role_name(str(r)))))
		var reg_lbl: String = ("Slate: %s" % r_list) if not card.data.has("target") else ("%s in [%s]: %s" % [Solver.person_name(m.model.view, str(card.data.get("target", ""))), r_list, "Yes" if bool(card.data.get("yes", false)) else "No"])
		els.append({"t": "label", "at": Vector2(16, y + 14), "text": reg_lbl})
		y += 26.0
	elif card.kind == "report" and role == "psychologist":
		var p_mode_ui: String = str(card.data.get("mode", ""))
		var p_dh_ui: int = int(card.data.get("day_heard", card.get("observed_at", {}).get("day", 1)))
		if p_mode_ui == "none_false":
			els.append({"t": "label", "at": Vector2(16, y + 14), "text": "Day %d: no false statements heard" % p_dh_ui})
			y += 26.0
		elif p_mode_ui == "pair" and card.data.get("statements") is Array and card.data.statements.size() == 2:
			var stmts_ui: Array = card.data.statements
			for si in range(2):
				var st_u: Dictionary = stmts_ui[si]
				var sum_u: String = str(st_u.get("summary", Solver.person_name(m.model.view, str(st_u.get("source", "")))))
				if sum_u.length() > 38:
					sum_u = sum_u.substr(0, 35) + "…"
				els.append({"t": "label", "at": Vector2(16, y + 14), "text": "%d. %s" % [si + 1, sum_u]})
				y += 21.0
			y += 4.0
			var cur_ps_ui: String = str(answer.get("false_slot", ""))
			var cur_pw_ui: String = str(answer.get("false_reason", ""))
			var px: float = 14.0
			for opt in [["", "At least one"], ["0", "Stmt 1"], ["1", "Stmt 2"], ["both", "Both"]]:   # both can be false (Michael, Dec 31)
				var cw_p: float = m.font.get_string_size(opt[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 13.0
				els.append({"t": "chip", "rect": Rect2(px, y, cw_p, 25), "text": opt[1], "on": cur_ps_ui == opt[0], "field": "psych_pick:" + opt[0],
					"tip": "Which statement was false or misread: " + opt[1]})
				px += cw_p + 5.0
			y += 31.0
			if cur_ps_ui in ["0", "1"]:
				var picked_st: Dictionary = stmts_ui[int(cur_ps_ui)]
				var sight_dis: bool = str(picked_st.get("kind", "")) == "sighting"
				var wx: float = 14.0
				for wopt in [["", "Any cause"], ["lying", "Source lied"], ["misled", "Source misled"]]:
					var ww: float = 78.0 if wopt[0] == "" else (88.0 if wopt[0] == "lying" else 98.0)
					var dis_w: bool = wopt[0] == "misled" and sight_dis
					els.append({"t": "chip", "rect": Rect2(wx, y, ww, 25), "text": wopt[1], "on": cur_pw_ui == wopt[0], "disabled": dis_w, "field": "psych_why:" + wopt[0],
						"tip": "Direct night sightings cannot be misled." if dis_w else ("Why the statement was wrong: " + wopt[1])})
					wx += ww + 5.0
				y += 31.0
	return {"h": y + 44.0, "els": with_way_back(m, card, answer, els), "text": text_lines, "indent": indent, "icon": learned, "risk": "" if unsupported(m, card) else risk_note(card, els)}

## Why each way of challenging this reading is greyed, or "" where it's open, in this
## order: mistaken, a lie, delusional all along (wording Michael, Dec 22). `side`: which
## part of a Medium's relay is challenged.
static func challenge_refusals(view: Dictionary, card: Dictionary, side: String) -> Array:
	var RCh = preload("res://workshop/reading_challenges.gd")
	var passed_on: bool = card.has("relay_source") and side == "transmission"
	var out: Array = ["", "", ""]
	if not RCh.honest_allowed(view, card, side):
		# On a relay, what can't touch the passing-on may still have fooled the reading itself.
		out[0] = TermDefs.TIPS.why_not_relayed if passed_on and RCh.honest_allowed(view, card, "original") else TermDefs.TIPS.why_not_mistaken
	if not RCh.delusion_possible(view):
		out[2] = TermDefs.TIPS.why_not_delusional
	elif passed_on:
		out[2] = TermDefs.TIPS.why_not_relayed
	elif not RCh.delusional_allowed(view, card):
		out[2] = TermDefs.TIPS.why_not_mistaken
	return out

## What a gift's reading does and doesn't prove, for its card's tooltip. It was in the old answer window,
## and Michael wanted it kept (Dec 23). An account of a night ("duty_only") has no reading to explain,
## but for the Sexton's toll.
const GIFT_NOTES := {
	"warden": "This claims a guard at the named door on that night. Movement, public deaths and quiet nights weigh it together; a quiet night alone does not prove a successful protection.",
	"gravedigger": "This names the executed person's role at that execution. An evil-role result can also come from a good Marked person.",
	"veteran": "This claims the first survived Demon attack and the block the attacker came from. If the report is sound, the attacker lives on that block.",
	"martyr": "The Martyr declared to die in this person's place, but the town hanged this person all the same. If the gift was sound, they're evil or Marked.",   # approved by Michael, Dec 23
	"sexton": "A healthy toll suppresses all minion abilities until the next night. Townsfolk gifts continue. Hearing or claiming the bell alone does not establish that the gift worked.",
	"coroner": "Gives the dead person's side, and every role whose ability chose them while they lived. A role left off either never chose them, or never worked when it did. A good Marked person can read as evil.",   # approved by Michael, Dec 25
	"coroner_charge": "Whom this Coroner says they chose, told before that person died. A real Coroner's reading will be about the same person.",   # approved by Michael, Dec 25
	"registrar": "Checks whether the named person holds one of the three roles on the slate (Marked can falsely match a minion role on the slate).",
	"registrar_slate": "Lists the three script roles on this Registrar's slate; at least one is in play if the Registrar is good and healthy.",
	"monitor": "Learns the role of someone who walked abroad on their home block, or that no one walked by their house (Marked can register as an evil role).",
	"confessor": "Learns whether whoever they summoned is good. \"I forgot\" means that person was evil or Marked, or that the gift failed.",   # approved by Michael, Dec 23
}

static func gift_note(card: Dictionary) -> String:
	var role: String = str(card.get("role", ""))
	if card.get("kind", "") != "report" or (card.get("duty_only", false) and role != "sexton"):
		return ""
	var data: Dictionary = card.get("data", {}) if card.get("data") is Dictionary else {}
	if role == "coroner" and data.get("assigned", false):
		role = "coroner_charge"
	elif role == "registrar" and not data.has("target"):
		role = "registrar_slate"
	return GIFT_NOTES.get(role, "")

static func profile_layout(m, id: String) -> Dictionary:
	var node: Dictionary = m.model.nodes[id]
	var person: String = node.get("person", "")
	var info: Dictionary = m.model.view.get("profile_facets", {}).get(person, {})
	var selected_facets: Array = node.get("facets", [])
	var els: Array = []
	var y: float = 52.0
	var chip_specs = [
		["home_work", "Home & Work", Rect2(14, y, 132, 26)],
		["haunts", "Haunts", Rect2(154, y, 132, 26)],
		["personality", "Personality", Rect2(14, y + 32, 132, 26)],
		["bonds", "Bonds", Rect2(154, y + 32, 132, 26)],
	]
	for spec in chip_specs:
		var key: String = spec[0]
		var fdata: Dictionary = info.get(key, {})
		var unlocked: bool = info.is_empty() or fdata.get("unlocked", false)
		els.append({"t": "chip", "rect": spec[2], "text": spec[1], "on": key in selected_facets,
			"disabled": not unlocked, "field": "facet:" + key,
			"tip": fdata.get("summary", spec[1]) + ("" if unlocked else " (not learned yet)")})
	y += 68.0
	var summaries: Array = []
	for key in m.model.PROFILE_FACETS:
		if key in selected_facets:
			var summary: String = info.get(key, {}).get("summary", m.model.PROFILE_FACET_NAMES[key])
			for line in m._lines(summary, m.WIDTH - 32, 13).slice(0, 2):
				summaries.append(line)
	if summaries.is_empty():
		summaries.append("Select at least one category above.")
	y += summaries.size() * 17.0 + 6.0
	var latest_ids: Array = m.model._resolve_profile_receipts(person, selected_facets)
	if not info.is_empty() and latest_ids != node.get("receipt_ids", []):
		els.append({"t": "chip", "rect": Rect2(14, y, m.WIDTH - 28, 24), "text": "+ Include newly learned details", "on": false, "disabled": false, "field": "sync_profile",
			"tip": "New profile details were learned after this card was added. Click to include them in this draft."})
		y += 30.0
	return {"h": y + 44.0, "els": els, "summaries": summaries}

## What a set of someone's behaviour holds, one line for each kind of act.
static func circumstantial_lines(m, id: String) -> Array:
	var node: Dictionary = m.model.nodes[id]
	if not m.gather_set.is_valid():
		return []
	var items: Array = m.gather_set.call(node.person).filter(func(i): return i.id in node.receipt_ids)
	return preload("res://game/circumstantial_set.gd").summary(items, func(p): return Solver.person_name(m.model.view, p))

static func circumstantial_layout(m, id: String) -> Dictionary:
	var incoming: Array = m.model.links.filter(func(e): return e.to == id and m.model.nodes.has(e.from)).map(func(e): return e.from)
	var lines: Array = []
	var held: Array = m.model.nodes[id].get("receipt_ids", [])
	if not held.is_empty():
		var all_lines: Array = circumstantial_lines(m, id)
		for text in all_lines.slice(0, 5):
			lines.append("• " + text)
		if all_lines.size() > 5:
			lines.append("+ %d more" % (all_lines.size() - 5))
	if incoming.is_empty() and held.is_empty():
		lines.append("Link sightings, conversations, votes, or profile bonds/traits here.")
		lines.append("Then link this hub into an accusatory Premise.")
	elif not incoming.is_empty():
		for src_id in incoming.slice(0, 3):
			lines.append("• " + m.model.title(src_id))
		if incoming.size() > 3:
			lines.append("+ %d more linked item(s)" % (incoming.size() - 3))
	var wrapped: Array = []
	for row in lines:
		for ln in m._lines(row, m.WIDTH - 32, 13).slice(0, 2):
			wrapped.append(ln)
	var h: float = 54.0 + wrapped.size() * 17.0 + 48.0
	return {"h": h, "lines": wrapped, "incoming_count": incoming.size() + held.size()}

## A Trace Chain's lines on a Maniac script: whose each night is, the hanging the player marked, and who fits which (Michael, Dec 24).
## The wording is approved (Michael, Dec 24).
static func _maniac_lines(m, ev: Dictionary) -> Array:
	var lines: Array = []
	var mark: Dictionary = {}
	for h in ev.matrix.hanging_dividers:
		if h.executed_id == ev.marked_maniac:
			mark = h
	var marked_day: int = int(mark.get("exec_day", -1))
	for col in ev.matrix.columns:
		var night: int = int(col.night)
		var on: Array = ev.selected_traces.filter(func(tr): return int(tr.night) == night)
		if on.is_empty():
			continue
		if marked_day >= 0 and night >= marked_day:
			lines.append("  [Day %d hanging: %s, the Maniac]" % [marked_day, mark.executed_name])
			marked_day = -1
		var places: String = "  +  ".join(PackedStringArray(on.map(func(tr): return " · ".join(PackedStringArray(tr.short_locs)))))
		lines.append("N%d, %s: %s" % [night, "the Maniac" if on.size() == 2 else "the Demon", places])
		if night in ev.broken_nights:
			lines.append("  Can't be: the Maniac was already hanged.")
	if marked_day >= 0:
		lines.append("  [Day %d hanging: %s, the Maniac]" % [marked_day, mark.executed_name])
	for side in [["maniac_fit", "maniac_nights", "Maniac's"], ["demon_fit", "demon_nights", "Demon's"]]:
		if ev[side[1]].is_empty():
			continue
		var fits: Array = ev.all_entries.filter(func(e): return e[side[0]] == "matches").map(func(e): return e.name)
		var maybe: int = ev.all_entries.filter(func(e): return e[side[0]] == "unknown").size()
		lines.append("Fits the %s: %s%s" % [side[2], ", ".join(PackedStringArray(fits.slice(0, 4))) if not fits.is_empty() else "none confirmed", " · %d ?" % maybe if maybe > 0 else ""])
	return lines


static func trace_chain_layout(m, id: String) -> Dictionary:
	var node: Dictionary = m.model.nodes[id]
	var sel_map: Dictionary = node.get("selected_by_night", {})
	var ev: Dictionary = TraceSolver.evaluate_selection(m.model.view, sel_map)
	var lines: Array = []
	var div_nights: Dictionary = {}
	for d in ev.matrix.get("scion_dividers", []):
		div_nights[int(d.after_night)] = d
	var sel_traces: Array = ev.get("selected_traces", [])
	if ev.matrix.maniac_script:
		lines = _maniac_lines(m, ev)
		sel_traces = []
	for i in range(sel_traces.size()):
		var tr: Dictionary = sel_traces[i]
		var two_tag: String = " [1/2]" if int(tr.scene_trace_count) >= 2 else ""
		lines.append("N%d%s: %s" % [int(tr.night), two_tag, " · ".join(PackedStringArray(tr.short_locs))])
		if i < sel_traces.size() - 1 and div_nights.has(int(tr.night)):
			var dv: Dictionary = div_nights[int(tr.night)]
			lines.append("  [Day %d hanging: %s]" % [int(dv.exec_day), str(dv.executed_name)])
	var fit_names: Array = []
	for pid in ev.get("matches_ids", []).slice(0, 4):
		fit_names.append(Solver.person_name(m.model.view, pid))
	var unk_count: int = ev.get("unknown_ids", []).size()
	if not ev.matrix.maniac_script:
		lines.append("Fits: " + (", ".join(PackedStringArray(fit_names)) if not fit_names.is_empty() else "none confirmed") + (" · %d ?" % unk_count if unk_count > 0 else ""))
	var wrapped: Array = []
	for row in lines:
		for ln in m._lines(row, m.WIDTH - 32, 13).slice(0, 2):
			wrapped.append(ln)
	var y: float = 52.0 + wrapped.size() * 17.0 + 6.0
	var els: Array = []
	var latest_bundle: Dictionary = TraceSolver.bundle_for_workshop(m.model.view, sel_map)
	if latest_bundle.receipt_ids != node.get("receipt_ids", []):
		els.append({"t": "chip", "rect": Rect2(14, y, m.WIDTH - 28, 24), "text": "+ Sync newly learned haunts", "on": false, "disabled": false, "field": "sync_trace_chain",
			"tip": "You've learned of more haunts since you made this card. Click to add them."})
		y += 30.0
	return {"h": y + 44.0, "lines": wrapped, "els": els, "fit_count": ev.get("matches_ids", []).size(), "unk_count": unk_count}

## A Whereabouts card (workshop/location_solver.gd): the question, who fits, and a sync chip
## when a later watch or report has grown the day's record.
## Everyone the Whereabouts card weighs, and why each fits or doesn't: its tooltip.
static func whereabouts_rows(m, id: String) -> Array:
	return LocationSolver.evaluate(m.model.view, m.model.nodes[id].get("question", {})).get("rows", []).slice(0, 12).map(func(row):
		return "%s %s: %s" % [{"fits": "✓", "unknown": "?", "ruled_out": "✕"}.get(str(row.verdict), ""), row.name, row.reason])

static func whereabouts_layout(m, id: String) -> Dictionary:
	var node: Dictionary = m.model.nodes[id]
	var res: Dictionary = LocationSolver.evaluate(m.model.view, node.get("question", {}))
	var lines: Array = []
	var q: Dictionary = node.get("question", {})
	if str(q.get("kind", "")) == "silence":
		lines.append("Out on %s's block with them" % Solver.person_name(m.model.view, str(q.get("victim", ""))))
	else:
		var names: Array = res.get("places", []).map(func(l): return C.loc_name(l))
		lines.append("At: " + (", ".join(PackedStringArray(names)) if not names.is_empty() else "no known places"))
	var watched: Array = res.get("watched_phases", [])
	lines.append("Your record: " + (", ".join(PackedStringArray(watched)) if not watched.is_empty() else "no watches") + (" · %d told" % res.report_ids.size() if not res.report_ids.is_empty() else ""))
	var fit_names: Array = res.get("fits", []).slice(0, 4).map(func(pid): return Solver.person_name(m.model.view, pid))
	lines.append("Fits: " + (", ".join(PackedStringArray(fit_names)) if not fit_names.is_empty() else "none confirmed") + (" · %d ?" % res.unknown.size() if not res.unknown.is_empty() else "") + (" · %d ruled out" % res.ruled_out.size() if not res.ruled_out.is_empty() else ""))
	var wrapped: Array = []
	for row in lines:
		for ln in m._lines(row, m.WIDTH - 32, 13).slice(0, 2):
			wrapped.append(ln)
	var y: float = 52.0 + wrapped.size() * 17.0 + 6.0
	var els: Array = []
	if res.log_ids != node.get("log_ids", []) or res.report_ids != node.get("report_ids", []):
		els.append({"t": "chip", "rect": Rect2(14, y, m.WIDTH - 28, 24), "text": "+ Sync the day's newer record", "on": false, "disabled": false, "field": "sync_whereabouts",
			"tip": "You've seen or been told more about this day since you made this card. Click to add it."})
		y += 30.0
	return {"h": y + 44.0, "lines": wrapped, "els": els, "fit_count": res.fits.size(), "unk_count": res.unknown.size()}

## The end of a face's tip: whether another click says "registered as Marked" (off in the
## live editor, premises step 2).
static func again_clause(m) -> String:
	return "; again for \"registered as Marked\"; again to clear" if m.model.marked_answers else "; again to clear"
