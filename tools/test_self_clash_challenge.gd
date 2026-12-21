## A lie call against one of a speaker's own clashing statements (Michael, Dec 21; playtest 73956:
## Bartholomew counted nobody out, then said he saw Merrin out on his duty that night, and the
## player called the count a lie with no grounds cited).
## - The speaker's own statements as grounds: the clash stands. The "which side is wrong" trust
##   contest isn't run (it weighed the teller against itself and cancelled to nothing).
## - A lie call with no grounds takes the speaker's other statements in the case as its grounds.
## - Someone else's statement as grounds still goes through the contest, as before.
##   godot --headless --path . --script res://tools/test_self_clash_challenge.gd
extends SceneTree

const GameBoard = preload("res://game/game_board.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Live = preload("res://game/workshop_canvas.gd")
const CanvasModel = preload("res://workshop/canvas_model.gd")
const Solver = preload("res://workshop/solver.gd")
const C = preload("res://sim/content.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	var f: Dictionary = _deal()
	check(not f.is_empty(), "(fixture) a 10-NPC deal with a good Lamplighter and a good witness")
	if f.is_empty():
		_done()
		return
	var g = f.g
	var lamp = f.lamp
	var out_one = f.subject
	var block: String = "market" if out_one.home_block != "market" else "docks"
	# In play the pair comes from an evil bluffer (73956: the Demon bluffing Lamplighter); it's
	# handed to the fixture's Lamplighter because the judge reads only the cards.
	var seen: int = GameBoard.add_card(g, {"kind": "sighting", "subject": [out_one.id], "block": block, "source": lamp.id, "day": 1, "phase": C.NIGHT, "text": "L saw X out (own)"})
	var count0: int = GameBoard.add_card(g, {"kind": "info", "source": lamp.id, "role": "lamplighter", "day": 1, "phase": C.NIGHT, "data": {"count": 0}, "text": "L: nobody out (own)"})
	var count1: int = GameBoard.add_card(g, {"kind": "info", "source": lamp.id, "role": "lamplighter", "day": 1, "phase": C.NIGHT, "data": {"count": 1}, "text": "L: 1 other out (own)"})
	var other: int = GameBoard.add_card(g, {"kind": "sighting", "subject": [out_one.id], "block": block, "source": f.witness.id, "day": 1, "phase": C.NIGHT, "text": "W saw X out"})

	# 73956 as filed: the count called a lie, no grounds cited, the teller's own sighting in the case.
	var bare: Dictionary = _lie_call(g, lamp.id, [seen, count0], count0, [])
	check(bare.get("kind", "") in ["pressed", "self"], "a grounds-free lie call takes the teller's own sighting as grounds: the clash stands (%s)" % bare.get("kind", "?"))
	# The same, with the sighting cited.
	var cited: Dictionary = _lie_call(g, lamp.id, [seen, count0], count0, [seen])
	check(cited.get("kind", "") in ["pressed", "self"], "the teller's own sighting cited against its count: the clash stands, not a draw against itself (%s)" % cited.get("kind", "?"))
	check(bare.get("kind", "") == cited.get("kind", ""), "cited or not, the same verdict (%s, %s)" % [bare.get("kind", "?"), cited.get("kind", "?")])
	# A count that fits the teller's sighting: nothing to clash with, so still no verdict.
	var fits: Dictionary = _lie_call(g, lamp.id, [seen, count1], count1, [])
	check(fits.get("kind", "") == "bare", "a grounds-free lie call on a count that fits the teller's own sighting finds nothing (%s)" % fits.get("kind", "?"))
	# The teller's own sighting and another witness's cited together: the teller's own words still
	# carry the clash (Codex on #1208).
	var mixed: Dictionary = _lie_call(g, lamp.id, [seen, other, count0], count0, [seen, other])
	check(mixed.get("kind", "") in ["pressed", "self"], "the teller's own sighting cited beside another witness's keeps the self-clash (%s)" % mixed.get("kind", "?"))
	# The judge's own reading of the case (shape_reading, the test tool) keeps a lie-called reading
	# in, as the badge does: the clash still counts (Michael, Dec 21). It used to set it aside.
	var plain_v: Dictionary = _case(g, lamp.id, "suspicious", [seen, count0])
	var lied_v: Dictionary = plain_v.duplicate(true)
	for c in [lied_v] + lied_v.get("arguments", []).map(func(a): return a.case):
		c["reading_challenges"] = {_card_id(g, count0): {"mode": "lying", "supports": []}}
	var plain_s: Dictionary = Live.shape_reading(g, plain_v)
	var lied_s: Dictionary = Live.shape_reading(g, lied_v)
	check(plain_s.get("ready", false) and lied_s.get("ready", false) and is_equal_approx(float(plain_s.lr), float(lied_s.lr)),
		"the judge's reading keeps the lie-called count: x%.2f with the call, x%.2f without" % [float(lied_s.get("lr", 0.0)), float(plain_s.get("lr", 0.0))])
	# Someone else's sighting as grounds isn't a self-clash: it could be the lie instead (Lantern
	# on #346), so it's weighed as before.
	var witness: Dictionary = _lie_call(g, lamp.id, [other, count0], count0, [other])
	check(witness.get("kind", "") != "self", "another witness's sighting against the count isn't the teller's own clash (%s)" % witness.get("kind", "?"))
	_done()


## The lie call's outcome for the Test juror's listener (the words on the board): `nums` are the
## case's board cards, `on` the count called a lie, `supports` the cards cited as grounds.
func _lie_call(g, target: String, nums: Array, on: int, supports: Array) -> Dictionary:
	var value: Dictionary = _case(g, target, "suspicious", nums)
	var on_id: String = _card_id(g, on)
	var ch: Dictionary = {"mode": "lying", "supports": supports.map(func(n): return _card_id(g, n))}
	for c in [value] + value.get("arguments", []).map(func(a): return a.case):
		c["reading_challenges"] = {on_id: ch.duplicate(true)}
	var r: Dictionary = Live.listener_reading(g, value)
	for o in r.get("challenges", []):
		if str(o.get("reading", "")) == on_id:
			return o
	return {}


func _card_id(g, n: int) -> String:
	var view: Dictionary = Live.view(g)
	var text: String = str(g.board[n - 1].text)
	for c in view.cards:
		if str(c.get("text", "")) == text:
			return str(c.id)
	return ""


func _case(g, target: String, type: String, nums: Array) -> Dictionary:
	var view: Dictionary = Live.view(g)
	var model = CanvasModel.new(view)
	model.contradiction_links = true
	model.marked_answers = false
	var texts: Array = nums.map(func(n): return str(g.board[n - 1].text))
	var p: String = model.add_premise(target, type, Vector2(0, 0))
	for id in model.nodes:
		var nd = model.nodes[id]
		if nd.kind == "evidence" and str(Solver.card_by_id(view, nd.card).get("text", "")) in texts:
			model.connect_cards(id, p)
	return model.compile(p)


## A 10-NPC deal with a living good Lamplighter, a subject (the Demon) and a good witness, off the
## Changeling (a glimpse could otherwise be a stolen face, which isn't what this suite is about).
## Found with FixtureSeeds.search_deal: a setup-only search for the cast (CLAUDE.md, Tests).
func _deal() -> Dictionary:
	var no_changeling := func():
		var sc = load("res://sim/script_def.gd").default_script()
		sc.minions.erase("changeling")
		sc.forced = sc.forced.filter(func(r): return r != "changeling")
		return sc
	var found: Dictionary = FixtureSeeds.search_deal(func(g) -> Dictionary:
		var lamps: Array = g.w.living_good().filter(func(n): return n.role == "lamplighter")
		if lamps.is_empty():
			return {}
		return {"lamp": lamps[0], "witness": g.w.living_good().filter(func(n): return n != lamps[0])[0], "subject": g.w.by_id[g.w.demon_id]}, 10, FixtureSeeds.SEEDS_FROM, FixtureSeeds.SEEDS_COUNT, no_changeling)
	if not found.is_empty():
		found.g.w.day = 3
	return found


func _done() -> void:
	print("Self-clash lie calls: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
