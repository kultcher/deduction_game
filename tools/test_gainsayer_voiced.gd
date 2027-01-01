## The Gainsayer's reading as people say it and as the records keep it (Michael, Dec 24 and 25;
## docs/design/gainsayer_lines.md): each voice's own line for each occasion, the person it names counting as
## someone its card is about, and a fact told late standing on the end-of-case list.
##   godot --headless --path . --script res://tools/test_gainsayer_voiced.gd
extends SceneTree
const Seeds = preload("res://tools/fixture_seeds.gd")
const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Mind = preload("res://sim/mind.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const Dialogue = preload("res://sim/dialogue.gd")
const Voices = preload("res://sim/dialogue_voices.gd")
const Gifts = preload("res://sim/gifts.gd")
const Screens = preload("res://game/game_screens.gd")
const GameBoard = preload("res://game/game_board.gd")
const BoardModel = preload("res://game/board_model.gd")
const CardModel = preload("res://game/card_model.gd")
const Presentations = preload("res://sim/dialogue_presentations.gd")
const LiveEvidence = preload("res://workshop/live_evidence.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

static func dealt_from():
	var s = ScriptDef.default_script()
	s.name = "Gainsayer test"
	s.town = s.town.map(func(r): return "gainsayer" if r == "surveyor" else r)
	s.forced = ["gainsayer"]
	return s

func _run() -> void:
	var found: Dictionary = Seeds.search(1, func(g):
		var gs = g.w.living_with_role("gainsayer")
		return {"gs": gs} if gs != null and gs.secret_mod == "" and not gs.gift_broken() and not gs.dialogue_memory.has("gainsayer_held") else {}, 10, Seeds.SEEDS_FROM, 40, dealt_from)
	check(not found.is_empty(), "a 10-person town with a sound Gainsayer on day 1, who kept nothing back in the deal itself")
	if found.is_empty():
		_done()
		return
	var g = found.g
	var w = g.w
	var gs = found.gs
	# The reading is taken again with the keeping-back draw set by hand, so both kinds are heard from one deal.
	var draw := {"hold": 1.0}
	w.decision_draw_override = func(_d, _p, _w, topic, _t, _e, d, _n): return draw.hold if topic == "gainsayer_hold_back" else d
	w.storyteller.lean = "neutral"
	var day: int = w.day
	var others: Array = w.npcs.filter(func(m): return m.alive and m != gs)

	# ---- the person it names is someone the card is about
	var whole: Dictionary = _take(w, gs)
	var who: String = str(whole.data.person)
	check(who != "" and Gifts.subjects(whole) == [who], "the person it names is the card's subject")
	var card: Dictionary = Mind.info_fact(w, gs, whole)
	check(who in card.subject, "and so in what the town remembers of it")
	var bare: Dictionary = {"kind": "info", "source": gs.id, "data": whole.data}
	for path in ["res://workshop/reasoner.gd", "res://workshop/reason_attribution_base.gd", "res://workshop/jury_base.gd"]:
		check(who in load(path)._mentions(bare), "%s counts them as mentioned" % path.get_file())
	check(Presentations._card_mentions_person(bare, who), "presenting it to them is presenting something about them")

	# ---- all three facts at once, in all fifteen voices
	var lines: Dictionary = {}
	for id in Voices.VOICES:
		var had: String = gs.id
		gs.id = id   # injected: the same reading in each voice; the deal can only give the gift to one
		var line: String = Mind._info_intent(w, gs, whole).statement
		gs.id = had
		lines[line] = true
		check(_names(w, line, whole.data) and not "{" in line, "%s says all three: %s" % [id, line])
	check(lines.size() == Voices.VOICES.size(), "no two voices say it alike (%d)" % lines.size())

	# ---- one kept back, then told
	draw.hold = 0.0
	var part: Dictionary = _take(w, gs)
	draw.hold = 1.0
	gs.info_log.append(part)
	check(part.get("holding", false) and part.data.secret == "" and preload("res://sim/roles/gainsayer.gd").holding(gs), "one that keeps the burden back")
	var Role = preload("res://sim/roles/gainsayer.gd")
	var kept: String = str(gs.dialogue_memory[Role.HELD].secret)
	var said: String = Mind._info_intent(w, gs, part).statement
	check(said == _line(w, gs, "gainsayer_hold", part.data) and not C.secret_name(kept) in said, "it says there's more, and not what: %s" % said)
	for alone in [true, false]:
		gs.dialogue_memory.erase("seen")   # each time as if for the first: told twice, it says so
		var spoken: String = MindMeeting.info_line(w, gs, part).text if alone else MindMeeting.info_lines(w, gs, [part])[0].text
		check(spoken == said, "heard whole, with nothing put in front of it: %s" % spoken)

	var by = others[0]
	var logged: int = w.dlog.entries.size()
	Role.release_held(w, gs, "someone claimed %s" % kept, {"key": "claimed", "by": by.id})
	var late: Dictionary = gs.info_log[-1]
	check(late.get("late", false) and late.data.secret == kept, "the burden comes out")
	check(w.dlog.entries.slice(logged).any(func(e): return e["type"] == "info" and e["data"].get("late", false)), "and is logged as a reading")
	check(Gifts.subjects(late).is_empty() and not "" in LiveEvidence.normalize_card(Mind.info_fact(w, gs, late)).get("subjects", []), "its card is about nobody")
	for c in [["claimed", by.id, "gainsayer_claimed"], ["rumour", by.id, "gainsayer_rumour"], ["last", "", "gainsayer_last"], ["few", "", "gainsayer_few"]]:
		late["cause"] = {"key": c[0], "by": c[1]}
		var town: String = Mind._info_intent(w, gs, late, "town").statement
		check(town == _line(w, gs, c[2], late.data, by.name) and C.secret_name(kept) in town, "to the town, %s: %s" % [c[0], town])
		check(Mind._info_intent(w, gs, late).statement == _line(w, gs, "gainsayer_asked", late.data), "and to you alone, simply owned up to")
	late["cause"] = {"key": "claimed", "by": by.id}
	by.alive = false
	check(Mind._info_intent(w, gs, late, "town").statement == _line(w, gs, "gainsayer_few", late.data), "a dead claimant isn't spoken to")
	by.alive = true
	var again: String = Mind._info_intent(w, gs, part).statement
	check(again == _line(w, gs, "gainsayer_minion", part.data) + " " + _line(w, gs, "gainsayer_person", part.data), "once it's out, the first two don't promise a third: %s" % again)

	# ---- the two cards of one reading, tied together on your board
	for order in [[part, late], [late, part]]:
		var before: int = g.board.size()
		var a: int = GameBoard.add_card(g, Mind.info_fact(w, gs, order[0]))
		var b: int = GameBoard.add_card(g, Mind.info_fact(w, gs, order[1]))
		var first: Dictionary = g.board[(a if order[0] == part else b) - 1]
		var second: Dictionary = g.board[(b if order[0] == part else a) - 1]
		var told: String = "told first" if order[0] == part else "heard the other way round"
		check(g.board.size() == before + 2 and second.get("late_of", 0) == first.n and first.get("late_card", 0) == second.n, "two cards, each naming the other (%s)" % told)
		var lay: Dictionary = BoardModel.layout(g.board, "statements", {"day": w.day, "phase": 0, "people": w.npcs.map(func(m): return {"id": m.id, "name": m.name, "alive": m.alive})})
		var cell: Array = lay.cells.get("%s|0:%d" % [part.data.person, C.NIGHT], []).map(func(i): return lay.items[i].card)
		check(cell.find(second.n) == cell.find(first.n) + 1 and cell.has(first.n), "side by side on the row of the person it names: %s" % [cell])
		check(not part.data.person in CardModel.about(second), "without the later one being about them")
		check(str(first.n) in CardModel.late_note(second) and str(second.n) in CardModel.late_note(first), "the notes: %s / %s" % [CardModel.late_note(second), CardModel.late_note(first)])
		check(BoardModel.links(first).pair == [second.n] and BoardModel.links(second).pair == [first.n], "and a thread between them")
		g.board.resize(before)   # taken off again for the next order
		for index in [g._card_keys, g._fact_keys, g._reading_keys]:
			for k in index.keys():
				if int(index[k]) > before:
					index.erase(k)
	var plain: Dictionary = g.board[GameBoard.add_card(g, Mind.info_fact(w, gs, whole)) - 1]
	check(CardModel.late_note(plain) == "", "a reading told whole has no note")
	g.board.pop_back()

	# ---- the end-of-case list
	check(not late.text in Screens._lies(g), "a true late fact isn't on the list of lies")
	# Injected: a kept burden that was false, and a bluffer's, as release_held finds them in memory.
	for kind in ["false", "bluff"]:
		gs.dialogue_memory[Role.HELD] = {"secret": kept, "true": false, "fake": true, "why": "test"} if kind == "bluff" else {"secret": kept, "true": false, "cause": "poisoned"}
		Role.release_held(w, gs, "four or fewer are left")
		var e: Dictionary = gs.info_log[-1]
		check(Array(Screens._lies(g).split("\n")).filter(func(l): return ("fabricated: " if kind == "bluff" else "false reading: ") + str(e.text) in l).size() == 1, "a %s one is on it once" % kind)
	check(w.day == day, "the day is as it was")
	_done()

## A first-night reading as an entry in its log would be. Injected: the gift reads only on the first night, so the day is set back.
func _take(w, gs) -> Dictionary:
	var kept: int = w.day
	w.day = 0
	gs.dialogue_memory.erase("gainsayer_held")
	var e: Dictionary = C.role_def("gainsayer").generate_reading(w, gs, {}, Mind)
	w.day = kept
	e.merge({"day": 0, "role": "gainsayer", "shared": false})
	return e

func _line(w, n, key: String, d: Dictionary, by: String = "") -> String:
	return Dialogue.voice_line(n.id, key, "MISSING", {"minion": C.role_name(str(d.minion)) if str(d.minion) != "" else "",
		"burden": C.secret_name(str(d.secret)) if str(d.secret) != "" else "", "person": w.by_id[d.person].name if str(d.person) != "" else "", "claimant": by, "teller": by})

func _names(w, line: String, d: Dictionary) -> bool:
	return C.role_name(d.minion) in line and C.secret_name(d.secret) in line and w.by_id[d.person].name in line

func _done() -> void:
	print("FAILURES: %d of %d" % [fails, checks])
	quit(1 if fails > 0 else 0)
