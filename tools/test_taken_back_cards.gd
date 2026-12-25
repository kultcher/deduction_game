## The player's cards when someone takes a claim back (ui/taken_back.gd; docs/design/good_lies.md, section 4; Michael, Dec 24): the old
## claim and the readings told as it stay, marked, on the board, in the lists and in the profile; the new claim and everyone else's
## cards aren't marked; and the card for taking it back is labelled and filed with the claims.
## A real deal found by evil's own bluffs. The claim, and taking it back, are made here; when evil does it is tools/test_take_back.gd's business.
##   godot --headless --path . --script res://tools/test_taken_back_cards.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Evil = preload("res://sim/evil.gd")
const TakeBack = preload("res://sim/take_back.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const GameBoard = preload("res://game/game_board.gd")
const CardModel = preload("res://game/card_model.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const CardList = preload("res://ui/card_list.gd")
const TakenBack = preload("res://ui/taken_back.gd")
const BoardIcons = preload("res://ui/board_icons.gd")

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
	var f: Dictionary = FixtureSeeds.search_deal(func(g):
		var w = g.w
		var spare: Array = w.bluffs.filter(func(r): return not r in w.evil_plan.bluffs.values())
		for m in w.evil_team():
			if str(w.evil_plan.bluffs.get(m.id, "")) in ["archivist", "clerk", "surveyor", "rumormonger", "seer", "dowser"] and not spare.is_empty():
				return {"m": m, "was": str(w.evil_plan.bluffs[m.id]), "spare": spare[0]}
		return {}, 10, FixtureSeeds.SEEDS_FROM, 300)
	check(not f.is_empty(), "someone evil with a bluff that has a reading, and a spare gift (setup only)")
	if f.is_empty():
		_done()
		return
	var g = f.g
	var w = g.w
	var m = f.m
	w.good_lies = true
	w.day = 2
	w.phase = C.EVENING
	w.meeting = {"nominated": [], "block": "", "accusations": []}
	Evil.backfill_start_reading(w, m, f.was)
	var told: Array = []
	MindMeeting._go_public(w, m, [], told, true, true, true)
	GameBoard._facts(g, told)
	# Somebody else's claim to the same gift stands.
	var other = w.living_good()[0]
	GameBoard.add_card(g, {"kind": "claim", "source": other.id, "subject": [other.id], "role": f.was, "day": 2, "phase": C.EVENING, "text": "%s claims to be the %s." % [other.name, C.role_name(f.was)]})
	var old: Array = g.board.filter(func(c): return c.get("source", "") == m.id and c.get("role", "") == f.was)
	check(old.any(func(c): return c.kind == "claim") and old.any(func(c): return c.kind == "info"), "the player holds its claim and a reading (%s)" % [old.map(func(c): return c.kind)])
	check(old.all(func(c): return TakenBack.day_of(w, c) == 0 and not "taken back" in CardList.line_for(c, w)), "nothing is marked while it stands")

	w.day = 3
	var facts: Array = []
	TakeBack.take_back(w, m, f.spare, "seen out", [], facts)
	GameBoard._facts(g, facts)
	check(old.all(func(c): return TakenBack.day_of(w, c) == 3 and CardList.line_for(c, w).ends_with("(taken back on day 3)")), "both are marked in the lists (%s)" % CardList.line_for(old[0], w))
	check(g.board.filter(func(c): return c.get("source", "") == other.id).all(func(c): return TakenBack.day_of(w, c) == 0), "someone else's claim to that gift isn't")
	var fresh: Array = g.board.filter(func(c): return c.get("source", "") == m.id and c.get("role", "") == f.spare)
	check(fresh.any(func(c): return c.kind == "claim") and fresh.all(func(c): return TakenBack.day_of(w, c) == 0), "nor its new claim")
	check(old.all(func(c): return not c.has("withdrawn")), "and nothing is written on the cards themselves")

	var act: Dictionary = g.board.filter(func(c): return c.kind == TakeBack.KIND)[0]
	check("Claim taken back · " in CardList.line_for(act, w) and TakenBack.day_of(w, act) == 0, "the act has a label of its own (%s)" % CardList.line_for(act, w))
	check(CardModel.view_of(act) == "statements" and CardModel.FILED_UNDER.get(act.kind, "") == "claim" and act.kind in CardModel.VIEW_KINDS.all, "it's a statement, and the claim filter shows it")
	check(BoardIcons.kind_for(act) == "statement", "with the statements' icon")

	# On screen.
	var cv = load("res://ui/case_view.gd").new()
	cv.workshop_execute = func(_cmd, _prog): pass
	cv.theme = load("res://ui/theme.gd").make()
	root.add_child(cv)
	cv.build(load("res://ui/theme.gd").serif())
	for i in 3:
		await process_frame
	cv.set_game(g)
	for i in 3:
		await process_frame
	check(old.all(func(c): return cv.board._badges(c, c.n).any(func(b): return b[0] == "taken back")) and not cv.board._badges(act, act.n).any(func(b): return b[0] == "taken back"), "the board tags the old cards")
	cv.profile.show_person(m.id)
	cv.profile.tab = 1
	cv.profile.refresh()
	for i in 3:
		await process_frame
	var page: String = cv.profile.body.get_parsed_text()
	check(page.count("(taken back on day 3)") == old.size() and "takes back their claim" in page, "the profile's claims say so, and list the act")
	_done()

func _done() -> void:
	print("Taken-back cards: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
