## Tests for the case-board card model, board layout, shared filter state and theme.
##   godot --headless --path . --script res://tools/test_board.gd
extends SceneTree

const GameBoard = preload("res://game/game_board.gd")
const Game = preload("res://game/game.gd")
const GameMeeting = preload("res://game/game_meeting.gd")
const C = preload("res://sim/content.gd")
const CardModel = preload("res://game/card_model.gd")
const BoardModel = preload("res://game/board_model.gd")
const CaseState = preload("res://ui/case_state.gd")
const UITheme = preload("res://ui/theme.gd")
const CardList = preload("res://ui/card_list.gd")
const Mind = preload("res://sim/mind.gd")
const Psychologist = preload("res://sim/roles/psychologist.gd")
const BoardView = preload("res://ui/board_view.gd")

var fails = 0

func _init() -> void:
	_test_canonical_time()
	_test_merge_disclosures()
	_test_gossip_upgrade_clears_rumour_flags()
	_test_psychologist_day_role_summary()
	_test_revision_labels()
	_test_dated_observations_and_public_confidence()
	_test_views_and_markers()
	_test_layout_rows()
	_test_meeting_column()
	_test_folded_nominations()
	_test_crowd_extras()
	_test_selected_row_order()
	_test_layout_real_game()
	_test_state_filters()
	_test_theme_fallback()
	_test_private_scope_hook()
	_test_convo_pairs_share_a_line()
	print("FAILURES: %d" % fails)
	quit()

func _game(sd: int):
	var g = Game.new()
	g.log_dir = "user://test_logs"
	g.new_case(sd)
	return g

func _ctx(g, rows_by: String = "place") -> Dictionary:
	return {"day": g.w.day, "phase": GameBoard._phase_now(g), "rows_by": rows_by,
		"people": g.w.npcs.map(func(n): return {"id": n.id, "name": n.name, "alive": n.alive}), "blocks": C.BLOCKS.keys()}

## A reading about night 1, heard on day 3, sits at N1; a claim sits where it was said.
func _test_canonical_time() -> void:
	var g = _game(8101)
	var w = g.w
	var a = w.npcs[0]
	var b = w.npcs[1]
	w.day = 3
	w.phase = C.AFTERNOON
	var n1 = GameBoard.add_card(g, {"kind": "info", "role": "seer", "day": 1, "source": a.id, "data": {"pair": [b.id, a.id], "yes": true}, "text": "seer n1"})
	var n2 = GameBoard.add_card(g, {"kind": "claim", "subject": [a.id], "role": "seer", "source": a.id, "text": "claim"})
	var n3 = GameBoard.add_card(g, {"kind": "death", "subject": [b.id], "night": 2, "source": "player", "text": "death"})
	var c1: Dictionary = g.board[n1 - 1]
	var c2: Dictionary = g.board[n2 - 1]
	var c3: Dictionary = g.board[n3 - 1]
	print("reading when %s learned %s; claim when %s; death when %s" % [CardModel.time_label(c1["when"]), c1["learned"][0], CardModel.time_label(c2["when"]), CardModel.time_label(c3["when"])])
	_check(c1["when"] == {"day": 1, "phase": C.NIGHT} and c1["learned"][0]["day"] == 3, "a reading sits at the night it's about, and remembers when you heard it")
	_check(c2["when"] == {"day": 3, "phase": C.AFTERNOON}, "a claim sits where it was said")
	_check(c3["when"] == {"day": 2, "phase": C.NIGHT}, "a death sits at its night")

## Told privately, then announced at the meeting: one card, two disclosures.
func _test_merge_disclosures() -> void:
	var g = _game(8102)
	var w = g.w
	var a = w.npcs[0]
	var b = w.npcs[1]
	w.day = 1
	w.phase = C.MORNING
	var n1 = GameBoard.add_card(g, {"kind": "claim", "subject": [a.id], "role": "seer", "source": a.id, "text": "%s tells you they're the Seer." % a.name})
	w.day = 2
	w.phase = C.AFTERNOON
	var n2 = GameBoard.add_card(g, {"kind": "claim", "subject": [a.id], "role": "seer", "source": a.id, "via": b.id, "private": true, "text": "Via %s: %s privately claims to be the Seer." % [b.name, a.name]})
	w.phase = C.EVENING
	g.state = "meeting"
	var n3 = GameBoard.add_card(g, {"kind": "claim", "subject": [a.id], "role": "seer", "source": a.id, "text": "%s publicly claims to be the Seer." % a.name})
	g.state = "day"
	var n4 = GameBoard.add_card(g, {"kind": "claim", "subject": [a.id], "role": "warden", "source": a.id, "text": "%s claims Warden." % a.name})
	var ls: Array = g.board[n1 - 1]["learned"]
	print("cards %d %d %d %d; disclosures: %s" % [n1, n2, n3, n4, ls])
	_check(n1 == n2 and n2 == n3, "the same claim heard three ways is one card")
	_check(ls.size() == 3 and ls[1]["via"] == b.id and ls[2]["public"] and not ls[0]["public"], "each disclosure is recorded: private, relayed, public")
	_check(n4 != n1, "a different claim is its own card")

func _test_views_and_markers() -> void:
	var a = "x"
	var watch = {"kind": "info", "role": "nightwatch", "source": a, "day": 1, "data": {"block": "docks", "who": "p", "out": true}, "text": "w"}
	var saw = {"kind": "sighting", "subject": ["p"], "block": "square", "day": 1, "phase": C.MORNING, "source": "player", "text": "s"}
	var heard = {"kind": "sighting", "subject": ["p"], "block": "hill", "day": 1, "phase": C.NIGHT, "source": "q", "text": "h"}
	_check(CardModel.view_of(watch) == "statements" and CardModel.view_of(saw) == "places", "Night Watch reports are statements; sightings are places")
	var mw: Array = CardModel.place_markers(watch)
	_check(mw.size() == 1 and mw[0]["mark"] == "ability" and mw[0]["who"] == "p" and mw[0]["block"] == "docks", "a Night Watch report also places the one it saw (an ability marker)")
	watch.data.out = false
	_check(CardModel.place_markers(watch).is_empty(), "and somebody it didn't see is placed nowhere")
	_check(CardModel.place_markers(saw)[0]["mark"] == "solid" and CardModel.place_markers(heard)[0]["mark"] == "hollow", "your sightings are solid, reported ones hollow")
	_check(CardModel.shown_in({"kind": "nomination"}) == "statements" and CardModel.view_of({"kind": "deduction"}) == "theory", "votes are statements (Michael, Dec 26); deductions are theories")

## Statements rows are the people a card is about; a nomination and its vote sit on the nominee's row alone.
func _test_layout_rows() -> void:
	var g = _game(8103)
	var w = g.w
	w.day = 2
	w.phase = C.EVENING
	var ids: Array = w.npcs.map(func(n): return n.id)
	var seer = GameBoard.add_card(g, {"kind": "info", "role": "seer", "day": 1, "source": ids[0], "data": {"pair": [ids[1], ids[2]], "yes": true}, "text": "seer"})
	var vote = GameBoard.add_card(g, {"kind": "nomination", "subject": [ids[1], ids[2], ids[3], ids[4], ids[5]], "nominee": ids[1], "nominator": ids[2], "yes": [ids[3], ids[4]], "no": [ids[5]], "player_vote": "no", "day": 2, "phase": C.EVENING, "vote_outcome": "on_block", "source": "player", "text": "vote"})
	var st: Dictionary = BoardModel.layout(g.board, "statements", _ctx(g))
	var rows_seer: Array = st["items"].filter(func(it): return it["card"] == seer).map(func(it): return it["row"])
	print("Seer reading rows: %s at %s" % [rows_seer, st["items"].filter(func(it): return it["card"] == seer).map(func(it): return it["col"])])
	_check(rows_seer.size() == 2 and ids[1] in rows_seer and ids[2] in rows_seer and not (ids[0] in rows_seer), "a reading shows on the rows of the people it names, not the speaker's")
	var where: Array = st["items"].filter(func(it): return it["card"] == vote)
	_check(where.size() == 1 and where[0]["row"] == ids[1] and where[0]["mark"] == "nominated", "a nomination is one card, on the nominee's row (Michael, Dec 26)")
	_check(where[0]["col"] == CardModel.time_key({"day": 2, "phase": CardModel.MEETING}), "in the Meeting column")
	for who in [ids[2], ids[3], ids[5]]:
		var flt = CaseState.new()
		flt.view = "statements"
		flt.people[who] = true
		_check(flt.apply(g).any(func(c): return c["n"] == vote), "and a filter on the nominator or a voter, for or against, still finds it")
	var names := {}
	for n in w.npcs:
		names[n.id] = n.name
	var face: String = CardModel.short_text(g.board[vote - 1], names)
	_check(face == "%s nominated %s: 2 for, 2 against (on the block)" % [names[ids[2]], names[ids[1]]], "the card's face: who nominated whom, for and against (your no counted), and how it stands (%s)" % face)
	g.board[vote - 1]["outcome"] = "hanged"
	face = CardModel.short_text(g.board[vote - 1], names)
	_check(face.ends_with("(hanged)"), "once the meeting closes, how it ended (%s)" % face)
	g.board[vote - 1]["outcome"] = "spared"
	face = CardModel.short_text(g.board[vote - 1], names)
	_check(face.ends_with("(on the block; a Martyr died instead)"), "the Martyr case says what happened, not \"spared\" (%s)" % face)
	g.board[vote - 1]["vote_outcome"] = "struck"
	face = CardModel.short_text(g.board[vote - 1], names)
	_check(face.ends_with(": granted Clemency"), "a Clemency card, though settled as spared, says Clemency, not the Martyr (Codex on #825) (%s)" % face)
	_check(st["cols"][0]["label"] == "N0" and st["cols"][-1]["label"] == "D2 Mtg", "columns run from night 0 to now, the meeting after the evening")

## The Meeting column: what was said before the town, apart from what was said in private that evening. Night's own events
## sit in the night (Michael, Dec 26).
func _test_meeting_column() -> void:
	var g = _game(8103)
	var w = g.w
	w.day = 1
	w.phase = C.EVENING
	var ids: Array = w.npcs.map(func(n): return n.id)
	var quiet: int = GameBoard.add_card(g, {"kind": "claim", "subject": [ids[0]], "role": "seer", "source": ids[0], "text": "private claim"})
	g.state = "meeting"
	var said: int = GameBoard.add_card(g, {"kind": "claim", "subject": [ids[1]], "role": "warden", "source": ids[1], "text": "public claim"})
	GameBoard.add_card(g, {"kind": "claim", "subject": [ids[0]], "role": "seer", "source": ids[0], "text": "private claim, said again to the town"})
	var omen: int = GameBoard.add_card(g, {"kind": "omen", "subject": [ids[2]], "source": "player", "day": 1, "phase": C.EVENING, "from_night": 1, "until_day": 2, "text": "omen"})
	var hanged: int = GameBoard.add_card(g, {"kind": "execution", "subject": [ids[2]], "source": "player", "day": 1, "phase": C.EVENING, "text": "hanged"})
	g.state = "day"
	w.day = 2
	w.phase = C.MORNING
	var woke: int = GameBoard.add_card(g, {"kind": "silenced", "subject": [ids[3]], "source": "player", "day": 2, "phase": C.MORNING, "text": "silenced on waking"})
	var lay: Dictionary = BoardModel.layout(g.board, "statements", _ctx(g))
	var col := func(n): return lay["items"].filter(func(it): return it["card"] == n).map(func(it): return [it["row"], it["col"]])
	_check(col.call(said) == [[ids[1], "1:4"]] and col.call(hanged) == [[ids[2], "1:4"]], "what was said and done at the meeting is in its column")
	_check(col.call(quiet) == [[ids[0], "1:2"]], "what someone told you in private first stays in the evening")
	_check(col.call(woke) == [[ids[3], "2:0"]], "someone found silenced on waking is in the morning, before any meeting (Codex on #1530)")
	_check(col.call(omen) == [["town", "1:3"]] and lay["rows"][0]["id"] == "town", "the omen is on the town's row, the first, in the night it affects")
	_check(not BoardModel.layout(g.board, "places", _ctx(g))["cols"].any(func(c): return c["phase"] == CardModel.MEETING), "Places has no Meeting column")
	_check(g.filter_cards("d1").any(func(c): return c["n"] == said) and not g.board.any(func(c): return int(c.get("when", {}).get("phase", 0)) == CardModel.MEETING), "searching by day still finds them, and no card stores the column")

## What was filed during a nomination folds into its card (Michael, Dec 26).
func _test_folded_nominations() -> void:
	var g = _game(8103)
	var w = g.w
	w.day = 2
	w.phase = C.EVENING
	g.stream_meeting = false
	GameMeeting._start_meeting(g)
	var t = w.living().filter(func(n): return w.can_nominate("player", n.id) == "")[0]
	var other = w.living().filter(func(n): return n != t)[0]
	var before: int = g.board.size()
	g.command("nominate %s raw" % t.name.to_lower())
	# One card about the nominee and one about someone else, whatever this deal's town happens to say.
	var about_t: int = GameBoard.add_card(g, {"kind": "opinion", "subject": [t.id], "source": other.id, "stance": "against", "text": "about the nominee"})
	var about_other: int = GameBoard.add_card(g, {"kind": "accusation", "subject": [other.id], "source": t.id, "text": "about someone else"})
	g.command("hear")
	g.command("vote no")
	var nom: int = int(g.board.filter(func(c): return c.kind == "nomination").back()["n"])
	var inside: Array = g.nomination_cards.get(nom, [])
	_check(about_t in inside and about_other in inside and not (nom in inside) and inside.all(func(n): return n > before), "a nomination knows the cards filed during it, and only those")
	_check(not g.board.any(func(c): return c.has("nomination")), "and none of them records it, so the evidence is unchanged")
	var state = CaseState.new()
	state.view = "statements"
	var ctx: Dictionary = _ctx(g)
	ctx["nominations"] = g.nomination_cards
	ctx["nomination_open"] = state.nomination_open
	var lay: Dictionary = BoardModel.layout(state.apply(g), "statements", ctx)
	var head: Dictionary = lay["items"].filter(func(it): return it["card"] == nom)[0]
	_check(not head["open"] and about_t in head["inside"] and not lay["items"].any(func(it): return it["card"] == about_t), "closed to begin with, its cards folded away")
	var slip: Array = lay["items"].filter(func(it): return it["mark"] == "slip" and it["row"] == other.id)
	_check(slip.size() == 1 and about_other in slip[0]["cards"] and slip[0]["nomination"] == nom, "someone else it was about has a slip on their row that leads to it")
	_check(about_t in BoardModel.shown_cards(lay) and about_other in BoardModel.shown_cards(lay), "folded cards still count as shown")
	state.open_nominations[nom] = true
	lay = BoardModel.layout(state.apply(g), "statements", ctx)
	var under: Array = lay["items"].filter(func(it): return it["row"] == t.id and int(it.get("nomination", 0)) == nom and it["mark"] != "slip").map(func(it): return it["card"])
	_check(about_t in under and about_other in under, "opened, they show under it")
	state.open_nominations.clear()
	state.people[other.id] = true
	lay = BoardModel.layout(state.apply(g), "statements", ctx)
	var found: Array = lay["items"].filter(func(it): return about_other == it["card"] or about_other in it.get("cards", []))
	_check(not found.is_empty(), "a filter on the other person finds it")
	# Only the other person's row, with the nomination matching because they voted (Codex on #1530).
	var lone: Dictionary = ctx.duplicate()
	lone["selected_people"] = [other.id]
	lone["hide_unselected"] = true
	lay = BoardModel.layout(state.apply(g), "statements", lone)
	_check(lay["rows"].size() == 1 and lay["items"].any(func(it): return it["card"] == about_other and it["row"] == other.id and it["mark"] == "statement") and not lay["items"].any(func(it): return it["mark"] == "slip"),
		"with the nominee's row hidden, their card shows on its own row, not as a slip that leads nowhere")
	state.people.clear()
	state.text = "about the nominee"
	lay = BoardModel.layout(state.apply(g), "statements", ctx)
	_check(lay["items"].any(func(it): return it["card"] == about_t and it["mark"] == "statement"), "and a search that finds only the card shows it by itself")

## Places by place: a "+n" for the people a sighting saw at a block but couldn't make out
## (Michael, Nov 29). One place's largest count stands; two places on a block add up.
func _test_crowd_extras() -> void:
	var b: Array = C.BLOCKS.keys()
	var ctx: Dictionary = {"day": 2, "phase": C.EVENING, "rows_by": "place", "people": [], "blocks": b}
	var cards: Array = [
		{"n": 1, "kind": "sighting", "subject": ["p1"], "source": "player", "block": b[0], "loc": "mill", "day": 1, "phase": C.MORNING, "crowd_unseen": 2, "text": "a"},
		{"n": 2, "kind": "sighting", "subject": ["p2"], "source": "player", "block": b[0], "loc": "mill", "day": 1, "phase": C.MORNING, "crowd_unseen": 1, "text": "b"},
		{"n": 3, "kind": "sighting", "subject": ["p3"], "source": "player", "block": b[0], "loc": "wharf", "day": 1, "phase": C.MORNING, "crowd_unseen": 1, "text": "c"},
		{"n": 4, "kind": "sighting", "subject": ["p4"], "source": "player", "block": b[1], "loc": "chapel", "day": 1, "phase": C.MORNING, "text": "d"},
	]
	var lay: Dictionary = BoardModel.layout(cards, "places", ctx)
	var key0: String = "%s|%s" % [b[0], CardModel.time_key({"day": 1, "phase": C.MORNING})]
	var key1: String = "%s|%s" % [b[1], CardModel.time_key({"day": 1, "phase": C.MORNING})]
	_check(int(lay["extras"].get(key0, 0)) == 3, "the mill's two unseen and the wharf's one make +3 on the block (%s)" % lay["extras"])
	_check(not lay["extras"].has(key1), "a sighting that saw everyone adds no badge")
	# Walking over that phase and seeing the mill's two: they're no longer unknown (Codex, #638).
	var walked: Array = cards.duplicate()
	walked.append({"n": 5, "kind": "sighting", "subject": ["p5"], "source": "player", "block": b[0], "loc": "mill", "day": 1, "phase": C.MORNING, "text": "e"})
	walked.append({"n": 6, "kind": "sighting", "subject": ["p6"], "source": "player", "block": b[0], "loc": "mill", "day": 1, "phase": C.MORNING, "text": "f"})
	_check(int(BoardModel.layout(walked, "places", ctx)["extras"].get(key0, 0)) == 1, "two you then saw at the mill leave only the wharf's one")
	# Hearsay that someone was at the mill doesn't make them known.
	var told: Array = cards.duplicate()
	told.append({"n": 7, "kind": "sighting", "subject": ["p7"], "source": "p9", "block": b[0], "loc": "mill", "day": 1, "phase": C.MORNING, "text": "g"})
	_check(int(BoardModel.layout(told, "places", ctx)["extras"].get(key0, 0)) == 3, "someone's say-so that they were there doesn't count them")
	ctx["rows_by"] = "person"
	_check(BoardModel.layout(cards, "places", ctx)["extras"].is_empty(), "by person, there are no block badges")
	var BoardView = preload("res://ui/board_view.gd")
	_check(BoardView.extras_tip(3) == "3 additional people were there; you don't know who." and BoardView.extras_tip(1).begins_with("1 additional person was"), "the badge's tooltip")

## Play a few phases and check every board view lays out without stray items.
func _test_layout_real_game() -> void:
	# The first game from 8104 whose scripted talk yields a statement (the deal and the town's
	# beliefs move which one does; burdens prototype).
	var g = null
	for game_seed in range(8104, 8124):
		g = _game(game_seed)
		for cmd in ["go tavern", "talk %s" % g.w.npcs[0].id, "ask night", "ask today", "ask gift", "go well", "wait", "go tavern", "wait", "wait", "done", "vigil square", "go tavern", "wait"]:
			g.command(cmd)
		if BoardModel.layout(g.board, "statements", _ctx(g, "person"))["items"].size() > 0:
			break
	var bad = 0
	var counts = {}
	for v in ["places", "statements"]:
		for rb in ["place", "person"]:
			var lay: Dictionary = BoardModel.layout(g.board, v, _ctx(g, rb))
			counts["%s/%s" % [v, rb]] = lay["items"].size()
			var cols = {}
			for c in lay["cols"]:
				cols[c["key"]] = true
			var rows = {}
			for r in lay["rows"]:
				rows[r["id"]] = true
			for it in lay["items"]:
				if not cols.has(it["col"]) or not rows.has(it["row"]):
					bad += 1
	print("board items per view: %s (%d cards)" % [counts, g.board.size()])
	_check(bad == 0, "every item sits on a real row and column")
	_check(counts["places/place"] > 0 and counts["statements/person"] > 0, "a played game fills Places and Statements")

func _test_state_filters() -> void:
	var g = _game(8105)
	for cmd in ["go tavern", "talk %s" % g.w.npcs[0].id, "ask night", "ask today", "ask gift", "go well", "wait", "go tavern", "wait"]:
		g.command(cmd)
	# Homes now live in profiles; explicitly supply a statement rather than
	# depending on a conversation with an NPC who may not be at the tavern.
	GameBoard.add_card(g, {"kind": "claim", "subject": [g.w.npcs[0].id], "source": g.w.npcs[0].id,
		"role": "seer", "text": "A gift claim for the board-filter fixture."})
	var st = CaseState.new()
	var all_n: int = st.apply(g).size()
	st.set_view("statements")
	var stmt_n: int = st.apply(g).size()
	st.set_view("places")
	st.kinds["sighting"] = true
	st.set_view("statements")
	_check(not st.kinds.has("sighting"), "switching view drops kinds that don't exist there")
	st.set_view("places")
	var places_n: int = st.apply(g).size()
	st.text = "zzzz-nothing"
	st.edited()
	var txt: String = st.status_text(g, st.apply(g).size())
	print("status: %s" % txt)
	_check("Nothing matches your filters" in txt and "Text:" in txt, "an empty view under filters says so, and names the filters")
	_check(st.chips(g).size() == 1, "each active filter is a chip")
	st.remove_chip("text", "")
	_check(st.apply(g).size() == places_n and places_n > 0, "removing the chip restores the view")
	st.set_cell("k1", "Agnes · D1M", [1])
	_check(st.apply(g).size() <= 1 and not st.cell.is_empty(), "a timeline cell narrows the list")
	st.set_cell("k1", "Agnes · D1M", [1])
	_check(st.cell.is_empty(), "clicking the same cell again clears it")
	st.set_cell("k1", "Agnes · D1M", [1])
	st.toggle(st.kinds, "claim")
	_check(st.cell.is_empty(), "another filter replaces the cell selection")
	print("all %d, statements %d, places %d" % [all_n, stmt_n, places_n])
	var total_n: int = g.board.filter(func(x): return not x.get("deleted", false) and x["kind"] != "deduction").size()
	_check(places_n < total_n and stmt_n < total_n, "each view shows a subset of the cards (%d, %d of %d)" % [places_n, stmt_n, total_n])

func _test_dated_observations_and_public_confidence() -> void:
	var g = _game(8102)
	var a = g.w.npcs[0]
	var b = g.w.npcs[1]
	var observation = {"kind": "saw", "who": b.id, "block": "market", "how": "window"}
	var first = GameBoard.add_card(g, Mind.sighting_report(g.w, a, observation, 1).fact)
	var later = GameBoard.add_card(g, Mind.sighting_report(g.w, a, observation, 2).fact)
	_check(first != later and g.board[first - 1].when.day == 1 and g.board[later - 1].when.day == 2, "sightings on different nights keep distinct cards and observation times")
	var claim = GameBoard.add_card(g, {"kind": "claim", "source": a.id, "subject": [a.id], "role": "seer", "text": "A private claim for the confidence check."})
	g.confidences[claim] = a.id
	a.claim_public = true
	var trust: float = a.trust
	GameBoard._break_confidences(g, [claim])
	_check(a.trust == trust and not g.confidences.has(claim), "a holder's public disclosure lifts the old confidence cost")

func _test_revision_labels() -> void:
	var middle = {"kind": "deduction", "n": 22, "text": "The same historical case.", "revises": 12, "superseded_by": 31}
	var before = JSON.stringify(middle)
	var line = CardList.line_for(middle)
	_check("revision of #12" in line and "superseded by #31" in line and line.begins_with("#22"), "a historical revision labels both links without changing its card number")
	_check(JSON.stringify(middle) == before, "revision labels do not rewrite the case or its historical text")
	var latest = {"kind": "deduction", "n": 31, "text": "The expanded case.", "revises": 22}
	_check("revision of #22" in CardList.line_for(latest) and not "superseded" in CardList.line_for(latest), "the latest revision names its predecessor without marking itself superseded")
	_check(not "revision" in CardList.line_for({"kind": "claim", "n": 4, "text": "A plain claim."}), "ordinary evidence is not labeled as a case revision")

func _test_selected_row_order() -> void:
	var g = _game(8103)
	var ctx = _ctx(g, "person")
	var ids: Array = ctx.people.map(func(person): return person.id)
	ctx["selected_people"] = [ids[4], ids[1]] # selection order must not reorder either group
	for view in ["places", "statements"]:
		var layout = BoardModel.layout(g.board, view, ctx)
		var people: Array = layout.rows.filter(func(row): return row.kind == "person").map(func(row): return row.id)
		_check(people == [ids[1], ids[4]] + ids.filter(func(id): return id not in [ids[1], ids[4]]), "selected person rows lead with stable order in " + view)
	var place_ctx = _ctx(g)
	var blocks: Array = place_ctx.blocks
	place_ctx["selected_blocks"] = [blocks[2]]
	var before = BoardModel.layout(g.board, "places", _ctx(g))
	var after = BoardModel.layout(g.board, "places", place_ctx)
	_check(after.rows[0].id == blocks[2] and after.rows.filter(func(row): return row.kind == "place").map(func(row): return row.id) == [blocks[2]] + blocks.filter(func(id): return id != blocks[2]), "selected place rows lead without shuffling the rest")
	_check(before.items == after.items and before.cells == after.cells and before.pinned == after.pinned, "row priority changes neither card cells nor pins")
	place_ctx["selected_blocks"] = []
	_check(BoardModel.layout(g.board, "places", place_ctx).rows == before.rows, "clearing explicit selection restores ordinary row order")

func _test_theme_fallback() -> void:
	var p = UITheme.panel("popup")
	_check(p is StyleBoxFlat, "without art, panels keep the flat look")
	_check(UITheme.make() is Theme, "a theme builds with no art present")

## Scaffolding for the case-board visuals rework: the hook exists; no view draws it yet.
func _test_private_scope_hook() -> void:
	var g = _game(4242)
	var n = g.w.living_good()[0]
	g.state = "talk"
	var num: int = GameBoard.add_card(g, {"kind": "claim", "subject": [n.id], "role": "seer", "source": n.id, "private": true,
		"text": "%s told you privately they are the Seer." % n.name})
	var card: Dictionary = g.board[num - 1]
	_check(CardModel.shared_privately(card) and CardModel.badges(card) == ["private"], "a claim told one-to-one is private")
	g.confidences[num] = n.id
	_check(CardModel.badges(card, g.confidences) == ["private", "confidential"], "and confidential once you've promised")
	g.state = "meeting"
	GameBoard.add_card(g, {"kind": "claim", "subject": [n.id], "role": "seer", "source": n.id,
		"text": "%s claims to be the Seer." % n.name})
	_check(CardModel.disclosure_scope(card) == "public", "said to the town later: public (one card, two disclosures)")
	var own: Dictionary = g.board[0]
	_check(CardModel.disclosure_scope(own) == "", "your own observations and setup facts have no scope")

func _test_gossip_upgrade_clears_rumour_flags() -> void:
	var g = _game(8106)
	var a = g.w.npcs[0]
	var b = g.w.npcs[1]
	var c = g.w.npcs[2]
	var gossip_n: int = GameBoard.add_card(g, {
		"kind": "info", "role": "clerk", "day": 0,
		"source": "rumour", "anonymous": true, "tavern_gossip": true,
		"workshop_usable": false, "pressable": false, "class": "speech",
		"subject": [b.id, c.id],
		"data": {"pair": [b.id, c.id], "role": "archivist"},
		"text": "Rumour says the Clerk saw the Archivist among %s and %s." % [b.name, c.name],
	})
	_check("tavern_gossip" in CardModel.badges(g.board[gossip_n - 1]), "a tavern-gossip card carries the tavern gossip badge")
	var upgraded_n: int = GameBoard.add_card(g, {
		"kind": "info", "role": "clerk", "day": 0,
		"source": a.id, "subject": [b.id, c.id],
		"data": {"pair": [b.id, c.id], "role": "archivist"},
		"text": "%s says they are the Clerk and saw the Archivist among %s and %s." % [a.name, b.name, c.name],
	})
	_check(upgraded_n == gossip_n, "named reading upgrades the anonymous gossip card in place")
	var card: Dictionary = g.board[upgraded_n - 1]
	_check(not card.get("anonymous", false), "upgraded card is no longer anonymous")
	_check(not card.get("tavern_gossip", false), "upgraded card drops tavern_gossip flag")
	_check(card.get("workshop_usable", true), "upgraded card is workshop_usable")
	_check(card.get("pressable", true), "upgraded card is pressable")
	_check(card.get("source", "") == a.id, "upgraded card attributes the named reader")
	_check(not ("tavern_gossip" in CardModel.badges(card)), "and the badge goes with the rumour flags")

func _test_psychologist_day_role_summary() -> void:
	var g = _game(8107)
	var a = g.w.npcs[0]
	var augur_rec: Dictionary = Psychologist.build_statement_record(g.w, a.id, {
		"kind": "info", "role": "augur", "day": 3, "phase": C.EVENING,
		"source": a.id, "subject": [a.id],
		"data": {"level": "warm", "phase": 0, "loc": "chapel"},
		"text": "Warm at the chapel.",
	}, false)
	var seer_rec: Dictionary = Psychologist.build_statement_record(g.w, a.id, {
		"kind": "info", "role": "seer", "day": 2, "phase": C.NIGHT,
		"source": a.id, "subject": [g.w.npcs[1].id, g.w.npcs[2].id],
		"data": {"pair": [g.w.npcs[1].id, g.w.npcs[2].id], "seen": true},
		"text": "One of them is the Demon.",
	}, false)
	var aug_sum: String = str(augur_rec.get("public_stmt", {}).get("summary", ""))
	var seer_sum: String = str(seer_rec.get("public_stmt", {}).get("summary", ""))
	_check("(day 3)" in aug_sum and not "(night 3)" in aug_sum, "day-timed Augur summary uses day N, not night N (%s)" % aug_sum)
	_check("(night 2)" in seer_sum, "night-timed Seer summary keeps night N (%s)" % seer_sum)

func _check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1

## Two people seen talking sit side by side on one line of a cell, so the conversation's node
## lands between them (playtest 73956: Bartholomew ended a line and Greta began the next, and
## the node floated between the lines, over Odette and Constance's).
func _test_convo_pairs_share_a_line() -> void:
	# The playtest's cell: someone, Odette, Constance, Bartholomew | Greta, four to a line.
	var whos: Array = ["agnes", "odette", "constance", "bart", "greta"]
	var pairs: Array = [["odette", "constance"], ["bart", "greta"]]
	var order: Array = BoardView.dot_order(whos, pairs, 4)
	var line_of = func(who): return order.find(whos.find(who)) / 4
	var next_to = func(a, b): return absi(order.find(whos.find(a)) - order.find(whos.find(b))) == 1
	_check(order.size() == whos.size() and order.duplicate().all(func(i): return order.count(i) == 1), "every dot is drawn once (%s)" % str(order))
	_check(next_to.call("odette", "constance") and line_of.call("odette") == line_of.call("constance"), "Odette and Constance side by side on one line")
	_check(next_to.call("bart", "greta") and line_of.call("bart") == line_of.call("greta"), "Bartholomew and Greta side by side on one line (%s)" % str(order))
	# With three to a line, an unpaired dot fills the gap a second pair would otherwise straddle.
	var o2: Array = BoardView.dot_order(["a", "b", "c", "d", "e"], [["a", "b"], ["c", "d"]], 3)
	_check(o2.find(2) / 3 == o2.find(3) / 3 and absi(o2.find(2) - o2.find(3)) == 1, "a later single fills the end of a line so a pair isn't split (%s)" % str(o2))
	# With no talk, the order is unchanged.
	_check(BoardView.dot_order(whos, [], 4) == [0, 1, 2, 3, 4], "with no conversations the order is unchanged")
	_check(BoardView.dot_order(whos, [["odette", "constance"]], 4) == [1, 2, 0, 3, 4], "a talking pair comes first; the rest keep their order")
	# Partners apart in the list are drawn together.
	var o3: Array = BoardView.dot_order(["a", "b", "c", "d"], [["a", "d"]], 4)
	_check(absi(o3.find(0) - o3.find(3)) == 1, "partners far apart in the list are drawn together (%s)" % str(o3))
