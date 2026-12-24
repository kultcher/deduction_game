## Which unmade choices on a case's cards would count (game/case_choices.gd; Michael, Dec 23): the Workshop's gold
## outline. On playtest 84166 as it stood on Day 4 (tools/fixtures/frozen_town.gd), where Nisha had told the town of
## an Unrequited love, and on a real deal whose player holds a Psychologist's pair of statements.
##   godot --headless --path . --script res://tools/test_case_choices.gd
extends SceneTree
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Canvas = preload("res://workshop/canvas_model.gd")
const Choices = preload("res://game/case_choices.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	_outings()
	_psychologist()
	print("Case choices: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _case(view: Dictionary, target: String, cards: Array) -> Array:
	var model = Canvas.new(view)
	model.contradiction_links = true
	model.marked_answers = false
	var root: String = model.add_premise(target, "evil", Vector2.ZERO)
	for c in cards:
		var why: String = model.connect_cards("e:" + c.id, root)
		check(why == "", "the card links into the case %s" % why)
	return [model, root]

func _outings() -> void:
	var g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_day4.town")).g
	var view: Dictionary = Live.view(g)
	var night: Array = view.cards.filter(func(c): return c.kind == "sighting" and int(c.night) == 1)
	var nisha: Array = night.filter(func(c): return c.source == "player" and "nisha" in c.subjects)
	var jory: Array = night.filter(func(c): return c.source == "odette" and c.subject == "jory")
	check(nisha.size() == 1 and jory.size() == 1, "the board holds the player's lookout on Nisha and Odette's sighting of Jory")
	if nisha.is_empty() or jory.is_empty():
		return
	var made: Array = _case(view, "nisha", nisha)
	var before: String = JSON.stringify(made[0].export_data())
	made[0].auto_cards = ["a note of its own"]
	var found: Dictionary = Choices.that_count(g, made[0], made[1])
	check(found == {"e:" + nisha[0].id: ["why:nisha"]}, "why Nisha was out would count: Nisha's love could explain it (%s)" % [found])
	check(JSON.stringify(made[0].export_data()) == before and made[0].auto_cards == ["a note of its own"], "trying the choices leaves the canvas as it was")
	var love: Array = Choices.outing_claims(view, "nisha", 1)
	check(not love.is_empty() and love.all(func(c): return c.kind == "secret_claim"), "Nisha's Executor claim isn't offered: that gift never walks (%s)" % [love.map(func(c): return c.kind)])
	made[0].nodes["e:" + nisha[0].id].reasons["nisha:1"] = "evil"
	check(Choices.that_count(g, made[0], made[1]).is_empty(), "once it's answered, nothing is left to choose")
	# Jory claimed the Night Watch before the town, so the judge weighs that whether or not the player cites it.
	made = _case(view, "jory", jory)
	check(Choices.outing_claims(view, "jory", 1).size() == 1 and Choices.that_count(g, made[0], made[1]).is_empty(), "why Jory was out wouldn't: the claim that explains it is public already")
	# A reading of "one of these two" only records what the player thinks.
	var pair: Array = view.cards.filter(func(c): return c.kind == "report" and c.role == "archivist")
	made = _case(view, "agnes", pair)
	check(Choices.that_count(g, made[0], made[1]).is_empty(), "nor would picking who a reading means")

static func _script():
	var sc = ScriptDef.default_script()
	sc.forced = ["psychologist"]
	return sc

## A Psychologist's pair on the player's board, with both statements it speaks of.
static func _pair(g) -> Dictionary:
	var view: Dictionary = Live.view(g)
	for c in view.cards:
		if c.kind == "report" and c.role == "psychologist" and str(c.data.get("mode", "")) == "pair":
			var said: Array = c.data.statements.map(func(s): return view.cards.filter(func(x): return x.id == s.get("fact_id", "")))
			if said.all(func(s): return not s.is_empty()):
				return {"card": c.id, "said": said.map(func(s): return s[0].id)}
	return {}

func _psychologist() -> void:
	var found: Dictionary = Seeds.search(3, _pair, 7, 100001, 120, _script)
	check(not found.is_empty(), "found a deal whose player holds a Psychologist's pair and both statements")
	if found.is_empty():
		return
	print("  seed %d" % found.seed)
	var view: Dictionary = Live.view(found.g)
	var by := func(id): return view.cards.filter(func(c): return c.id == id)[0]
	var card: Dictionary = by.call(found.card)
	var made: Array = _case(view, str(card.data.statements[0].source), [card, by.call(found.said[0]), by.call(found.said[1])])
	var id: String = "e:" + str(card.id)
	var fields := func() -> Array:
		var got: Array = []
		for choice in Choices._unmade(made[0], id):
			got.append_array(choice.fields)
		return got
	check(fields.call() == ["psych_pick:0", "psych_pick:1", "psych_pick:both"], "which statement was false is tried")
	# Neither the badge nor the town reads the pick today (measured on three deals, Dec 24): the pair is weighed
	# by who's likelier to have lied (F25), answered or not. If this fails because it has come to count, good:
	# the outline has picked it up, so turn the check round.
	check(not Choices.that_count(found.g, made[0], made[1]).has(id), "but it changes no grade, so it isn't asked for")
	made[0].nodes[id].answers[card.id] = {"false_slot": "0"}
	check(fields.call().all(func(f): return str(f).begins_with("psych_why:")), "once it's picked, only the reason is left to try (%s)" % [fields.call()])
	made[0].nodes[id].answers[card.id] = {"false_slot": "0", "false_reason": "lying"}
	check(fields.call().is_empty(), "and with that given, nothing is")
