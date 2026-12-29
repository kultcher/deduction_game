## How the experimental roles look to the player (Michael, Dec 24): the Diviner's card, and the Night Watch's (the Wakeman's until Dec 28) on the Workshop
## and the board, the Night Watch's murder tag, and the end-of-game line about a night the Vindictus hid everyone.
##   godot --headless --path . --script res://tools/test_experimental_role_cards.gd
extends SceneTree
const Seeds = preload("res://tools/fixture_seeds.gd")
const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const GameBoard = preload("res://game/game_board.gd")
const GameScreens = preload("res://game/game_screens.gd")
const CardModel = preload("res://game/card_model.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Editor = preload("res://ui/live_case_workshop.gd")
const Mind = preload("res://sim/mind.gd")
const Canvas = preload("res://workshop/canvas_model.gd")
const Dialogue = preload("res://sim/dialogue.gd")
const Whys = preload("res://workshop/reason_attribution_whys.gd")
const MurderTag = preload("res://ui/murder_tag.gd")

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
	s.name = "Experimental cards test"
	s.town = s.town.map(func(r): return {"dowser": "diviner"}.get(r, r))
	s.forced = ["diviner", "nightwatch"]
	return s

func _run() -> void:
	for r in ["diviner", "vindictus"]:
		check(ResourceLoader.exists("res://assets/ui/roles/%s.png" % r), "%s has an icon of its own" % r)
	var found: Dictionary = Seeds.search_deal(func(g):
		var dv = g.w.living_with_role("diviner")
		var wm = g.w.living_with_role("nightwatch")
		return {"dv": dv, "wm": wm} if [dv, wm].all(func(n): return n != null and n.alive and n.secret_mod == "" and not n.gift_broken()) else {}, 10, Seeds.SEEDS_FROM, 60, dealt_from)
	check(not found.is_empty(), "a 10-person town with a sound Diviner and a sound Night Watch")
	if found.is_empty():
		_done()
		return
	var g = found.g
	var w = g.w
	# The second day, set by hand on a fresh deal: playing there takes minutes, and only the readings below matter.
	w.day = 2
	w.dlog.day = 2
	var dv = found.dv
	Seeds.inject_claim(dv, "diviner")
	var good: Array = w.living_good().filter(func(n): return n != dv and n.secret_mod != "marked")
	var minion = w.by_id[w.minion_ids[0]]
	for yes in [true, false]:
		# Placed by hand: which crowd it meets is the town's choice; the reading is its own gift's.
		var crowd: Array = [good[0], minion if yes else good[1]]
		for n in w.npcs:
			n.loc = "home"
		for n in [dv] + crowd:
			n.loc = "bakery"
		dv.dowsed_day = -1
		var e: Dictionary = C.role_def("diviner").generate_reading(w, dv, {"day_phase": true}, Mind)
		check(e.get("data", {}).get("yes") == yes, "the reading says %s" % ("yes" if yes else "no"))
		var card: Dictionary = _add(g, dv, e)
		var marks: Array = CardModel.place_markers(card)
		check(marks.size() == 1 and marks[0].who == dv.id and marks[0].mark == "dowser" and marks[0].block == e.data.block, "the board has one mark for it, on the Diviner")
		check(e.data.group.all(func(id): return id in CardModel.about(card)), "and the card is about everyone it read")
		var lay: Dictionary = await _layout(g, card)
		check(("A Minion among them" if yes else "No Minion among them") in lay.labels, "the Workshop card says so: %s" % [lay.labels])
		var shown: Array = lay.faces.map(func(el): return str(el.p))
		var read: Array = crowd.map(func(n): return str(n.id))
		shown.sort()
		read.sort()
		check(shown == read and lay.faces.all(func(el): return el.field == ("pick:" + str(el.p) if yes else "")), "and shows who it read, %s" % ("to pick the Minion from" if yes else "with nothing to pick"))
		var why: Array = Whys._report_why_pair(Live.view(g), lay.card, good[0].id, dv.id)
		check(("sensed a Minion" if yes else "sensed no Minion") in why[0] and why[0].begins_with("my own") and why[1].begins_with("the Diviner"), "and as a reason it reads: %s" % why[0])
	await _night_watch(g, found.wm, good)
	_pressed(g, found.wm, dv)
	_dark_line()
	_done()

func _add(g, n, e: Dictionary) -> Dictionary:
	g.w._add_info(n, e)
	return g.board[GameBoard.add_card(g, Mind.info_fact(g.w, n, n.info_log[-1])) - 1]

## The card's labels and faces in the Workshop.
func _layout(g, card: Dictionary) -> Dictionary:
	var editor = Editor.new()
	editor.g = g
	root.add_child(editor)
	await process_frame
	editor.add_evidence(int(card.n))
	var id: String = Live.Evidence.normalize_card(card).id
	var lay: Dictionary = editor.canvas.CardLayout.evidence_layout(editor.canvas, "e:" + id)
	var report: Dictionary = editor._report(id)
	editor.queue_free()
	await process_frame
	return {"card": report, "labels": lay.els.filter(func(el): return el.t == "label").map(func(el): return el.text), "faces": lay.els.filter(func(el): return el.t == "face")}

## Whether a case resting on this card alone can be judged.
func _judged(g, card: Dictionary, target: String) -> Dictionary:
	var board = Canvas.new(Live.view(g))
	var root_id: String = board.selected
	board.nodes[root_id].conclusion = {"type": "evil", "target": target, "at": board.view.alignment_epoch}
	board.connect_cards("e:" + str(Live.Evidence.normalize_card(card).id), root_id)
	return Live.test_juror(g, board.compile(root_id))

func _night_watch(g, wm, good: Array) -> void:
	var w = g.w
	Seeds.inject_claim(wm, "nightwatch")
	var today: int = w.day
	var now: int = w.phase
	var other = good.filter(func(n): return n != wm)[0]
	for out in [true, false]:
		# The night before is told again with its walkers set by hand: who is out is the town's choice; the reading is its own gift's.
		w.day = today - 1
		w.phase = C.NIGHT
		w.changeling_id = ""
		w.changeling_face = ""
		w.night_walkers = [{"id": other.id, "block": "market", "path": ["market"], "why": "test"}] if out else []
		wm.history[w.time_key(w.day, C.NIGHT)] = "night:market"
		wm.info_log = wm.info_log.filter(func(x): return int(x.day) != w.day)
		var e: Dictionary = C.role_def("nightwatch").generate_reading(w, wm, {"watch_block": "market"}, Mind)
		check(e.get("data", {}).get("out") == out, "a Night Watch's reading: %s" % e.get("text", ""))
		w._add_info(wm, e)
		w.day = today
		w.phase = now
		if out:
			_withholds(w, wm)
		var card: Dictionary = g.board[GameBoard.add_card(g, Mind.info_fact(w, wm, wm.info_log[-1])) - 1]
		var marks: Array = CardModel.place_markers(card)
		var lay: Dictionary = await _layout(g, card)
		var night: int = int(CardModel.when(card, -1, -1).get("day", -1))
		var verdict: Dictionary = _judged(g, card, e.data.who)
		check(int(lay.card.get("night", -1)) == today - 1 and night == today - 1 and verdict.get("ready", false), "its card is of that night, and can be judged (%s)" % [verdict.get("category", verdict.get("issues", ""))])
		var there: bool = MurderTag.near_murder(w, card, {night: ["market"]})
		check(e.data.who in CardModel.about(card), "the card is about whoever it names")
		if out:
			check(marks.size() == 1 and marks[0].who == other.id and marks[0].block == "market", "someone it saw out is placed there on the board")
			check("Why were they out?" in lay.labels and lay.faces.size() == 1 and lay.faces[0].p == other.id and lay.faces[0].field != "", "its card asks why they were out, as a sighting's does")
			check(there, "and it's tagged near a murder there")
		else:
			check(marks.is_empty() and not there, "someone it didn't see is placed nowhere, with no murder tag")
			check("Not seen out that night" in lay.labels and lay.faces.size() == 1 and lay.faces[0].p == e.data.who and lay.faces[0].field == "", "its card says so, with nothing to pick")

## Asked where it was, before it has told its reading: where, then its own refusal to name anyone.
func _withholds(w, wm) -> void:
	var said: Array = Mind.answer_night(w, wm, w.day - 1).lines.map(func(l): return str(l.text) if l is Dictionary else str(l))
	var line: String = Dialogue.voice_line(wm.id, "nightwatch_withhold", "")
	check(line != "" and said.any(func(t): return line in t), "asked about the night, it holds the name back in its own words: %s" % [said])

## Pressed twice about a night it has accounted for, a Night Watch uses its voice's Night Watch answers, not the plain stand-in.
func _pressed(g, wm, seer) -> void:
	var w = g.w
	var night: int = w.day - 1
	var sight: Dictionary = {"kind": "sighting", "source": seer.id, "subject": [wm.id], "block": "market", "day": night, "phase": C.NIGHT, "text": "Saw %s out" % wm.name}
	for key in ["pressed_nightwatch_night", "pressed_nightwatch_night_alt"]:
		var said: Array = Mind.press(w, wm, sight).lines.map(func(l): return str(l.text) if l is Dictionary else str(l))
		# The voice's line up to where it names the night, which the answer words for itself.
		var start: String = Dialogue.voice_line(wm.id, key, "", {"block": C.block_name("market"), "when": "|"}).get_slice("|", 0)
		check(start != "" and said.any(func(t): return start in t), "%s: \"%s\" in %s" % [key, start, said])

## The end-of-game line, on real nights the Vindictus hid: a Minion hanged that day, and a Marked soul.
func _dark_line() -> void:
	for marked in [false, true]:
		var script := func():
			var sc = ScriptDef.default_script()
			sc.demons = ["vindictus"]
			return sc
		var f: Dictionary = Seeds.search_deal(func(g):
			var w = g.w
			var ones: Array = w.living_good().filter(func(m): return not m.role in ["martyr", "veteran"]) if marked \
				else w.evil_team().filter(func(m): return m.id != w.demon_id and m.role in ["changeling", "maniac"])
			return {} if ones.is_empty() else {"hanged": ones[0]}, 10, Seeds.SEEDS_FROM, 60, script)
		check(not f.is_empty(), "a town with the Vindictus and %s to hang" % ("a good soul" if marked else "a Minion"))
		if f.is_empty():
			continue
		var w = f.g.w
		w.day = 2
		w.phase = C.EVENING
		check(not ("Vindictus hid" in GameScreens._grimoire(f.g)), "no word of a hidden night where there was none")
		if marked:
			f.hanged.secret_mod = "marked"   # injected: the deal has one burden, and not always this one
		w.execute(f.hanged.id, {"by": "player"})
		for i in range(60):   # the Storyteller decides whether a Marked soul seemed a Minion: ask until it does
			if not w.is_dark(2):
				w._settle_dark()
		var why: String = "%s, who was Marked, had been hanged that day and seemed a Minion" if marked else "%s, a Minion, had been hanged that day"
		var line: String = "Night 2: %s, so the Vindictus hid the whole town. Nobody could be seen out." % (why % f.hanged.name)
		check(line in GameScreens._grimoire(f.g), "the end of the game tells of it: %s" % line)

func _done() -> void:
	print("Experimental role cards: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
