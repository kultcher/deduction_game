## The Circumstantial Evidence panel (Michael, Dec 22; playtest 32927): everything a person has done, by
## whom it was toward and by kind, added to the case as one card that weighs exactly what linking the
## same cards by hand would. On a played game's own votes, with talks, an accusation and a refusal as the
## player's board would hold them.
##   godot --headless --path . --script res://tools/test_circumstantial_panel.gd
extends SceneTree
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const GameBoard = preload("res://game/game_board.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Canvas = preload("res://workshop/canvas_model.gd")
const Set = preload("res://game/circumstantial_set.gd")
const Session = preload("res://workshop/session.gd")
const C = preload("res://sim/content.gd")
var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _frames(n: int) -> void:
	for i in n:
		await process_frame

## A nomination by one of the town, struck with the game's own `clemency`: {g, by, nominee}, or {}.
func _struck() -> Dictionary:
	for seed_v in range(FixtureSeeds.SEEDS_FROM, FixtureSeeds.SEEDS_FROM + 20):
		var g = FixtureSeeds.play_to_meeting(seed_v, 1, 7)
		for i in 60:
			if g == null or g.state not in ["meeting", "nomination"]:
				break
			if g.state == "nomination":
				var nm: Dictionary = g.w.meeting["pending"]
				var by: String = str(nm.get("by", ""))
				var cards: int = g.board.size()
				if by != "player":
					g.command("clemency")
					var filed: Array = g.board.slice(cards).filter(func(c): return str(c.get("vote_outcome", "")) == "struck")
					if not filed.is_empty() and filed[0].nominee != by:
						return {"g": g, "by": by, "nominee": filed[0].nominee}
				break
			g.command("done" if g.town_quiet else "wait")
	return {}

func _run() -> void:
	# A nomination Clemency struck, on the board as the game files it.
	var spared: Dictionary = _struck()
	check(not spared.is_empty(), "a game where Clemency struck a nomination")
	if not spared.is_empty():
		var listed: Array = Set.gather(spared.g, Live.view(spared.g), spared.by).filter(func(i): return "Clemency" in i.after)
		check(listed.size() == 1 and listed[0].kind == "nomination" and listed[0].name == spared.nominee and not listed[0].counts, "it's listed once, for reference (%s)" % str(listed))
		check(not Set.gather(spared.g, Live.view(spared.g), spared.nominee).any(func(i): return "Clemency" in i.after), "and isn't the nominee's own doing")
	# A second-evening game where someone voted on another person on the first.
	var found: Dictionary = FixtureSeeds.search(2, func(g):
		for n in g.w.living():
			var whom := {}
			for c in g.board:
				if c.get("kind", "") == "nomination" and str(c.get("vote_outcome", "")) != "struck" and c.get("nominee", "") != n.id and (n.id in c.get("yes", []) or n.id in c.get("no", []) or c.get("nominator", "") == n.id):
					whom[c.nominee] = true
			if not whom.is_empty():
				return {"who": n, "whom": whom.keys()}
		return {}, 7)
	check(not found.is_empty(), "a game where someone voted on another")
	if found.is_empty():
		quit(1)
		return
	var g = found.g
	var who = found.who
	var other = g.w.living().filter(func(n): return n != who and n.id != found.whom[0])[0]
	var said_before: int = Set.gather(g, Live.view(g), who.id).filter(func(i): return i.kind == "accusation").size()
	GameBoard.add_card(g, {"kind": "conversation", "source": "player", "subject": [who.id, other.id], "block": other.home_block, "day": 2, "phase": C.MORNING, "text": "%s and %s were talking." % [who.name, other.name]})
	var accusation: int = GameBoard.add_card(g, {"kind": "accusation", "source": who.id, "subject": [other.id], "day": 2, "phase": C.EVENING, "text": "%s accused %s." % [who.name, other.name]})
	GameBoard.add_card(g, {"kind": "accusation", "source": who.id, "subject": [other.id], "day": 2, "phase": C.EVENING, "relay": true, "role": "seer", "text": "%s relays a reading." % who.name})
	GameBoard.add_card(g, {"kind": "refusal", "source": who.id, "subject": [who.id], "day": 2, "phase": C.MORNING, "fear": false, "text": "%s wouldn't say where they were." % who.name})

	# What it gathers.
	var view: Dictionary = Live.view(g)
	var items: Array = Set.gather(g, view, who.id)
	var kinds: Array = items.map(func(i): return i.kind)
	check("talk" in kinds and "refusal" in kinds and kinds.any(func(k): return k in ["vote", "nomination"]), "it gathers votes, talks and refusals (%s)" % str(kinds))
	check(kinds.count("accusation") == said_before + 1 and items.filter(func(i): return i.kind == "accusation").all(func(i): return not i.counts), "a real accusation is listed once, for reference; a relayed reading isn't one")
	check(items.all(func(i): return i.toward != who.id), "a vote on themselves isn't in it")
	check(not Set.gather(g, view, other.id).any(func(i): return i.kind == "refusal"), "someone else's refusal isn't theirs")

	# It weighs what the same cards linked by hand would.
	var ids: Array = items.filter(func(i): return i.counts).map(func(i): return i.id)
	var by_hand = Canvas.new(view)
	var hand_root: String = by_hand.selected
	by_hand.nodes[hand_root].conclusion = {"type": "evil", "target": who.id, "at": view.alignment_epoch}
	var hub: String = by_hand.add_circumstantial_hub()
	by_hand.connect_cards(hub, hand_root)
	for id in ids:
		by_hand.nodes["e:" + id] = {"id": "e:" + id, "kind": "evidence", "card": id, "at": [0, 0], "answers": {}, "reasons": {}, "citations": {}}
		by_hand.connect_cards("e:" + id, hub)
	var bundled = Canvas.new(view)
	var root_id: String = bundled.selected
	bundled.nodes[root_id].conclusion = by_hand.nodes[hand_root].conclusion.duplicate(true)
	var set_id: String = bundled.add_circumstantial_set(who.id, "", ids)
	bundled.connect_cards(set_id, root_id)
	var a: Dictionary = by_hand.compile(hand_root)
	var b: Dictionary = bundled.compile(root_id)
	check(a.cards == b.cards and a.circumstantial[0].cards == b.circumstantial[0].cards and a.circumstantial[0].target == b.circumstantial[0].target and a.answers == b.answers and a.reasons == b.reasons, "one card compiles to the same case as the cards linked by hand (%d cards)" % b.cards.size())
	check(Live.status(g, b).ready, "and it can be judged (%s)" % str(Live.status(g, b).issues))
	check(JSON.stringify(Live.test_juror(g, a)) == JSON.stringify(Live.test_juror(g, b)), "and the Test juror judges them alike")
	check(Live.circumstantial_summary(g, a).text == Live.circumstantial_summary(g, b).text, "the same incidents count")
	# With an accusation in it, it couldn't: that's why the panel never adds one.
	var spoiled = Canvas.new(view)
	spoiled.nodes[spoiled.selected].conclusion = by_hand.nodes[hand_root].conclusion.duplicate(true)
	var spoiled_root: String = spoiled.selected
	spoiled.connect_cards(spoiled.add_circumstantial_set(who.id, "", ids + [Live.Evidence.normalize_card(g.board[accusation - 1]).id]), spoiled_root)
	check(not Live.status(g, spoiled.compile(spoiled_root)).ready, "an accusation would stop the case being judged")
	# Saved and restored.
	var session = Session.new()
	session.scenario = {"public_view": view}
	var copy = Canvas.new(view)
	# A bare canvas starts with every board card on it; the editor's starts empty.
	for nid in bundled.nodes.keys():
		if bundled.nodes[nid].kind == "evidence":
			bundled.nodes.erase(nid)
	var why: String = copy.restore(bundled.export_data(), session)
	check(why == "" and copy.nodes[set_id].receipt_ids == ids, "the card survives a save (%s)" % why)
	var again: String = bundled.add_circumstantial_set(who.id, "", ids.slice(0, 1))
	check(again == set_id and bundled.nodes[set_id].receipt_ids.size() == 1, "adding the same person's again updates the card")

	# The panel.
	var m = load("res://ui/main.tscn").instantiate()
	root.size = Vector2i(1920, 1080)
	root.add_child(m)
	await _frames(3)
	m.title_screen.hide()
	m.g = g
	m.case_view.set_game(g)
	m.case_view.visible = true
	m.case_view.refresh()
	m.case_view.open_workshop()
	await _frames(10)
	var ed = m.case_view.workshop.editor
	var pid: String = ed.board.selected
	ed.board.nodes[pid].erase("draft")
	ed.board.nodes[pid].erase("pick")
	ed.board.nodes[pid].conclusion = {"type": "evil", "target": who.id, "at": ed.board.view.alignment_epoch}
	ed.solver_menu.get_popup().id_pressed.emit(ed.SolverItem.CIRCUMSTANTIAL)
	await _frames(4)
	var panel = m.case_view.circumstantial
	check(m.case_view.panels["circumstantial"].visible and panel.person == who.id, "Evidence Tools opens it on whoever the selected premise accuses")
	check(panel.chosen() == ids, "everything that can count starts ticked (%d)" % panel.chosen().size())
	var target: String = found.whom[0]
	panel.toward = target
	panel.refresh()
	check(not panel.chosen().is_empty() and panel.shown().all(func(i): return i.toward == target) and panel.chosen().size() < ids.size(), "Toward narrows it to one person (%d)" % panel.chosen().size())
	var kind: String = panel.shown()[0].kind
	panel.filters.get_node("Kind_" + kind).button_pressed = false
	check(not panel.shown().any(func(i): return i.kind == kind), "a kind can be switched off")
	panel.filters.get_node("Kind_" + kind).button_pressed = true
	panel._clear()
	check(panel.chosen().is_empty() and panel.commit_btn.disabled, "Clear unticks what's shown, and there's nothing to add")
	panel.toward = ""
	panel.refresh()
	check(not panel.chosen().is_empty(), "but not what the filter hid")
	panel._tick_all()
	check(panel.chosen() == ids, "Tick all shown ticks it all again")
	panel.toward = target
	panel.refresh()
	var picked: Array = panel.chosen()
	panel.commit_btn.pressed.emit()
	await _frames(6)
	var sets: Array = ed.board.nodes.values().filter(func(n): return n.kind == "circumstantial")
	check(sets.size() == 1 and sets[0].receipt_ids == picked and ed.board.hub_premise_targets(sets[0].id) == [pid], "Add to Workshop makes one card, linked to that premise")
	var tname: String = g.w.by_id[target].name
	check(ed.board.title(sets[0].id) == "%s · toward %s" % [who.name, tname], "it's named for them: %s" % ed.board.title(sets[0].id))
	var words: String = "\n".join(PackedStringArray(ed.canvas.CardLayout.circumstantial_layout(ed.canvas, sets[0].id).lines))
	check(tname in words, "and says what's in it: %s" % words.replace("\n", " / "))
	panel.open_on(other.id)
	ed._context(sets[0].id)
	var change: int = ed.context_menu.get_item_index(ed.OPEN_TOOL)
	check(change >= 0 and ed.context_menu.get_item_text(change).begins_with("Change what's in it"), "its menu can change what's in it")
	ed.context_menu.hide()
	ed._context_action(ed.OPEN_TOOL)
	await _frames(3)
	check(panel.person == who.id and panel.toward == target and panel.chosen() == picked, "which opens the panel on that card's choices")
	ed.file_premise(pid)
	check(int(ed.files.get(pid, 0)) > 0, "and the case files (%s)" % ed.status.text)
	print("Circumstantial panel: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
