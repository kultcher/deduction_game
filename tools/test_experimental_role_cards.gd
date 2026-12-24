## How the experimental roles look to the player (Michael, Dec 24): the Diviner's card on the Workshop and the board,
## and the end-of-game line about a night the Vindictus hid everyone.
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
	s.town = s.town.map(func(r): return "diviner" if r == "dowser" else r)
	s.forced = ["diviner"]
	return s

func _run() -> void:
	for r in ["diviner", "wakeman", "vindictus"]:
		check(ResourceLoader.exists("res://assets/ui/roles/%s.png" % r), "%s has an icon of its own" % r)
	var found: Dictionary = Seeds.search(1, func(g):
		var dv = g.w.living_with_role("diviner")
		return {"dv": dv} if dv != null and dv.secret_mod == "" and not dv.gift_broken() else {}, 10, 1, 60, dealt_from)
	check(not found.is_empty(), "a 10-person town with a sound Diviner")
	if found.is_empty():
		_done()
		return
	var g = found.g
	var w = g.w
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
		w._add_info(dv, e)
		var number: int = GameBoard.add_card(g, Mind.info_fact(w, dv, dv.info_log[-1]))
		var marks: Array = CardModel.place_markers(g.board[number - 1])
		check(marks.size() == 1 and marks[0].who == dv.id and marks[0].mark == "dowser" and marks[0].block == e.data.block, "the board has one mark for it, on the Diviner")
		var editor = Editor.new()
		editor.g = g
		root.add_child(editor)
		await process_frame
		editor.add_evidence(number)
		var node_id: String = "e:" + str(Live.Evidence.normalize_card(g.board[number - 1]).id)
		var lay: Dictionary = editor.canvas.CardLayout.evidence_layout(editor.canvas, node_id)
		var labels: Array = lay.els.filter(func(el): return el.t == "label").map(func(el): return el.text)
		var faces: Array = lay.els.filter(func(el): return el.t == "face")
		check(("A Minion among them" if yes else "No Minion among them") in labels, "the Workshop card says so: %s" % [labels])
		var shown: Array = faces.map(func(el): return str(el.p))
		var read: Array = crowd.map(func(n): return str(n.id))
		shown.sort()
		read.sort()
		check(shown == read and faces.all(func(el): return el.field == ""), "and shows who it read, with nothing to pick")
		editor.queue_free()
		await process_frame
	# Injected: the Vindictus isn't on this script, so its night is logged by hand, as the night's start logs it.
	check(not ("Vindictus hid" in GameScreens._grimoire(g)), "no word of a hidden night where there was none")
	w.dlog.add("dark_night", w.demon_id, minion.id, {"hanged": minion.id, "marked": false})
	w.dlog.add("dark_night", w.demon_id, good[0].id, {"hanged": good[0].id, "marked": true})
	var told: String = GameScreens._grimoire(g)
	check("%s, a Minion, had been hanged that day, so the Vindictus hid the whole town." % minion.name in told, "the end of the game tells of a night hidden for a Minion")
	check("%s, who was Marked, had been hanged that day and seemed a Minion, so the Vindictus" % good[0].name in told, "and for a Marked soul")
	_done()

func _done() -> void:
	print("Experimental role cards: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
