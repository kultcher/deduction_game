## The Coroner's reading as people say it and as its card shows it (Michael, Dec 25; docs/design/coroner_lines.md).
##   godot --headless --path . --script res://tools/test_coroner_voiced.gd
extends SceneTree
const Seeds = preload("res://tools/fixture_seeds.gd")
const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Mind = preload("res://sim/mind.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const Voices = preload("res://sim/dialogue_voices.gd")
const AbilityLog = preload("res://sim/ability_log.gd")
const Screens = preload("res://game/game_screens.gd")
const GameBoard = preload("res://game/game_board.gd")
const CardModel = preload("res://game/card_model.gd")
const CardLayout = preload("res://ui/workshop_card_layout.gd")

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
	s.town.erase("sexton")
	s.town.append("coroner")
	s.forced = ["coroner", "seer"]
	return s

func _run() -> void:
	var f: Dictionary = Seeds.search_deal(func(g):
		var n = g.w.living_with_role("coroner")
		var s = g.w.living_with_role("seer")
		return {} if n == null or s == null or n.is_evil() or s.is_evil() or n.secret_mod != "" or s.secret_mod != "" else {"n": n, "s": s}, 10, Seeds.SEEDS_FROM, 200, dealt_from)
	check(not f.is_empty(), "a sound Coroner and a Seer (setup only)")
	if f.is_empty():
		_done()
		return
	var g = f.g
	var w = g.w
	var n = f.n
	var x = w.living_good().filter(func(m): return m != n and m != f.s and m.secret_mod == "")[0]
	# Placed: whom it chose, and which abilities had reached them, as test_coroner does. The reading is the game's own.
	n.coroner_target = x.id
	n.coroner_day = 1
	w.ability_log = []
	w.day = 1
	w.phase = C.NIGHT
	AbilityLog.note(w, f.s, [x.id])
	AbilityLog.note(w, w.demon(), [x.id])
	w._kill(x)
	w.day = 2
	w.phase = C.MORNING
	C.role_def("coroner").run_morning_gift(w, n)
	var e: Dictionary = n.info_log[-1] if not n.info_log.is_empty() else {}
	check(e.get("role", "") == "coroner" and e.data.roles.size() == 2, "the morning after, its reading: %s" % str(e.get("data", {})))
	if e.get("role", "") != "coroner":
		_done()
		return
	var listed: String = "%s, %s" % [C.role_name(e.data.roles[0]), C.role_name(e.data.roles[1])]

	# ---- the two sides, a list and an empty one, and the confided choice, in all fifteen voices
	var evil: Dictionary = e.duplicate(true)
	evil.data["align"] = "evil"
	var none: Dictionary = e.duplicate(true)
	none.data["roles"] = []
	var chose: Dictionary = e.duplicate(true)
	chose.data = {"target": x.id, "chosen": 1, "assigned": true}
	var heard: Dictionary = {}
	for id in Voices.VOICES:
		var had: String = n.id
		n.id = id   # injected: the same reading in each voice; the deal can only give the gift to one
		var said: Array = [e, evil, none, chose].map(func(q): return Mind._info_intent(w, n, q).statement)
		n.id = had
		check(said.all(func(l): return x.name in l and not "{" in l), "%s names them every time" % id)
		check(listed in said[0] and " good" in said[0] and listed in said[1] and " evil" in said[1], "%s gives the side and the list: %s" % [id, said[1]])
		check(not listed in said[2] and " good" in said[2], "%s says when there's nothing on it: %s" % [id, said[2]])
		check(not "Demonologist" in said[3], "%s confides without saying who's listening: %s" % [id, said[3]])
		for l in said:
			heard[l] = true
	check(heard.size() == Voices.VOICES.size() * 4, "no two lines alike (%d)" % heard.size())
	n.dialogue_memory.erase("seen")
	check(MindMeeting.info_line(w, n, e).text == Mind._info_intent(w, n, e).statement, "said whole, with nothing put in front")
	# Evil's bluff still has the Executor's shape, and so the plain words.
	var old: Dictionary = {"role": "coroner", "day": 2, "text": "plain", "data": {"target": x.id, "role": "seer"}}
	check(C.role_def("coroner").voiced_reading(w, n, old, "town") == "", "a reading of one role keeps the plain words")

	# ---- its card
	var names: Dictionary = {}
	for m in w.npcs:
		names[m.id] = m.name
	var card: Dictionary = g.board[GameBoard.add_card(g, Mind.info_fact(w, n, e)) - 1]
	check(CardModel.short_text(card, names) == "%s was good,\nchosen by the %s" % [x.name, listed.replace(", ", " and the ")], "the board: %s" % CardModel.short_text(card, names))
	check(x.id in CardModel.about(card), "about the one who died")
	check(Screens.named_in(g, x.id).any(func(l): return l.begins_with("good, and chosen by the %s (" % listed.replace(", ", " and the "))), "on their profile: %s" % [Screens.named_in(g, x.id)])
	var three: Array = ["demon", "poisoner", "seer"]
	check(C.role_def("coroner").short_text({"target": x.id, "align": "evil", "roles": three}, "", func(i): return names[i]) == x.name + " was evil,\nchosen by Demon, Poisoner, Seer", "a longer list, in short on a small card")
	check(C.role_def("coroner").listed(three) == "the Demon, the Poisoner and the Seer" and C.role_def("coroner").listed(["seer"]) == "the Seer", "and in full elsewhere")
	check(C.role_def("coroner").short_text(none.data, "", func(i): return names[i]).ends_with("and nothing chose them"), "an empty list says so")
	check(C.role_def("coroner").short_text(chose.data, "", func(i): return names[i]) == "Chose " + x.name, "and a choice told early")
	check(CardLayout.gift_note({"kind": "report", "role": "coroner", "data": e.data}) != CardLayout.gift_note({"kind": "report", "role": "coroner", "data": chose.data}), "each with its own note in the Workshop")
	_done()

func _done() -> void:
	print("FAILURES: %d of %d" % [fails, checks])
	quit(1 if fails > 0 else 0)
