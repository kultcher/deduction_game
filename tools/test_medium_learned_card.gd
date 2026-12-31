## What a Medium learned the dead never told (their gift, or a Burden) in the Workshop and on profiles: the card has the Medium's name and the
## gift's or Burden's icon, and the profiles of the dead, and of whoever an Unrequited loved, list it with who said so (Michael, Dec 30 and 31;
## docs/roles/medium.md, Part 3, row 5).
##   godot --headless --path . --script res://tools/test_medium_learned_card.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const C = preload("res://sim/content.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const GameBoard = preload("res://game/game_board.gd")
const Screens = preload("res://game/game_screens.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Editor = preload("res://ui/live_case_workshop.gd")
const Layout = preload("res://ui/workshop_card_layout.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var found: Dictionary = Seeds.search(3, func(g):
		var med = g.w.living_with_role("medium")
		var dead: Array = g.w.npcs.filter(func(m): return not m.is_evil() and m.death_cause == "demon" and m.death_day <= 1)   # so dead by the second night
		var loved: Array = g.w.living_good().filter(func(m): return m != med)
		return {"med": med, "dead": dead[0], "loved": loved[0]} if med != null and not med.is_evil() and not dead.is_empty() and not loved.is_empty() else {}, 7,
		Seeds.SEEDS_FROM, 30, func():
			var s = ScriptDef.default_script()
			s.forced = ["medium"]
			return s, func(g): return g.w.npcs.any(func(m): return m.role == "medium" and not m.is_evil()))
	check(not found.is_empty(), "a town with a good Medium alive on the third day, and a good person the Demon killed (setup only)")
	if not found.is_empty():
		await _cards(found.g, found.med, found.dead, found.loved)
	print("What a Medium learned: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## What's learned is given by hand, to look at the card and the profiles alone; the Medium's reading is made as the game makes it.
func _cards(g, med, dead, loved) -> void:
	var w = g.w
	var rd = C.role_def("medium")
	var numbers: Array = []
	var items: Array = [{"type": "gift", "role": dead.role}, {"type": "burden", "secret": "marked"}, {"type": "burden", "secret": "unrequited", "beloved": loved.id},
		{"type": "home", "night": 0}]
	for i in range(items.size()):
		var e: Dictionary = {"day": 2, "role": "medium", "true": true, "shared": false,
			"data": {"dead": dead.id, "item": items[i]}, "text": rd.medium_text(w, dead, items[i])}
		numbers.append(GameBoard.add_card(g, MindMeeting.info_fact(w, med, e)))

	var by: Callable = func(i: int) -> String: return "(#%d: %s's Medium reading, night 2)" % [numbers[i], med.name]
	var theirs: Callable = func(x: String) -> bool: return "Medium reading" in x   # the town's other readings are listed too
	var of_dead: Array = Screens.named_in(g, dead.id).filter(theirs)
	check(of_dead == ["the %s %s" % [C.role_name(dead.role), by.call(0)], "Marked %s" % by.call(1), "loved %s (Unrequited) %s" % [loved.name, by.call(2)]],
		"the dead's profile lists each, and who said so: %s" % [of_dead])
	var of_loved: Array = Screens.named_in(g, loved.id).filter(theirs)
	check(of_loved == ["%s loved them (Unrequited) %s" % [dead.name, by.call(2)]], "and so does the profile of the one they loved: %s" % [of_loved])
	check(not Screens.named_in(g, med.id).any(theirs), "not the Medium's own")

	for card in Live.view(g).cards.filter(func(x): return x.has("medium_learned")):
		check(not card.unweighable and card.support_note == "" and card.kind == "report", "the town can judge \"%s\", so a case can use it %s" % [card.short, card.support_note])
	var ed = Editor.new()
	ed.g = g
	root.add_child(ed)
	for _i in range(3):
		await process_frame
	var want: Array = [dead.role, "marked", "unrequited", ""]
	for i in range(items.size()):
		var id: String = ed.add_evidence(numbers[i], false)
		check(id != "", "the card can be brought into a case")
		if id == "":
			continue
		var lay: Dictionary = Layout.evidence_layout(ed.canvas, id)
		check(lay.icon == want[i] and (lay.indent > 0.0) == (want[i] != ""), "its icon: %s" % [lay.icon if lay.icon != "" else "none, for that they were home"])
		if want[i] != "":
			check(ResourceLoader.exists("res://assets/ui/roles/%s.png" % lay.icon), "which there's a picture for")
			check(ed.canvas.model.title(id) == "Medium", "it's called the Medium's: %s" % ed.canvas.model.title(id))
			var said: String = " ".join(PackedStringArray(lay.text))
			check(said == rd.short_text({"dead": dead.id, "item": items[i]}, "", func(x): return w.by_id[x].name), "in Michael's short words: %s" % said)
	ed.queue_free()
